Status: Draft

<!--
Template for a story's report, report.md. /sdd-report writes it from the build and test records, each Approved or Partially approved. The tech lead approves it, then merges the PR.
It sums up; it adds no result of its own. Every statement here comes from build.md or test.md, and says which. The one exception is rollback steps, which may be cited from plan section 6 and marked "plan, untested".
Deployment and test-run IDs may be listed as evidence. Record IDs of data or users, org IDs, URLs and secrets never go in.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a section marked "Optional" when it doesn't apply.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the tech lead, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <KEY>-<n> report: <title from the spec>

Sums up `<build path>` (<Status>) and `<test path>` (<Status>), for `<spec path>` (<Status>) and `<plan path>` (<Status>). Branch `<branch>`.

## 1. What was delivered

<!-- Against the spec: how many criteria passed, failed and were not checked, from test.md section 3. What the story now does for users, in one short paragraph. Departures from the plan, from build.md section 2. For a defect, the cause and why the existing tests didn't catch it. -->

## 2. What remains open

<!-- Everything a reader must know before merging or releasing. -->

- **Required after delivery:** <assignments, activations and manual setup the story needs and didn't do; each an [AUTH] step>
- **Failed or not checked:** <criteria and checks, from test.md, with why>
- **Optional checks not done:** <manual checks not run, by number, and the criteria left "Not checked (manual check not run)", from test.md sections 3 and 4; persona logins not done, from build.md section 6; or "None". They don't block the merge>
- **Unverified:** <what was assumed and never observed>
- **Follow-up:** <defects or stories raised, by key, or "None">
- **Unapproved changes still open:** <by owner: document and item number, or "None">

## 3. Deployment order and rollback limits

<!-- The order the components must be deployed in beyond the development org, as build.md recorded it, and what a rollback can't undo: data already changed, effects in other systems, activations, changes made by hand. Rollback steps no record tried may be cited from plan section 6, marked "plan, untested". -->

## 4. PR description

<!-- The text the developer pastes into the pull request. Written from sections 1 to 3. Names the story key, links the spec, plan, build, test and report, and says what remains open. Nothing private. -->

```markdown
<KEY>-<n>: <title>

<What the story delivers, in two or three sentences.>

- Spec, plan, build, test and report: `<story folder path>`
- Criteria: <n passed, n failed, n not checked>; of the passes, <n> on a test run or org record, <n> on a person's report alone
- Open: <from section 2, including manual checks not run and criteria left not checked, or "Nothing">
```

## 5. What the templates missed

<!-- For each of this story's documents (spec, plan, build, test and this report): sections that didn't fit, and anything the templates had no place for, so they can be improved. Write "Nothing" if they fitted. -->

| Document | What didn't fit | Suggested change |
| -------- | --------------- | ---------------- |
| <doc>    | <what>          | <change>         |

Platform facts added to `docs/platform-facts.md`: <one line each, with the story and date, or "None">

## 6. Handover to release

<!-- Optional: large projects only. What a release to other orgs needs: components, order, manual steps, data, and checks after release. Releases are outside the workflow. -->

## 7. Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here. -->

## 8. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
