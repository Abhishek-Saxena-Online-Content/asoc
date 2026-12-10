Status: <Approved | Superseded>

<!--
Template for a decision record, in the decisions folder project.md names, as <NNNN>-<short-name>.md with the next free number.
It has no skill of its own: /sdd-design or /sdd-plan writes one when a decision needs recording, such as a departure from a standard, an exception to the constitution, or system-context work. The tech lead approves it.
Its Status is Approved or Superseded, never Draft. The skill leaves the first line as it is here; only the tech lead fills it in, with the Approval section. Until then the record is not in force, and the design or plan that relies on it can't be approved.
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

<!-- Filled in by the tech lead, never by Claude unless the tech lead says yes to this record. -->

- Approved by: <role>
- Date: <date>

## Superseded

<!-- Include if superseded. The date, who decided, why the record no longer holds, and the record or document that replaces it. The text above stays as it was. -->

## Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here. -->
