Status: Draft

<!--
Template for the project's story list. /sdd-stories writes it from the approved requirements and design, to the sizing rules in docs/workflow.md section 5. The PO approves it; the architect checks dependencies and sizes in review.
Each story fits one spec, one plan and one PR, can be tested alone, and delivers something a user or the PO can see. A foundation story is the exception, and the PO approves it by name (section 2). Defects and technical stories are added as rows like any other story, which sends an Approved list back to Draft for the PO; they deliver a fix, or nothing visible to users, by design.
Use the tracker's keys once stories exist there. Until then, number them <KEY>-1, <KEY>-2 and so on, and never renumber.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a section marked "Optional" when it doesn't apply.
A person approves: they change the first line to "Status: Approved" and add "Approved: <role>, <date>" under it.
-->

# <Project name>: stories

Sliced from `<requirements path>` and `<design path>` (both Approved).

## 1. Stories

<!-- In delivery order. Kind: feature, foundation, defect or technical. "Delivers" names the design sections and components the story builds, changes or loads. "Depends on" lists stories, and anything outside the project the story waits for. -->

| Key     | Kind    | Business outcome | Features | Delivers (design refs)  | Depends on |
| ------- | ------- | ---------------- | -------- | ----------------------- | ---------- |
| <KEY>-1 | feature | <outcome>        | F1       | <components> (2.1, 5.3) | None       |

## 2. Foundation stories

<!-- Stories that deliver groundwork several stories need rather than visible behaviour. Each must still be testable alone. The PO's approval of this list approves each by name. Write "None" if there are none. -->

| Key     | Why it can't be part of a visible story | How it is tested |
| ------- | --------------------------------------- | ---------------- |
| <KEY>-n | <reason>                                | <how>            |

## 3. Coverage

<!-- Every feature maps to at least one story. Every component in the design belongs to exactly one story. -->

| Feature | Stories |
| ------- | ------- |
| F1      | <KEY>-1 |

Design components in no story: <none, or the list and why>.

## 4. Sizing notes

<!-- Only stories whose size or split needs explaining: why it is one story and not two, or why two stories and not one. -->

## 5. Waves and teams

<!-- Optional: large projects only. Waves of stories, the team that owns each story, and shared components with their owning story and team. -->

## 6. Questions and decisions

<!-- /sdd-review writes its numbered questions and the answers here, including the architect's checks of dependencies and sizes. -->
