# Checklist: test

<!-- With sdd-common.md. QA approves. -->

1. It names the spec, plan and build record it tests with their Status, and the round. The version tested matches the version build.md says was deployed. Earlier rounds are one line each, with commit and test-run IDs.
2. Every org test run gives its scope, the version it exercised, its result and the story's coverage. A story with no automated tests says so and how its criteria were checked.
3. Every acceptance criterion in the spec has a result: passed, failed or not checked, with how it was checked.
4. Every manual check gives who ran it, the user and their access, what was seen, and whether QA observed it or it rests on a report.
5. A defect's steps to reproduce were run again, and the test that failed before the fix now passes.
6. A technical story's "must not change" items are each a criterion with a result.
7. Every org change is listed with its authorisation, and test data was cleaned up or its clean-up is listed as open.
8. Data sent to another system's test endpoint was synthetic.
9. Every failure says what went back to `/sdd-build`, or names the unapproved change it proposed in the spec or plan. No test was weakened, and no criterion was changed without the PO.
10. What was not tested is listed with why.
11. Nothing not run is called passing, and nothing unverified is called working.
