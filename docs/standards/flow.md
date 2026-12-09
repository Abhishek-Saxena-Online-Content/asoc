# Flow Standard

For record-triggered, screen, autolaunched, scheduled and event-triggered Flows, and subflows. Read with `docs/standards/security.md` and `docs/standards/testing.md`. Add `docs/standards/apex.md` when a Flow calls Apex or shares a responsibility with it, and `docs/standards/lwc.md` for custom screen components.

## Before building

- Identify the triggering event, target records, actor, run context, expected volume and required result.
- Inspect existing automation on the object, including active versions in the org where authorised. An empty repository does not mean an empty org. Retrieve only what the task needs, after protecting local work.
- Keep existing API versions, and check that every element you plan to use is supported at that version.
- Use the simplest automation that meets the requirement. No Flow framework, bypass mechanism or logging object without agreement.
- Do not choose Flow over Apex just to avoid code when complexity or volume would make the Flow hard to maintain. Explain the trade-off.
- One owner per responsibility across Flow and Apex. "One Flow per object" is not a rule; ownership and ordering are deliberate choices.

## Choose the type and timing

| Need                                        | Use                                                                                                    |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| Change fields on the record being saved     | Before-save record-triggered Flow that assigns to `$Record`, with no Update Records on the same record |
| Create or update other records, run actions | After-save record-triggered Flow                                                                       |
| Callouts or work after commit               | Asynchronous path, or an Apex Queueable                                                                |
| Guided user input                           | Screen Flow                                                                                            |
| Reusable background logic                   | Autolaunched Flow or subflow                                                                           |
| Time-based work                             | Scheduled path or schedule-triggered Flow, with a defined window and time zone                         |

## Entry conditions

- Entry criteria make the Flow run only for relevant records and events. Filter early rather than querying and then exiting.
- Distinguish "meets the condition" from "has just entered the state". For a transition on update, use "only when a record is updated to meet the condition requirements", or a formula with `ISCHANGED` and `PRIORVALUE`.
- Treat create and update separately when prior values matter.
- Handle blank fields, missing related records and unexpected states.
- Define no-op behaviour: an unrelated field change must not repeat a one-time action.
- For scheduled work, define the time window, the time zone, and what happens if the record changes before the job runs.

## Structure

- Give the Flow and every element descriptive API names and labels. Descriptions explain the purpose, non-obvious conditions, privilege assumptions and dependencies, not just the label again.
- The Start element is the exception: it takes no `name`, `label` or `description`. Deployment rejects them with "You can't set name, label or description on FlowStart", although the Metadata API guide lets Start inherit `description` (found at API 68.0, WC-1). Put what the Start element does in its entry conditions, or in the Flow's description.
- Keep the main path readable. Decisions and formulas clarify logic; they never hide excessive branching.
- Use subflows only for genuinely reusable or separately understandable logic, each with defined inputs, outputs, null handling, errors and side effects. No one-element wrappers.
- Expose only the variables meant as inputs and outputs.
- Resolve record types and other metadata by developer name, never by label or ID.

## Bulk and data access

- Design every record-triggered Flow for bulk saves, even when a demo saves one record.
- Filter Get Records tightly and store only the fields needed. If you take the first record, guarantee it is unique or sort deterministically. Check for an empty result before using its fields.
- Never put Get, Create, Update or Delete Records, or callout actions, inside a loop. Loops build collections; one data operation runs after the loop.
- Flow does not remove governor limits. Consider limits shared with other automation in the same transaction.
- No arbitrary record limit that silently drops work. If volume exceeds a safe Flow design, move to scheduled processing or Apex.
- Never update unchanged values or create duplicate related records.

## Transactions and recursion

- Know which elements share a transaction: record-triggered paths, screens, pauses, actions and asynchronous paths. Moving an element on the canvas does not change its transaction.
- Consider Apex triggers, other Flows, validation rules and the order of execution. Trigger-order settings do not control every type of automation.
- Prefer transition-based entry and idempotent writes over bypass flags to stop repeated side effects.
- A fault path that handles an error changes rollback behaviour: earlier successful changes can remain. Decide whether the operation must fail, offer recovery, or record the failure through an approved mechanism.
- Rolling back records does not undo an external side effect.

## Security

- Check each Flow's run context, and treat a system-context Flow as privileged: tight entry conditions and limited reachable actions.
- Validate IDs and values from screens, URLs, callers and subflows before sensitive reads or writes. Hidden screens and fields are not security.
- Include the Flow, object, field, Apex class and custom-permission access the feature needs. Assigning permissions is a separate, authorised step.
- Test with a representative non-administrator.

## Faults and user experience

- Review every data operation, action and subflow for failure, and add fault paths where they help.
- Never route a fault to a success screen, or silently end a critical process after partial work.
- Messages are short, actionable, and free of stack traces, secrets and sensitive details. Treat platform fault text as potentially sensitive before showing, emailing or logging it.
- Logging in the same transaction rolls back with the failure. Never promise durable diagnostics without a mechanism that survives it.

## Screen Flows

- Clear labels, instructions, defaults and validation. Collect only what the task needs, and validate before consequential writes.
- Use standard screen components first, and a custom LWC only when needed (lwc.md).
- Handle selections with no results, inaccessible records, and inputs that go stale during the interview.
- Consider Back, Pause, resume, cancel and repeated submission. Going back does not undo committed changes, so make it clear when a step commits work.

## Apex actions and integrations

- Invocable inputs and outputs match the Apex contract, support many interviews at once, and keep one result per request, in order.
- Decide whether failures come back as outcomes or as faults, and handle that contract in the Flow.
- Outbound calls use Named and External Credentials. No secrets in Flow resources.
- Check that callouts are allowed in the path and context, and use an asynchronous boundary for after-commit work. Queued work is not completed work.

## Metadata, versions and activation

- Flow files live in the configured package directory as `flows/<Name>.flow-meta.xml`. Name pattern: `<Object>_<BeforeSave|AfterSave|Scheduled|Screen>_<Purpose>`, for example `Claim_BeforeSave_AutoReject`.
- Generate complete, valid metadata. Never guess XML elements or enum values; compare with a retrieved Flow or the Metadata API reference.
- Creating source, validating, deploying a version and activating it are four separate steps. Deploy new or changed Flows with status `Draft` unless activation of that version on that target is explicitly authorised.
- Before changing or removing referenced components, consider paused interviews, scheduled work and earlier versions.
- A rollback plan covers data already changed and external effects, not only restoring an earlier version.

## Pattern: create related records in bulk

1. Get Records: the qualifying child records, in one filtered query with only the fields needed.
2. Loop over them. In each pass, an Assignment builds a new record variable and adds it to a collection.
3. After the loop: one Create Records on the whole collection.

Non-example: Create Records inside the loop. That runs one DML per record and fails on bulk saves.

## Done when

- Tests follow testing.md: entry, exclusion, transitions, each branch, empty data, bulk, re-entry, permission and fault scenarios.
- The tested version and run context are stated. A debug success is not proof of the deployed version.
- Activation status is reported only when verified, with manual setup and remaining limits.
