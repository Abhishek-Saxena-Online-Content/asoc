Status: Draft

<!--
Template for a story's build record, build.md. /sdd-build writes it while it builds, from the plan, which may be Partially approved. The developer owns and approves it, and /sdd-test starts from it once it is Approved or Partially approved.
It says what happened, not what was intended: report only what was run and observed. A check not run is not passing.
Local checks, deployment validation and deployment stay apart, and each names the version it used.
Deployment and test-run IDs may be listed as evidence. Record IDs of data or users, org IDs, URLs and secrets never go in.
It holds the current round only. A failure in testing starts a new round: /sdd-build replaces each section with the new round's results, and the old round keeps one line under "Earlier rounds". The developer's yes approves the record again.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the developer, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <KEY>-<n> build: <title from the spec>

Built from `<plan path>` (<Status>) for `<spec path>` (<Status>). Branch `<branch>`, commits <list>. Development org `<alias>`. Round <n>.

Earlier rounds: <one line each: round, date, commit, validation and deployment job IDs, outcome; or "None">

## 1. Org checks

<!-- The read-only checks in plan section 3, each with its result, including the Org baseline facts the story relies on and the platform-behaviour checks, which run before the first deployment. Any result that conflicts with the plan stops the build, and a failed platform-behaviour check stops it before anything is deployed: say what happened next. -->

| Check   | Result   |
| ------- | -------- |
| <check> | <result> |

## 2. Departures from the plan

<!-- Anything built differently from the plan, or not built: what, why, and who agreed. A departure that changes the plan is proposed in the plan as an unapproved change for the tech lead, and named here by its number ("plan.md U<n>"); building and validation may go on, but nothing is deployed until the tech lead settles it. One that departs from the design needs the architect too. Write "None" if the plan was followed as written. -->

## 3. Before the change

<!-- Include if the spec is a defect or a technical story. For a defect: the test from plan 4.10, run before the fix, how it was run, and that it failed with the defect's symptom (a failure to compile doesn't count); or the manual check run before the fix and what was seen; then the cause, as found, and why the existing tests didn't catch it. For a technical story: the results plan 4.11 compares, taken before the change. -->

## 4. Local checks

<!-- Every local check the plan lists: formatting, linting, Jest, static analysis, and the technical checks in plan 4.8. -->

| Check   | Version  | Result   |
| ------- | -------- | -------- |
| <check> | <commit> | <result> |

## 5. Deployment validation

<!-- Check-only: nothing persisted. The test level and why, as the plan gives it. Write "Not run" and why, if the plan didn't call for it. -->

| Job    | Version  | Components | Test level and tests | Outcome   |
| ------ | -------- | ---------- | -------------------- | --------- |
| `<id>` | <commit> | <n of m>   | <level, result>      | <outcome> |

## 6. Deployment

<!-- Each deployment, and the read-only check after it: every expected component created or changed, and nothing else. Flows are deployed as Draft. Before each deployment, the gate in docs/workflow.md section 4: every document the story relies on is Approved, with no unapproved changes. Write "None: this story deploys nothing" for a story with no metadata. -->

Deployment gate: <date: requirements, design, story list, spec, plan and decision records <numbers> all Approved, none with unapproved changes>

| Job    | Version  | What    | Outcome   |
| ------ | -------- | ------- | --------- |
| `<id>` | <commit> | <scope> | <outcome> |

Persona check: <after each deployment that changed access: the read-only checks by the org checker and their results (required); then, for each test persona, the role who logged in as it, the pages opened and what they saw, or "Login not done (optional)". Or "Not needed: no deployment changed access">

## 7. Org changes

<!-- Every [AUTH] step taken during build, in order: the action, the target org alias, who did it (the skill, or a person by role for steps done by hand, such as entering credential values), who authorised it (by role), and when. Deployments, activations after a debug run, permission assignments, credential values, data. Never the values themselves. Steps the plan lists but build didn't take go in section 9. An activation gives the debug run's result, or says it was not reported. A change made by hand outside a plan step is recorded here at once, marked "Not a plan step", with who did it and whether it changes what was built or tested. -->

| Step | Action   | Org       | Done by         | Authorised by | Date   |
| ---- | -------- | --------- | --------------- | ------------- | ------ |
| <n>  | <action> | `<alias>` | <skill or role> | <role>        | <date> |

## 8. Data load results

<!-- Include if the story loads data. The file loaded (synthetic only), then per object: rows read, loaded and rejected, the reason for each kind of rejection, the reconciliation against the source, and the result of a second run. -->

## 9. Ready for test

<!-- What /sdd-test needs: the version deployed, what is active or assigned, and anything from the plan not done yet, with why. -->

- Version in the org: <commit, and the deployment job or data load that put it there>
- Active and assigned: <Flows active, permission sets assigned to test users, or "None">
- Not done: <plan steps not taken and why, or "None">

## 10. Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here. -->

## 11. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
