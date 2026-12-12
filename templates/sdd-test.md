Status: Draft

<!--
Template for a story's test record, test.md. /sdd-test writes it for QA, from the spec, plan and build record, each Approved or Partially approved. QA owns and approves it.
It tests what build.md says was deployed. Report only what was run and observed: a test not run is not passing, and nothing unverified is called working.
A failure goes back to /sdd-build for a new round. A failure that shows the spec or plan is wrong is proposed in that document as an unapproved change for its owner. Tests are never weakened to make a run pass.
It holds the current round only. A new round replaces each section, and the old round keeps one line under "Earlier rounds".
Deployment and test-run IDs may be listed as evidence. Record IDs of data or users, org IDs, URLs and secrets never go in.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the QA, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <KEY>-<n> test: <title from the spec>

Tests `<spec path>` (<Status>) against `<build path>` (<Status>), using the checks in `<plan path>` (<Status>). Development org `<alias>`. Round <n>.

Earlier rounds: <one line each: round, date, commit tested, test-run IDs, outcome; or "None">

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

<!-- Every criterion in the spec, how it was checked, the result (passed, failed or not checked), and the evidence the result rests on: an Apex or Jest run (by ID), an org record read back by query, what Claude saw, or a person's report (by role). A result that rests on a report alone says so. A criterion whose only check is a manual check that was not run is "Not checked (manual check not run)", never "Passed"; that doesn't stop QA approving this record. -->

| Criterion | Checked by    | Result   | Evidence                                               |
| --------- | ------------- | -------- | ------------------------------------------------------ |
| 1         | <test, check> | <result> | <run ID, org record, seen by Claude, report by <role>> |

## 4. Manual checks

<!-- Manual checks are optional. Every check from plan 4.9, whether run or not, with its full instructions, so anyone can run it later. Mark each "Run", "Not run (optional)" if QA didn't choose it, or "Not run" with why, if QA chose it and it could not be finished. For a check that was run: who ran it (role), as which test persona and with what access, what they saw, with message wording word for word, and whether QA observed it or it rests on someone's report. Checks against another system's test endpoint send synthetic data only. Write "None: the plan has no manual checks" if that is true. -->

QA's choice: <all, some (M<n>, M<n>), or none>, <date>

### M<n>: <short title from the plan>

- **Criterion:** <spec criterion number; "manual only" if the plan says so>
- **Setup:** <from the plan>
- **Persona:** <test persona and their access; the role that runs the check>
- **Action:** <from the plan>
- **Expected result:** <from the plan>
- **Clean-up:** <from the plan>
- **Outcome:** <"Run": who ran it (role), what was seen, word for word, and whether QA observed it or it rests on a report; or "Not run (optional)"; or "Not run": why>

## 5. Defect retest

<!-- Include if the spec is a defect. The spec's steps to reproduce, run again: what was seen now. The test that failed before the fix (build.md section 3), and its result now. -->

## 6. Org changes during testing

<!-- Every [AUTH] step taken during testing: data created for checks, data sent to another system's test endpoint, and the clean-up. Each with the action, the target org alias, who authorised it (by role) and when. An authorisation is a yes in words to the step named; one asked for and not yet given is written "Pending", and test.md can't be approved while one is pending, unless the tech lead decides it stands and that is recorded here. A change made by hand outside a plan step is recorded here at once, marked "Not a plan step", with whether it changes what was tested. Data in another system is cleaned up by that system's owner: say who was asked, and whether it is done. -->

| Action   | Org       | Authorised by | Date   | Cleaned up |
| -------- | --------- | ------------- | ------ | ---------- |
| <action> | `<alias>` | <role>        | <date> | <yes, how> |

## 7. Failures

<!-- Each failure in this round: what failed, and what went back to /sdd-build, or the unapproved change proposed in the spec or plan ("spec.md U<n>"). The result after the fix belongs to the next round. Write "None" if nothing failed. -->

## 8. Not tested

<!-- What wasn't checked, and why: including each manual check not run, and each criterion left "Not checked (manual check not run)". -->

## 9. Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here. -->

## 10. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
