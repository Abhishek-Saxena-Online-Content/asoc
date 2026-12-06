# Testing Standard

Read for every implementation task, together with `docs/standards/security.md`. Test the behaviour the requirement describes. Never invent business rules to add tests.

## Plan the evidence

- Before writing tests, name the expected outcome, the important failure modes, the access requirements and the automation involved.
- Use the smallest mix of unit, integration, declarative and manual checks that gives credible evidence.
- Cover what applies: positive, negative, boundary, null and empty input, bulk, permission and repeated execution. For a defect, add a regression test that fails on the old behaviour.
- Assert observable behaviour, not private details or incidental ordering.
- State what remains untested. One layer passing does not prove the others.

## Apex test data

- Tests are isolated (`SeeAllData=false`, the default) and never depend on existing org records or known IDs.
- Create only the data each scenario needs, including what active validation rules and automation require.
- Use one small shared helper, such as `TestDataFactory`, when it removes duplication. Do not build a framework for a small feature.
- Use `@TestSetup` for genuinely shared fixtures. Every test stays independent of order and of the other tests.
- Resolve record types and other metadata by developer name, never by ID or translated label. Note any metadata a test depends on.
- Use synthetic, deterministic values.

## Assertions

- Every test asserts its intended outcome, with a message. Code that runs without assertions is not tested.
- Assert counts, field values, relationships, returned results and side effects. A business assertion beats "not null".
- A negative test fails when the expected error does not happen:

```apex
try {
    insert claimWithNegativeAmount;
    Assert.fail('Expected the negative-amount validation rule to block the insert');
} catch (DmlException e) {
    Assert.areEqual(StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION, e.getDmlType(0),
        'Unexpected failure: ' + e.getMessage());
}
```

- For no-op cases, assert that nothing changed and nothing was duplicated.
- Assert order only when order is part of the contract.
- Prefer stable error codes over exact platform wording.
- Use the assertion style the repository and API version support. Never upgrade a version just to change syntax.

## Bulk, limits and asynchronous work

- Create data before `Test.startTest()`. Put only the behaviour under test between `startTest` and `stopTest`, once per test.
- Triggers and invocable actions get a bulk case: at least a full batch of 200 records, mixing qualifying and non-qualifying records and records that share a parent.
- Enqueue asynchronous work between `startTest` and `stopTest`, then assert the completed effects. A job ID is not an outcome.
- Do not expect a chain of Queueables to run in one test. Test each run directly and assert its decision to chain. Never use `Test.isRunningTest()` to change behaviour.
- A Batch Apex test creates no more records than one `execute` call processes.
- Avoid exact governor-count assertions unless the count is a contract. Look for per-record growth instead.

## Permissions and sharing

- For each relevant boundary, test a permitted user and a restricted user whose access genuinely differs. Build them from a minimal profile plus permission sets: a permission set adds access but cannot remove it.
- `System.runAs` sets identity and sharing. It does not make system-mode Apex enforce object or field access. Test the mechanism the code actually uses: user mode, `stripInaccessible` or explicit checks.
- Assert the outcome the contract defines: denial, removed fields, or no unauthorised change.
- Separate setup-object and data DML with supported patterns, such as a `System.runAs` block, not with production asynchronous code.
- If a permission scenario cannot be built portably, say so and give a concrete manual check.

## Callouts

- Mock every callout. Never call a real service or depend on live credentials.

```apex
@IsTest
public class SupplierCalloutMock implements HttpCalloutMock {
  private final Integer status;
  private final String body;

  public SupplierCalloutMock(Integer status, String body) {
    this.status = status;
    this.body = body;
  }

  public HttpResponse respond(HttpRequest request) {
    HttpResponse response = new HttpResponse();
    response.setStatusCode(status);
    response.setHeader('Content-Type', 'application/json');
    response.setBody(body);
    return response;
  }
}

// In a test, before Test.startTest():
// Test.setMock(HttpCalloutMock.class, new SupplierCalloutMock(503, '{"error":"UNAVAILABLE"}'));
```

- Cover success, an empty response, non-success status, a malformed body, missing required fields and callout exceptions. Assert the method, the endpoint and the meaningful parts of the request.
- Keep mock bodies small and synthetic, with no real tokens or customer data.

## LWC tests

- Check package.json and the Jest configuration before choosing a command. Do not install or change dependencies without agreement.
- Test rendered output, user interactions, dispatched events and public behaviour. Mock Apex, wire adapters and navigation with the installed tooling.
- Cover loading, empty, success, error and retry, plus duplicate submission and stale responses where they apply.
- Reset the DOM, mocks and timers between tests. Never add arbitrary delays to hide timing problems.
- Mocked tests are evidence about the component only. They prove nothing about server permissions or contracts. Keyboard and screen-reader checks remain manual.

## Flow and declarative tests

- Check which Flow test capabilities the release and Flow type support. Use native Flow tests where available, and Apex DML tests for record-triggered behaviour.
- Cover entry, exclusion, field-change transitions, each decision branch, null input, related records, faults, bulk saves and re-entry.
- A debug run does not prove the deployed active version behaves the same, and debug rollback does not undo callouts or asynchronous work.
- Manual checks state the setup, the user and their access, the action, the expected result and the clean-up. No placeholder test cases.

## Local checks, org tests and evidence

- Local edits do not change the org. A separate Apex test run exercises code already deployed, not local source.
- A deployment validation runs the candidate but persists nothing. It is neither a deployment nor acceptance.
- Follow every test and deployment job to a final status and read its failures. A timeout or a job ID is not a result.
- Meet coverage requirements, but coverage never replaces assertions.
- Never weaken tests, assertions, permissions or behaviour to get a green result.

## Report

- The checks run, their results, and which version they exercised: local source, a validation candidate, or deployed org code.
- Tests written but not run, checks unavailable, blockers, and manual verification still needed.
- Pre-existing failures kept separate from new ones, with neither hidden.
- Never describe an unexecuted test as passing or an unverified feature as working.
