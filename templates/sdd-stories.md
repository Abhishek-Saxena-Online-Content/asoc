Status: Draft

<!--
Template for the project's story list. /sdd-stories writes it from the requirements and design, each Approved or Partially approved, to the sizing rules in docs/workflow.md section 5. The PO approves it; the architect checks dependencies and sizes in review.
Each story fits one spec, one plan and one PR, can be tested alone, and delivers something a user or the PO can see. A foundation story is the exception, and the PO approves it by name (section 2). Defects and technical stories are added as rows like any other story: by the PO, or by anyone else as an unapproved change for the PO. They deliver a fix, or nothing visible to users, by design.
Use the tracker's keys once stories exist there. Until then, number them <KEY>-1, <KEY>-2 and so on, and never renumber.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a section marked "Optional" when it doesn't apply.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the PO, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <Project name>: stories

Sliced from `<requirements path>` (<Status>) and `<design path>` (<Status>).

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

## 7. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
