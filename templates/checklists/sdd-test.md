# Checklist: test

<!-- With sdd-common.md. QA approves. -->

1. It names the spec, plan and build record it tests with their Status, and the round. The version tested matches the version build.md says was deployed. Earlier rounds are one line each, with commit and test-run IDs.
2. Every org test run gives its scope, the version it exercised, its result and the story's coverage. A story with no automated tests says so and how its criteria were checked.
3. Every acceptance criterion in the spec has a result: passed, failed or not checked, with how it was checked. A criterion whose only check is a manual check not run is "Not checked (manual check not run)", never "Passed".
4. Section 4 records QA's choice of manual checks and its date, and lists every manual check in plan 4.9 with its full instructions: criterion, setup, persona, action, expected result and clean-up. Each is marked "Run", "Not run (optional)", or "Not run" with why. Every check run gives who ran it, the persona and their access, what was seen, and whether QA observed it or it rests on a report.
5. A defect's steps to reproduce were run again, and the test that failed before the fix now passes.
6. A technical story's "must not change" items are each a criterion with a result.
7. Every org change is listed with its authorisation, and test data was cleaned up or its clean-up is listed as open.
8. Data sent to another system's test endpoint was synthetic.
9. Every failure says what went back to `/sdd-build`, or names the unapproved change it proposed in the spec or plan. No test was weakened, and no criterion was changed without the PO.
10. What was not tested is listed with why, including every manual check not run and every criterion left not checked because of it.
11. Nothing not run is called passing, and nothing unverified is called working.
12. Every criterion's result names its evidence: a run ID, an org record, what Claude saw, or a person's report by role. Messages users see are recorded word for word.
13. Every authorisation is a yes in words to the step named. None is "Pending", unless the tech lead has decided it stands and that is recorded.
14. Manual checks ran as the project's test personas. Personas were turned on and data created only for the checks QA chose to run, each as an authorised step. Every change made to the org by hand outside a plan step is recorded in section 6, marked "Not a plan step".
