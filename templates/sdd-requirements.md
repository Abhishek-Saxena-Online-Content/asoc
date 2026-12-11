Status: Draft

<!--
Template for the project's requirements. /sdd-requirements writes it with the PO, from the PO's source material. The PO owns and approves it.
Business language only: features, not stories, and no Salesforce objects, fields, API names or components. Those belong in the design.
Synthetic examples only: no customer or personal data.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the PO, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <Project name>: business requirements

## 1. Background

<!-- How the work is done today, what goes wrong, and why the business wants to change it. A short paragraph or two. -->

## 2. Goals

<!-- The outcomes the business wants, each one observable or measurable. Not features. -->

- <goal>

## 3. People

<!-- Business roles, not Salesforce profiles. Include outside parties who never log in, such as customers or other systems' owners. -->

| Role   | What they do | How many   |
| ------ | ------------ | ---------- |
| <role> | <activities> | <estimate> |

## 4. What the business keeps track of

<!-- The things the business records, in its own words. This is the glossary every later document uses. -->

| Item   | Meaning   |
| ------ | --------- |
| <item> | <meaning> |

## 5. The process

<!-- The end-to-end process across features, as numbered steps. Name the states a record moves through, if it has any. -->

1. **<Step>.** <what happens, who does it>

## 6. Features

<!-- One block per feature: a capability the business needs, larger than a story. /sdd-stories slices these into stories after the design. Number them F1, F2 and so on, and never renumber. -->

### F1: <feature name>

- **Who:** <roles from section 3>
- **Need:** <what they must be able to do, and why>
- **Process steps:** <steps from section 5 this feature covers, or "none" for a feature outside the process, such as a report or a data load>
- **Rules:** <rule numbers from section 7>
- **Priority:** <must | should | later>

## 7. Business rules

<!-- Rules and values the business decides. Number them; say where a rule applies when it differs by country, team or product. Mark any value an administrator must be able to change without a release. -->

| #   | Rule   | Value   | Applies to       | Admin can change |
| --- | ------ | ------- | ---------------- | ---------------- |
| R1  | <rule> | <value> | <scope or "all"> | <yes or no>      |

## 8. Reporting

<!-- Include if the business needs reports or dashboards. Who needs to see what, how often, and what each measure means. -->

## 9. Other systems

<!-- Include if data moves between this project and another system. For each: what goes in or out, when, how much, who owns the other system, and what must happen when it is unavailable. No addresses or keys. -->

## 10. Data to bring in

<!-- Include if existing data must be loaded or migrated. What data, from where, roughly how much, how old, and who confirms it loaded correctly. -->

## 11. Non-functional needs

<!-- Every project answers each line, even if only "None known". -->

- **Volumes:** <records per day or year, users, peak times>
- **Devices and places:** <desktop, mobile, offline, countries>
- **Languages and time zones:** <list, or one>
- **Accessibility:** <standard to meet, or "Salesforce defaults">
- **Sensitive data:** <personal, financial or health data, and who may see it>
- **Retention and compliance:** <how long data is kept, laws or policies that apply>
- **Availability and timing:** <hours of use, deadlines the system must meet>

## 12. Constraints and assumptions

<!-- Fixed dates, budgets, licences, policies, or systems that must stay as they are. Assumptions the PO has made that the design must not contradict. -->

## 13. Out of scope

<!-- What the business has decided not to do now, so nobody builds it. -->

## 14. Feature areas and owners

<!-- Optional: large projects only. Which PO owns which features, and which rules are shared across areas. -->

## 15. Questions and decisions

<!-- Open questions as OQ-1, OQ-2 and so on, each with its answer and date once decided. /sdd-review writes its numbered questions and the answers here. Business rules are decided by the PO only. -->

## 16. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". An item that adds, changes or removes a business rule or an acceptance criterion is settled by the PO before /sdd-build starts. Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
