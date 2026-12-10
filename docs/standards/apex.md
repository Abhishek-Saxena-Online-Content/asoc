# Apex Standard

For Apex classes, triggers, SOQL, DML, invocable actions, asynchronous processing and Apex integrations. Read with `docs/standards/security.md` and `docs/standards/testing.md`. Add `docs/standards/lwc.md` when a component calls the Apex, and `docs/standards/flow.md` when a Flow calls it or shares its responsibility.

## Before designing

- Read sfdx-project.json for package directories and the source API version. Keep existing component API versions, and check that version-dependent features such as user-mode operations are supported before using them.
- Inspect the related classes, triggers, Flows, validation rules, permissions and tests. Reuse suitable patterns; report unsafe ones instead of copying them.
- Choose the simplest design that meets the requirement. No trigger framework, generic data layer or dependency without agreement.
- Map automation ownership. Each responsibility belongs to Apex or Flow, never both.

## Classes and contracts

- Give each class and method one clear responsibility and a name that describes its behaviour. Separate orchestration from business logic only when that makes testing or maintenance clearer; no layers that only forward calls.
- Keep public, `global`, `@AuraEnabled`, invocable and REST entry points as narrow as the requirement allows. Use `global` only when a platform or namespace contract requires it.
- For every callable operation, define required inputs, null and empty behaviour, outputs, errors and transaction expectations. Use typed request and response classes at boundaries rather than open maps or whole sObjects.
- Validate inputs and record relationships on the server.
- Use constants or existing configuration for stable values. Add custom metadata only when the requirement needs configuration.

## Triggers

- One trigger per object for new work, with no logic in the trigger. Follow an existing trigger entry point where there is one; do not consolidate existing triggers without agreement.
- Use before triggers for changes to the records being saved (no extra DML on them). Use after triggers when you need IDs or write other records.
- Handle insert, update, delete and undelete deliberately. Read old values only in contexts where they exist.
- Act only when a relevant field changed, and make the work idempotent. That usually removes the need for any recursion guard.
- Never rely on a single static Boolean guard: it skips the records in later 200-record chunks. If a guard is truly needed, key it to the record and the action, and remember that partial-success DML can run the trigger again for the records that succeeded.
- Never depend on the order of several triggers for the same object and event. Review re-entry from Flows and related-record updates.

## Bulk and limits

- Treat every trigger and invocable input as a collection. Collect IDs, query once outside loops, index with maps, change records in memory, then write the collections.
- No SOQL, DML, callouts or job submissions per record, including inside a helper method called from a loop.
- Select only the fields and records needed. Never add an arbitrary `LIMIT` that silently drops required records; batch or paginate instead.
- Skip no-op updates. Writing unchanged values still runs automation and uses limits.
- A Developer Edition demo proves nothing about production volume.

## Data access

- Declare sharing explicitly and enforce object and field access as security.md requires. Default to user mode for user-facing work: `WITH USER_MODE` in SOQL, placed after `WHERE` and before `GROUP BY`, `ORDER BY` and `LIMIT`, and `AccessLevel.USER_MODE` for `Database` methods.
- Prefer static SOQL with bind variables. Allowlist any dynamic query structure.
- Assign a query to a single record only when the record must exist or the exception is handled. Otherwise query a list.
- Choose all-or-nothing or partial-success DML deliberately. With partial success, check each `SaveResult` against its input record, and never report a partial failure as success.
- Consider row locks, concurrent updates and duplicate creation. Add locking or unique constraints only when the requirement needs them.

## Errors and transactions

- Know which work shares a transaction and which is asynchronous or external. Rolling back Apex does not undo a completed callout.
- Catch an exception only to recover, translate, clean up or report it meaningfully. No empty catch blocks, and never return success after a failure.
- Reject trigger records with `addError` and an actionable, non-sensitive message.
- Give components safe messages through `AuraHandledException`, and integrations a defined error contract. Never return stack traces or internal details.
- Never use `Test.isRunningTest()` to change business behaviour, skip authorisation or avoid errors.

## Apex behind components and Flows

- Mark a method `@AuraEnabled(cacheable=true)` only when it is read-only. Mutations are called imperatively, and the method's contract states what the client must refresh.
- Return the smallest authorised payload, and bound or paginate large results. The caller must be able to tell success, empty and failure apart.
- An invocable method accepts a list, processes every request in bulk, and returns one result per request in the same order. Never treat the first request as the whole call.
- Return outcomes a Flow can branch on. Never make a Flow parse an exception message.

## Asynchronous work

- Go asynchronous only for a real transaction, latency, scheduling or volume need, never to hide a limit problem. Queueable for general background work, Batch for large datasets, Scheduled only for real schedules.
- Aggregate before enqueueing. Pass IDs or small payloads, re-query inside the job, and handle records that changed or disappeared.
- Bound retries, separate recoverable from permanent failures, and never build an endless chain. Decide whether to chain from the work that remains, and keep each run's work in a method tests can call directly.
- Enqueueing or scheduling is not completion. Document how failures become visible.

## Callouts

