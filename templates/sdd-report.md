Status: Draft

<!--
Template for a story's report, report.md. /sdd-report writes it from the Approved build and test records. The tech lead approves it, then merges the PR.
It sums up; it adds no result of its own. Every statement here comes from build.md or test.md, and says which.
Deployment and test-run IDs may be listed as evidence. Record IDs of data or users, org IDs, URLs and secrets never go in.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a section marked "Optional" when it doesn't apply.
A person approves: they change the first line to "Status: Approved" and add "Approved: <role>, <date>" under it.
-->

# <KEY>-<n> report: <title from the spec>

Sums up `<build path>` (Approved) and `<test path>` (Approved), for `<spec path>` and `<plan path>` (both Approved). Branch `<branch>`.

## 1. What was delivered

<!-- Against the spec: how many criteria passed, failed and were not checked, from test.md section 3. What the story now does for users, in one short paragraph. Departures from the plan, from build.md section 2. For a defect, the cause and why the existing tests didn't catch it. -->

## 2. What remains open

<!-- Everything a reader must know before merging or releasing. -->

- **Required after delivery:** <assignments, activations and manual setup the story needs and didn't do; each an [AUTH] step>
- **Failed or not checked:** <criteria and checks, from test.md, with why>
- **Unverified:** <what was assumed and never observed>
- **Follow-up:** <defects or stories raised, by key, or "None">

## 3. Deployment order and rollback limits

<!-- The order the components must be deployed in beyond the development org, and what a rollback can't undo: data already changed, effects in other systems, activations. -->

## 4. PR description

<!-- The text the developer pastes into the pull request. Written from sections 1 to 3. Names the story key, links the spec, plan, build, test and report, and says what remains open. Nothing private. -->

```markdown
<KEY>-<n>: <title>

<What the story delivers, in two or three sentences.>

- Spec, plan, build, test and report: `<story folder path>`
- Criteria: <n passed, n failed, n not checked>
- Open: <from section 2, or "Nothing">
```

## 5. What the templates missed

<!-- For each of this story's documents (spec, plan, build, test and this report): sections that didn't fit, and anything the templates had no place for, so they can be improved. Write "Nothing" if they fitted. -->

| Document | What didn't fit | Suggested change |
| -------- | --------------- | ---------------- |
| <doc>    | <what>          | <change>         |

## 6. Handover to release

<!-- Optional: large projects only. What a release to other orgs needs: components, order, manual steps, data, and checks after release. Releases are outside the workflow. -->

## 7. Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here. -->
