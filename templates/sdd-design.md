Status: Draft

<!--
Template for the project's solution design. /sdd-design writes it from the requirements, Approved or Partially approved. The architect owns and approves it.
It says how every feature is built in Salesforce, for the whole project. The split into stories is in stories.md, not here; each story's plan adds the build detail.
Written against docs/constitution.md, the standards in docs/standards/ and any extra standards project.md lists.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
Refer to requirements by number: F1 for a feature, R1 for a rule, OQ-1 for a question.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the architect, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <Project name>: solution design

Built from `<requirements path>` (<Status>). Written against `docs/constitution.md` and the standards in `docs/standards/`.

## 1. Design summary

<!-- The main choices in a few bullets: standard or custom objects, declarative or code and why, who sees what, how other systems connect. -->

## 2. Data model

<!-- One block per object, standard or custom. Every object and field gets a description when built; the help text here is what users see. -->

### 2.1 <Object label> (`<API name>`), <standard object | custom object | custom metadata type | platform event>

<!-- What one record means. Record name: auto number or text. Record types, if any, and why. For a standard object, the standard fields the design uses and the fields it adds. -->

| Label   | API name | Type   | Required    | Help text   |
| ------- | -------- | ------ | ----------- | ----------- |
| <label> | `<name>` | <type> | <yes or no> | <help text> |

Validation rules:

| Rule     | Condition   | Message, shown on the field it names |
| -------- | ----------- | ------------------------------------ |
| `<name>` | <condition> | <message>                            |

## 3. Relationships

<!-- For each: lookup or master-detail, required or not, and what happens on delete. -->

| From     | To       | Kind   | Required    | On delete   |
| -------- | -------- | ------ | ----------- | ----------- |
| <object> | <object> | <kind> | <yes or no> | <behaviour> |

## 4. Automation

### 4.1 Who owns what

<!-- One owner per responsibility: a Flow, Apex, a validation rule or a platform feature, never two. Say why each owner was chosen. -->

| Responsibility | Owner         | Why   |
| -------------- | ------------- | ----- |
| <what happens> | <owner, name> | <why> |

### 4.2 Record states

<!-- Include if records move through statuses. Each move, who or what makes it, and what guards it. -->

### 4.3 Flows

<!-- Include if the design uses Flows. Name, type, trigger and timing, entry condition, run context, and what it does. -->

### 4.4 Apex

<!-- Include if the design uses Apex. Each class or trigger, why Flow can't do the job, its sharing declaration, and its entry points. -->

### 4.5 Asynchronous and scheduled work

<!-- Include if work runs later, on a schedule or in the background. What starts it, how much it processes per run, how failures become visible. -->

### 4.6 Approvals and notifications

<!-- Include if records are approved or people are notified. Approver, entry criteria, channel (email, in-app, other), recipients and when. -->

## 5. Security model

### 5.1 Users and licences

<!-- Which licence each role from the requirements needs, and anything that licence can't access. -->

### 5.2 Sharing

<!-- Internal and external defaults per object, role hierarchy changes, sharing rules, groups and queues. -->

### 5.3 Permission sets

<!-- Focused permission sets and groups per persona, the base permission set, and custom permissions. No profile changes. -->

### 5.4 Work that runs in system context

<!-- Each piece, why it needs system context, and its scope. Each needs a decision record. Write "None" if everything runs as the user. -->

### 5.5 Sensitive data

<!-- Fields holding personal, financial or health data, who may see them, and how that is enforced. -->

## 6. Integrations

<!-- Include if the project exchanges data with another system. One block per system. -->

### 6.1 <System>

- **Direction and trigger:** <inbound or outbound; what starts each exchange>
- **Authentication:** <Named Credential and External Credential for outbound; integration user, permission set and connected or external client app for inbound. Names only, never values>
- **Contract:** <operations, request and response, error cases, versioning>
- **Volumes and limits:** <calls per day, payload sizes, timeouts, API limits>
- **Failures:** <retries, idempotency, how users or admins see a failure>

## 7. User interface

<!-- Apps, tabs, record pages, layouts, actions, list views and screen Flows, for each role. Which devices. Making any page an org or app default is a high-impact change. -->

### 7.1 Lightning Web Components

<!-- Include if the design needs custom components. Purpose, where placed, data access (Lightning Data Service or Apex), and accessibility needs. -->

## 8. Reporting

<!-- Include if the requirements ask for reports or dashboards. Report types, reports, dashboards, folders and who can see them, and the running user of each dashboard. A dashboard that runs as a named user stores that user name in source, so prefer dashboards that run as the viewer. -->

## 9. Configuration an administrator can change

<!-- Include if values must change without a release. -->

| Setting   | Kept as                                                         | Changed by |
| --------- | --------------------------------------------------------------- | ---------- |
| <setting> | <custom metadata in source, data loaded per org, or Setup only> | <role>     |

## 10. Data loads and migration

<!-- Include if data must be loaded. Source, volumes, mapping, load order, external IDs, effect of automation and validation rules during the load, reconciliation, and rollback. Development orgs get synthetic data only. -->

## 11. Volumes and limits

<!-- Expected record counts and growth, the largest operation in one transaction, and the limits that matter. -->

## 12. Languages and locales

<!-- Include if there is more than one language, currency or time zone. Translations, currency handling, and date and time behaviour. -->

## 13. Environments and release path

<!-- Optional: large projects only. Orgs in the path, who owns them, and how changes move between them. Releases are outside the workflow. -->

## 14. Shared components and cross-team interfaces

<!-- Optional: large projects only. Components several teams use, the owning team of each, and the contracts between teams. -->

## 15. Org facts to verify

<!-- What the design assumes about the org and has not checked. Each story's plan checks the facts it depends on. -->

## 16. Constitution check

<!-- Every principle in docs/constitution.md, and how the design meets it. -->

| Principle  | How this design meets it |
| ---------- | ------------------------ |
| 1. <title> | <how>                    |

## 17. Questions and decisions

<!-- Questions the requirements left open, as OQ-n with answers and dates; design decisions with their reasons. /sdd-review writes its numbered questions and the answers here. Business rules are decided by the PO only. -->

## 18. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