- Use `callout:<NamedCredential>` endpoints only. Set a deliberate timeout. Validate the status, content and required fields.
- Never make a callout after uncommitted DML in the same transaction. Move after-commit work to a Queueable or another asynchronous boundary.
- Retry only when the remote operation is idempotent. Never retry a non-idempotent call automatically after an uncertain result.
- Never log credentials or full sensitive payloads.

## Patterns

### Thin trigger, change-based handler, no guard needed

```apex
trigger ClaimTrigger on Claim__c(
  after insert,
  after update,
  after delete,
  after undelete
) {
  ClaimTriggerHandler.handle(
    Trigger.operationType,
    Trigger.new,
    Trigger.oldMap
  );
}
```

```apex
public with sharing class ClaimTriggerHandler {
  public static void handle(
    System.TriggerOperation op,
    List<Claim__c> records,
    Map<Id, Claim__c> oldMap
  ) {
    Set<Id> warrantyIds = new Set<Id>();
    switch on op {
      when AFTER_INSERT, AFTER_UNDELETE {
        for (Claim__c c : records)
          addIfSet(warrantyIds, c.Warranty__c);
      }
      when AFTER_UPDATE {
        for (Claim__c c : records) {
          Claim__c old = oldMap.get(c.Id);
          Boolean relevant =
            c.Status__c != old.Status__c ||
            c.Claim_Amount__c != old.Claim_Amount__c ||
            c.Warranty__c != old.Warranty__c;
          if (relevant) {
            addIfSet(warrantyIds, c.Warranty__c);
            addIfSet(warrantyIds, old.Warranty__c);
          }
        }
      }
      when AFTER_DELETE {
        for (Claim__c c : oldMap.values())
          addIfSet(warrantyIds, c.Warranty__c);
      }
    }
    // Recalculation is idempotent, so running it again is harmless and no guard is needed.
    if (!warrantyIds.isEmpty())
      WarrantyTotals.recalculate(warrantyIds);
  }

  private static void addIfSet(Set<Id> ids, Id value) {
    if (value != null)
      ids.add(value);
  }
}
```

Non-example: `if (hasRun) return; hasRun = true;` at the top of the handler. A load of 500 claims runs the trigger in chunks of 200, and the second and third chunks are silently skipped.

### Justified system mode, kept small

```apex
// Totals must include claims the running user cannot see (Claim__c is Private),
// so this one aggregate and this one update run without sharing, in system mode.
// Decision record: projects/<KEY>/decisions/0004-warranty-totals-system-mode.md
public without sharing class WarrantyTotals {
  public static void recalculate(Set<Id> warrantyIds) {
    Map<Id, Decimal> totals = new Map<Id, Decimal>();
    for (AggregateResult row : [
      SELECT Warranty__c wid, SUM(Claim_Amount__c) total
      FROM Claim__c
      WHERE Warranty__c IN :warrantyIds AND Status__c IN ('Approved', 'Closed')
      WITH SYSTEM_MODE
      GROUP BY Warranty__c
    ]) {
      totals.put((Id) row.get('wid'), (Decimal) row.get('total'));
    }
    List<Warranty__c> changed = new List<Warranty__c>();
    for (Warranty__c w : [
      SELECT Id, Total_Approved_Amount__c
      FROM Warranty__c
      WHERE Id IN :warrantyIds
      WITH SYSTEM_MODE
    ]) {
      Decimal total = totals.containsKey(w.Id) ? totals.get(w.Id) : 0;
      if (w.Total_Approved_Amount__c != total) {
        changed.add(
          new Warranty__c(Id = w.Id, Total_Approved_Amount__c = total)
        );
      }
    }
    if (!changed.isEmpty())
      update changed; // skips warranties whose total did not change
  }
}
```

Non-example: the same aggregate `WITH USER_MODE` in a `with sharing` class. An agent who cannot see a colleague's claims would recalculate the total from their own claims only and overwrite the correct figure.

### Callout client

```apex
public with sharing class SupplierClient {
  public class SupplierException extends Exception {
  }

  public class Availability {
    public String partNumber;
    public Integer available;
  }

  public static Availability getAvailability(String partNumber) {
    if (String.isBlank(partNumber))
      throw new SupplierException('A part number is required');
    HttpRequest req = new HttpRequest();
    // Host and authentication come from the named credential, never from input.
    req.setEndpoint(
      'callout:Supplier/parts/' +
        EncodingUtil.urlEncode(partNumber, 'UTF-8') +
        '/availability'
    );
    req.setMethod('GET');
    req.setTimeout(10000);
    HttpResponse res = new Http().send(req);
    if (res.getStatusCode() != 200) {
      throw new SupplierException(
        'Availability lookup failed with status ' + res.getStatusCode()
      );
    }
    Availability result = (Availability) JSON.deserialize(
      res.getBody(),
      Availability.class
    );
    if (result == null || result.available == null) {
      throw new SupplierException(
        'The availability response has no "available" value'
      );
    }
    return result;
  }
}
```

## Done when

- Tests follow testing.md: single record, a bulk case of 200 or more, no-op, invalid input, permission, failure and repeated execution, as they apply.
- Each new class and trigger has its `-meta.xml` with the verified API version, and permission sets grant class access where needed.
- The report states which checks ran against which version, plus manual setup, permissions and deployment order.
