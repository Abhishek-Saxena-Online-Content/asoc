Status: Draft

<!--
Template for a story's test record, test.md. /sdd-test writes it for QA, from the approved spec and plan and the Approved build record. QA approves it.
It tests what build.md says was deployed. Report only what was run and observed: a test not run is not passing, and nothing unverified is called working.
A failure goes back to /sdd-build. A failure that shows the spec or plan is wrong goes back to that stage for a new approval. Tests are never weakened to make a run pass.
Deployment and test-run IDs may be listed as evidence. Record IDs of data or users, org IDs, URLs and secrets never go in.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
A person approves: they change the first line to "Status: Approved" and add "Approved: <role>, <date>" under it.
-->

# <KEY>-<n> test: <title from the spec>

Tests `<spec path>` (Approved) against `<build path>` (Approved), using the checks in `<plan path>` (Approved). Development org `<alias>`.

## 1. What was tested

<!-- The version build.md says is in the org, and a read-only check that the org still holds it: the deployed components, or for a data load, the record counts build.md recorded. If the org holds something else, stop and say so. -->

- Version: <commit, and the deployment job or data load, from build.md>
- Checked in the org: <how, and the result>

## 2. Org test runs

<!-- All tests in the org, against the deployed version. Say what each run exercised and the coverage of the story's classes. Write "None: this story has no automated tests" for a configuration or data story, and say how its criteria are checked instead. -->

| Run    | Scope   | Version exercised | Result   | Story coverage |
| ------ | ------- | ----------------- | -------- | -------------- |
| `<id>` | <scope> | <commit>          | <result> | <coverage>     |

## 3. Acceptance criteria

<!-- Every criterion in the spec, how it was checked, and the result: passed, failed or not checked. -->

| Criterion | Checked by    | Result   |
| --------- | ------------- | -------- |
| 1         | <test, check> | <result> |

## 4. Manual checks

<!-- Each check from plan 4.9: who ran it, as which user and with what access, what they saw, and whether QA observed it or it rests on someone's report. Checks against another system's test endpoint send synthetic data only. -->

## 5. Defect retest

<!-- Include if the spec is a defect. The spec's steps to reproduce, run again: what was seen now. The test that failed before the fix (build.md section 3), and its result now. -->

## 6. Org changes during testing

<!-- Every [AUTH] step taken during testing: data created for checks, data sent to another system's test endpoint, and the clean-up. Each with the action, the target org alias, who authorised it (by role) and when. Data in another system is cleaned up by that system's owner: say who was asked, and whether it is done. -->

| Action   | Org       | Authorised by | Date   | Cleaned up |
| -------- | --------- | ------------- | ------ | ---------- |
| <action> | `<alias>` | <role>        | <date> | <yes, how> |

## 7. Failures

<!-- Each failure: what failed, what went back to /sdd-build (or the spec or plan), and the result after the fix. Write "None" if everything passed first time. -->

## 8. Not tested

<!-- What wasn't checked, and why. -->

## 9. Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here. -->
