Status: Draft

<!--
Template for a decision record, in the decisions folder project.md names, as <NNNN>-<short-name>.md with the next free number.
It has no skill of its own: /sdd-design or /sdd-plan writes one when a decision needs recording, such as a departure from a standard, an exception to the constitution, or system-context work. The tech lead approves it.
Statuses, owners and changes follow docs/workflow.md section 4. The tech lead owns it. Its Status is Draft, Partially approved, Approved or Superseded. It starts as Draft and is not in force until the tech lead approves it: the first line becomes "Status: Approved" and the Approval section is filled in. The design or plan that relies on it can't be approved while it is Draft. Anyone else proposes a change under "Unapproved changes", never in the body.
An Approved record is never edited to change its decision. When it no longer holds, the tech lead changes its first line to "Status: Superseded" and fills in the Superseded section; the record is kept.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a section marked "Include if" when it doesn't apply; the tech lead adds Superseded back when it is needed.
-->

# <NNNN>: <the decision, in a few words>

- Date: <date written>
- Scope: <project-wide, or story <KEY>-<n>>; written by <`/sdd-design` | `/sdd-plan`> for `<design or plan path>`, section <n>
- Departs from: <the standard and the rule, quoted, with its path | constitution principle <n> | nothing: records a choice between options>
- Constitution: <no exception | exception to principle <n>>

## Context

<!-- The facts that make the decision necessary, as checked, with the date. Why the rule can't be followed, or why the choice matters. No assumption stated as fact. -->

## Options considered

<!-- Every option, following the rule as written included, and why each was taken or rejected. -->

## Decision

<!-- What will be done, exactly, and what it covers. -->

## Unverified points

<!-- Include if the decision rests on anything not yet confirmed. Each point and the check that will confirm it. -->

| Unverified point | Checked by |
| ---------------- | ---------- |
| <point>          | <check>    |

## Consequences

<!-- What follows: what the plan or build must do because of it, what happens if a check fails, what it does not cover, and when it should be looked at again. -->

## Approval

<!-- The latest approval only. Filled in by the tech lead, never by Claude unless the tech lead says yes to this record in that sitting. -->

- Approved by: <role>
- Date: <date>

## Superseded

<!-- Include if superseded. The date, who decided, why the record no longer holds, and the record or document that replaces it. The text above stays as it was. -->

## Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here. -->

## Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". An item may correct the record but never change its decision: that needs a new record that supersedes this one. Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
