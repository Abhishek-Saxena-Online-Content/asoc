Status: Draft

<!--
Template for a story's build record, build.md. /sdd-build writes it while it builds, from the approved plan. The developer approves it, and /sdd-test starts only from an Approved build record.
It says what happened, not what was intended: report only what was run and observed. A check not run is not passing.
Local checks, deployment validation and deployment stay apart, and each names the version it used.
Deployment and test-run IDs may be listed as evidence. Record IDs of data or users, org IDs, URLs and secrets never go in.
If a failure in testing sends the story back to build, /sdd-build updates this record, it goes back to Draft, and the developer approves it again.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
A person approves: they change the first line to "Status: Approved" and add "Approved: <role>, <date>" under it.
-->

# <KEY>-<n> build: <title from the spec>

Built from `<plan path>` (Approved) for `<spec path>` (Approved). Branch `<branch>`, commits <list>. Development org `<alias>`.

## 1. Org checks

<!-- The read-only checks in plan section 3, each with its result. Any result that conflicts with the plan stops the build: say what happened next. -->

| Check   | Result   |
| ------- | -------- |
| <check> | <result> |

## 2. Departures from the plan

<!-- Anything built differently from the plan, or not built: what, why, and who agreed. A departure that changes the plan sends it back to Draft for a new approval before build goes on; one that departs from the design needs the architect too. Write "None" if the plan was followed as written. -->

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

<!-- Each deployment, and the read-only check after it: every expected component created or changed, and nothing else. Flows are deployed as Draft. Write "None: this story deploys nothing" for a story with no metadata. -->

| Job    | Version  | What    | Outcome   |
| ------ | -------- | ------- | --------- |
| `<id>` | <commit> | <scope> | <outcome> |

## 7. Org changes

<!-- Every [AUTH] step taken during build, in order: the action, the target org alias, who did it (the skill, or a person by role for steps done by hand, such as entering credential values), who authorised it (by role), and when. Deployments, activations after a debug run, permission assignments, credential values, data. Never the values themselves. Steps the plan lists but build didn't take go in section 9. -->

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
