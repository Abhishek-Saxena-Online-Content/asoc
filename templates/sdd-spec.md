Status: Draft

<!--
Template for a story's spec. /sdd-spec writes it with the PO, from the story's row in stories.md and the requirements and design, each Approved or Partially approved. The PO owns and approves it.
Business only. It later becomes the story in the issue tracker, so it reads as plain business language: no objects, fields, API names, components, metadata or Salesforce feature names. Those go in the plan, and so do technical checks from the standards.
In review, the tech lead checks it can be built and QA checks every criterion is testable. Neither approves it.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the PO, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <KEY>-<n>: <business outcome, from stories.md>

Source: `<stories path>` (the <KEY>-<n> row), `<requirements path>` (<features and rules>) and `<design path>`.

Depends on: <stories, or anything outside the project, this story needs first; or "None">.

## 1. The story

<!-- One sentence in the form below, then a short paragraph on what changes, for whom. For a defect, the sentence states the behaviour that should have been there. For a technical story, name the people it protects as the role. -->

As a <role>, I want <capability>, so that <benefit>.

<What changes for the people involved.>

### 1.1 Foundation story

<!-- Include if stories.md lists this as a foundation story the PO approved by name. What later stories rely on, and how this one is still tested alone. -->

### 1.2 Defect

<!-- Include if the story fixes a defect. In business language, with synthetic examples only. The steps to reproduce become a criterion in section 3, and the plan adds a test that fails before the fix. If no approved criterion or rule says what should happen, this is new behaviour, not a defect: the PO decides it. -->

- **What happens now:** <what a user does and what they see>
- **What should happen:** <the expected result, and its source: the spec criterion (<KEY>-<n>, criterion <n>) or the rule it breaks>
- **How to reproduce it:** <numbered steps a business user can follow, from a stated starting point>
- **Who is affected, and since when:** <roles, how many, from which release or date if known>
- **Workaround until it is fixed:** <what users do meanwhile, or "None">

### 1.3 Technical story

<!-- Include if the story changes how something is built, not what users can do: an upgrade, a replacement, a fix to a platform limit. Say why in terms the PO can weigh, such as a deadline, a risk or a cost, without technical names. Each item under "must not change" becomes a criterion in section 3. -->

- **Why it is needed:** <the deadline, risk or cost, and what happens if it isn't done>
- **What must not change for users:** <the behaviours, screens, messages and results that stay exactly as they are>
- **What users may notice:** <anything visible during or after the change, such as a short time when a feature is unavailable, or "Nothing">

## 2. Business rules

<!-- The rules this story enforces, in business terms, with their source. Values come from the requirements or the PO, never from assumption. -->

| #   | Rule   | Source                      |
| --- | ------ | --------------------------- |
| 1   | <rule> | <R-number, OQ-number or PO> |

## 3. Acceptance criteria

<!--
Numbered once across the whole spec, never renumbered after approval. A criterion added later takes the next free number and goes in the section for its topic, so numbers may run out of order there; a removed criterion's number is not reused. Each criterion names who acts, what they do, and the result they see, so QA can check it.
Cover the cases the business cares about: what is allowed and refused, boundaries such as equal dates or limits, empty and missing values, many records at once, and who can and can't do it.
Use the roles from the requirements. Define any role used here in business terms below.
-->

In these criteria, "<role>" means <who, in business terms>.

### 3.1 <area of behaviour>

1. <who> can <do what>, and <what they see>.

### 3.2 Who can see and do what

<!-- Who can see, create, change and remove what this story touches, and who can't. Write "No change to who can see or do what" if that is true. -->

### 3.3 What users see on screen

<!-- Include if users see something new or changed. What appears where, in what order, on which devices; what they see when there is nothing to show or something fails; and that it works by keyboard and screen reader. -->

### 3.4 Messages

<!-- Include if the story shows errors, warnings or confirmations. The exact wording, and where it appears. -->

### 3.5 Reports and dashboards

<!-- Include if the story adds or changes reports. What each shows, its filters and groupings, and who can see it. -->

### 3.6 Other systems

<!-- Include if the story exchanges data with another system. What is sent or received and when; what users see when the other system is down, slow or refuses; and that a repeat never creates a duplicate. -->

### 3.7 Data to load

<!-- Include if the story loads data. What data and from where, how much, what "loaded correctly" means, what happens to rows that are wrong or duplicated, and who confirms the result. The story is proved with synthetic data; loading real data is a release step outside the workflow. -->

## 4. Out of scope

<!-- What a reader might expect here but this story doesn't do: later stories (by key), and things not done at all. -->

- <item> (<KEY>-<n>, or "not planned")

## 5. Impact on other teams

<!-- Optional: large projects only. Other teams' stories or users this story affects, and who was told. -->

## 6. Questions and decisions

<!-- Open questions, and decisions with their dates. /sdd-review writes its numbered questions and the answers here, including the tech lead's buildability check and QA's testability check. Business rules are decided by the PO only. -->

## 7. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". An item that adds, changes or removes a business rule or an acceptance criterion is settled by the PO before /sdd-build starts. Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
