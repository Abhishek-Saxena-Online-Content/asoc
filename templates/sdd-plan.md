Status: Draft

<!--
Template for a story's plan. /sdd-plan writes it for the tech lead, from the spec and design, each Approved or Partially approved. The tech lead owns and approves it; the architect also approves it if it departs from the design.
Planning only, and where all technical detail goes: components, metadata and API names, tests, the technical checks from the standards, and every step that changes an org, marked [AUTH].
Nothing is built while it is Draft. /sdd-build follows sections 2 to 5; /sdd-test runs the checks in sections 4 and 5 that belong to QA.
Every section stays. Where a section has nothing to say, write "None" and why. Delete a block marked "Include if" when it doesn't apply.
Statuses, owners and changes follow docs/workflow.md section 4. The owner, the tech lead, edits the body and approves it: the first line becomes "Status: Approved", with "Approved: <role>, <date>" under it. Anyone else proposes a change under "Unapproved changes", never in the body. The body shows only what is true now.
-->

# <KEY>-<n> plan: <title from the spec>

Built from `<spec path>` (<Status>). Every component and test here traces to that spec, and through it to `<design path>`.

Read for this plan: `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, <the other standards that apply>, <extra standards from project.md>, `docs/platform-facts.md`, and the Org baseline in `project.md`.

## 1. Constitution principles

<!-- Every principle in docs/constitution.md. Say how the plan meets each one it touches, and why the others don't apply. -->

| Principle  | How the plan meets it |
| ---------- | --------------------- |
| 1. <title> | <how>                 |

## 2. What is built

### 2.1 Components, in build order

<!-- Every component the story creates or changes, with its path under the package directory. Data the story loads goes in 2.8, not here. Write "None: this story changes no metadata" if that is true. -->

| #   | Component | Type   | Path     | New or changed | Design ref | Criteria |
| --- | --------- | ------ | -------- | -------------- | ---------- | -------- |
| 1   | `<name>`  | <type> | `<path>` | <new>          | <ref>      | <n>      |

### 2.2 Objects and fields

<!-- Include if the story adds or changes objects, fields or validation rules. Field type, required level, help text, description and field access; validation rule condition, message and error field. Required fields take no field permissions. -->

### 2.3 Automation

<!-- Include if the story adds or changes a Flow, trigger or Apex. The owner of each responsibility. For a Flow: type, trigger, entry condition, run context, elements, fault handling, and Draft status. For Apex: classes, sharing declaration, entry points, and each callable contract (inputs, nulls, outputs, errors, transaction). -->

### 2.4 Lightning Web Components

<!-- Include if the story adds or changes a component. Targets and placement (which page, and whether activating or assigning it is an [AUTH] step), data access, the states it shows, events, accessibility, and the Apex contract it calls. -->

### 2.5 Integration

<!-- Include if the story calls or is called by another system. Named Credential and External Credential (names only; entering secret values is a manual [AUTH] step), or the inbound integration user and its access. Endpoint path and method, request and response, timeout, retries and idempotency, the asynchronous boundary (no callout after uncommitted DML), error handling, and what is logged and redacted. -->

### 2.6 Access

<!-- Every permission set change: objects, fields, classes, tabs, apps, custom permissions, external credential principals. Every new field goes in the base permission set named in project.md. No profile changes: page layout and record type assignments live on profiles, so changing them needs agreement first or a manual Setup step. Sharing changes, and system-context work with its reason and decision record. -->

### 2.7 Reports and dashboards

<!-- Include if the story adds or changes reports. Report types, folders and their sharing, dashboards and their running user. A dashboard that runs as a named user puts that user name in source, which the constitution forbids: run it as the viewer, or set the running user by hand in Setup as an [AUTH] step. -->

### 2.8 Data load

<!-- Include if the story loads data. The load file and where it lives (synthetic only for the development org), mapping, external IDs, object order, tool and batch size, automation and validation rules that fire during the load and how that is handled, duplicates, error rows, reconciliation, and how a load is undone. Loading real data is a release step outside the workflow. -->

### 2.9 Configuration and manual setup

<!-- Include if the story needs custom metadata records, settings, or Setup steps that are not in source. Each manual step is listed in section 5 and marked [AUTH] if it changes the org. -->

### 2.10 Overlap with other stories

<!-- Optional: large projects only. Components in 2.1 that other open stories also change, and how the conflict is avoided. -->

## 3. Org facts to check first

<!-- Read-only checks before anything is built. If a result conflicts with the plan, build stops and the plan is reviewed again. -->

- Org identity, as `CLAUDE.md` requires, against `project.md` and `project.local.md`.
- The org's API version, and that every feature the plan uses is supported at the project's API version.
- Existing automation, validation rules and duplicate rules on every object this story writes to, by deployment or by data.
- Name clashes for every new component.
- A retrieved sample for each metadata type new to the repository (`docs/standards/metadata.md`).
- The Org baseline facts in `project.md` this story relies on, and the test personas it uses: still as recorded.
- <Checks specific to this story: layouts and pages in use, credentials present, record counts before a load, and so on.>

Platform behaviours this plan relies on. Each gets a test or a read-only check that `/sdd-build` runs before the first deployment; a failure stops the build before anything is deployed. Write "None" if the plan relies on none.

| Behaviour   | In `docs/platform-facts.md` | Test or read-only check | Result needed   |
| ----------- | --------------------------- | ----------------------- | --------------- |
| <behaviour> | <the line, or "Not yet">    | `<test or query>`       | <what it shows> |

## 4. Tests and checks

### 4.1 Criteria map

<!-- Every acceptance criterion in the spec has at least one test or named check. Kind: Apex, Jest, Flow test, data check, local check or manual. Prefer an automated test wherever one can do the job. Coverage: "automated" if at least one automated test or check covers the criterion; "manual only" if only manual checks in 4.9 do, with why no automated test can. A manual check is optional, so a "manual only" criterion is left "Not checked" in test.md if QA doesn't run its check. -->

| Criterion | Test or check | Kind   | Coverage                         |
| --------- | ------------- | ------ | -------------------------------- |
| 1         | `<name>`      | <kind> | <automated, or manual only: why> |

### 4.2 Test data and users

<!-- The shared helper and what it creates. Test users built from a minimal profile plus the permission sets under test, by name, never by ID. Synthetic values only. Manual checks use the project's test personas from project.md's Org baseline, by persona, never by username. A persona the story needs that doesn't exist yet is created by /sdd-project first, as an [AUTH] step. Turning an existing persona on or off, within the number the licences allow active at once, is this plan's own [AUTH] step, with its clean-up, and so is a temporary assignment for a check. -->

### 4.3 Apex tests

<!-- Include if the story has Apex or record-triggered automation. Each class and test, what it proves and the criteria it covers. Cover what applies from testing.md: positive, negative, boundary, empty input, a bulk case of 200, no-op, repeated run, and permission cases in user mode. -->

### 4.4 Lightning Web Component tests

<!-- Include if the story has a component. Jest tests for loading, empty, success, error, retry, duplicate submission and stale responses, as they apply. -->

### 4.5 Callout tests

<!-- Include if the story makes callouts. Mocks for success, empty response, error status, malformed body, missing fields and exceptions, with assertions on the request sent. Never a real service. -->

### 4.6 Flow tests

<!-- Include if the story has a Flow. Entry, exclusion, each branch, empty data, bulk saves, re-entry and faults, as Flow tests or Apex DML tests. -->

### 4.7 Data checks

<!-- Include if the story loads data. Counts per object against the source, field values on a sample, relationships resolved, rejected rows explained, no duplicates, and the same result when the load runs twice. -->

### 4.8 Technical checks from the standards

<!-- Checks every story gets, whatever it builds. Add the ones its standards require. -->

- No profile files changed.
- Every new object, field, validation rule and Flow has a description.
- Every new field is in the base permission set, unless it is required at field level.
- No record IDs of data or users, org IDs, URLs or secrets in the change.
- Formatting, linting and static analysis on the changed files, as `CLAUDE.md` lists.

### 4.9 Manual checks

<!-- Checks QA may run by hand in the org. Every manual check is optional: /sdd-test asks QA which to run, and a check not run never blocks test.md approval or the merge. Write each one in full, so anyone can run it later without this plan's author. Number them M1, M2 and on. An optional check needs no role's agreement before the plan is approved; the [AUTH] steps it needs (turning a persona on, creating data, clean-up) still do, in section 5. Data the check creates is synthetic and its creation is an [AUTH] step. A check against another system's test endpoint sends synthetic data only, and is an [AUTH] step because data leaves the org. Write "None" if the story has no manual checks. -->

#### M<n>: <short title> (optional)

- **Criterion:** <spec criterion number; "manual only" if no automated test covers it>
- **Setup:** <what must be in place first, and the [AUTH] steps in section 5 it needs, by number>
- **Persona:** <test persona, by name, and their access; the role that runs the check>
- **Action:** <the steps, in order>
- **Expected result:** <what should be seen, messages word for word>
- **Clean-up:** <what to undo, and the [AUTH] step in section 5 that does it>

### 4.10 Test that fails before the fix

<!-- Include if the spec is a defect. The automated test that reproduces the defect, and how it is run against the code before the fix: Jest runs locally; an Apex or Flow test is run by a deployment validation of the test alone, with only that test specified, so nothing persists. The test must compile against the unfixed code and fail with the defect's symptom; a failure to compile proves nothing. build.md records the result. If no automated test can show the defect, as with a configuration defect, the manual check run before the fix, and why no test can. -->

### 4.11 Proof that nothing changed for users

<!-- Include if the spec is a technical story. Each "must not change" item in the spec, and the existing test or check that proves it: existing tests passing unchanged, a comparison of results before and after, or a manual check. Results compared before and after are taken in build, before the change. A test changed by the story says why the change keeps its meaning. A change to a file `CLAUDE.md` protects, such as the API version in sfdx-project.json, needs agreement first, recorded in section 8. -->

## 5. Delivery steps

<!-- In order. [AUTH] marks every step that changes the org: deployment, activation, data, permission assignment, credential values. Each needs authorisation naming the action and the target org. Say the test level for validation and deployment, and why. The rows below are the usual ones: add, remove or split rows to fit the story, such as activation, entering credential values, a data load, an assignment for the loading user, or a validation of a defect's test before the fix. "Who" is a skill, or a person by role for steps done by hand. Every manual or [AUTH] step names the role that does it. Every [AUTH] step records that role's agreement in "Agreed", with the date, before the plan is approved; optional steps write "Not needed (optional)". Step 5 is needed after any deployment that changes access: permission sets, profiles, layouts, record types, apps, tab settings, pages or sharing. Its read-only part is required; the login is optional. -->

| Step | What                                                                                                                                             | Who                           | [AUTH] | Agreed                |
| ---- | ------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------- | ------ | --------------------- |
| 1    | Org checks and platform-behaviour checks in section 3                                                                                            | /sdd-build                    |        |                       |
| 2    | Build section 2 locally, run local checks                                                                                                        | /sdd-build                    |        |                       |
| 3    | Deployment validation, test level <level>                                                                                                        | /sdd-build                    |        |                       |
| 4    | Deploy section 2.1 to the development org                                                                                                        | /sdd-build                    | [AUTH] | <role>, <date>        |
| 5    | Persona check, if step 4 changes access: read-only checks by the org checker (required); then, optional, log in as each persona and open <pages> | /sdd-build; <role> may log in |        | Not needed (optional) |
| 6    | Run all tests in the org                                                                                                                         | /sdd-test                     |        |                       |
| 7    | For the manual checks QA chooses to run only: turn on <personas>, create <data>                                                                  | /sdd-test                     | [AUTH] | <role>, <date>        |
| 8    | Manual checks in 4.9, optional: those QA chooses                                                                                                 | /sdd-test; <role>             |        | Not needed (optional) |
| 9    | Clean-up of what step 7 did: data the checks created, personas turned off                                                                        | /sdd-test                     | [AUTH] | <role>, <date>        |

## 6. After delivery, rollback and risks

- **Required after delivery:** <assignments, activations, manual setup; each an [AUTH] step this plan doesn't do>
- **Deployment order:** <one deployment, or the split and its order>
- **Rollback:** <how each change is undone, including data already changed and effects in other systems>
- **Risks and what stays unverified:** <list>

## 7. What this plan does not do

<!-- Nothing from the spec's out-of-scope list, and anything else a reader might expect: no assignments, no default pages, no files outside the story, and so on. -->

## 8. Questions and decisions

<!-- Points the spec leaves open, as questions rather than additions. Decisions from review, with dates. /sdd-review writes its numbered questions and the answers here. -->

## 9. Unapproved changes

<!-- Changes proposed by anyone but the owner (docs/workflow.md section 4). The body above stays as the owner approved it, and while any item is here the Status is "Partially approved". The owner settles each item: approved, its wording goes into the body and the item leaves this section; rejected, it becomes one line in "Questions and decisions" with the reason. Numbers are never reused. A document that relies on an item names it where it uses it, as "<document> U<n>". Write "None" when there are no items. -->

### U<n>: <short title>

- **Kind:** <add | change | remove>
- **Where:** <section, and the row, criterion or line>
- **Wording:** <the exact text to add, the new text, or the text to remove>
- **Proposed by:** <role>, <date>
- **Why:** <the reason>
- **Relied on by:** <documents and sections that use it, or "None">
