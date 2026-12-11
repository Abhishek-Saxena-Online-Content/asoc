# Warranty Claims (WC)

Project configuration, as `docs/workflow.md` describes. It has no Status: changes are reviewed in the pull request. Private facts are in `project.local.md` beside this file, which git ignores.

History: 2026-12-10, headings "Metadata" and "Documents written before this workflow" renamed to match `templates/sdd-project.md`, and the template map added under Notes. Structure only: nothing about the project changed.

## Project

- Key: `WC`
- Name: Warranty Claims, the course app.

## Development org

- Alias `asoc`, a Developer Edition used only for this course. It is the only org this project may change. Always pass `--target-org asoc`, even though it is the default org.
- Identity, for the check in `CLAUDE.md`: OrganizationType `Developer Edition`. The expected Id is in `project.local.md`; a fresh clone has none, so ask the tech lead for it before any org work.
- The org has no source tracking. A bare retrieve or deploy fails: always pass `--metadata` or `--source-dir`, plus `--target-org asoc`.

## Org baseline

Checked by `/sdd-project WC` on 2026-12-11, read-only, `sf` CLI, after the identity check passed. Checked again on 2026-12-12, for WC-3 plan step 10: every fact as found below, except the Files setting, which has no query and was not read again. Usernames are in `project.local.md`.

| Fact                                   | Expected                                                                                                                                                         | Found                                                                                                                                                                                                                 | Checked: date and how                                                                                                                                                      |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Currency, and whether multi-currency   | Indian rupee (INR), single currency (design 12)                                                                                                                  | INR (`₹25,000.00`); multi-currency off. Set by hand from US dollars in WC-2 (build Q1)                                                                                                                                | 2026-12-11: `FORMAT(UnitPrice)` on `PricebookEntry`; `CurrencyType` not supported                                                                                          |
| Org time zone and locale               | Asia/Kolkata (design 12)                                                                                                                                         | Asia/Kolkata; locale and language en_US. Set by hand in WC-2 (build Q1)                                                                                                                                               | 2026-12-11: `Organization` query                                                                                                                                           |
| App users' time zone and locale        | Asia/Kolkata, en_IN (WC-2 spec Q12)                                                                                                                              | All four personas: Asia/Kolkata, en_IN. No other app users                                                                                                                                                            | 2026-12-11: `User` query                                                                                                                                                   |
| Licences free, per licence type        | One Salesforce licence per active persona                                                                                                                        | Salesforce: 4 total, 1 used by the administrator, so **at most three personas can be active at a time**. Salesforce Platform: 6 total, none used. The other active users are integration users on other licence types | 2026-12-11: `UserLicense`; active `User` count by licence                                                                                                                  |
| App users' profile                     | Minimum Access - Salesforce, with access from WC permission sets only (WC-2 plan 4.2)                                                                            | As expected                                                                                                                                                                                                           | 2026-12-11: `User` and `PermissionSetAssignment` queries on the personas                                                                                                   |
| Lightning Experience for app users     | Granted by `Claims_Base` (Lightning Experience User), not by the profile. `PreventClassicExperience` not granted, so users can switch to Classic (WC-2 build Q4) | As expected: true on `Claims_Base` only; false on `Claims_Agent`, `Claims_Reassign` and the profile. `PreventClassicExperience` false on all three                                                                    | 2026-12-11: `PermissionSet` and `Profile` queries                                                                                                                          |
| Page layouts on the app users' profile | Account Layout, Asset Layout, Claim Layout, Warranty Layout; no record types. In source as a profile file (decision record 0006)                                 | As expected: each object has its layout, no record-type rows. None of the four objects has record types                                                                                                               | 2026-12-11: Tooling `ProfileLayout` for the profile, object by object; `RecordType` query                                                                                  |
| Org settings stories need              | Path enabled (WC-2). Files: "Set file access to Set by Record" off, which WC-2's photo rule was built against                                                    | Path enabled. The Files setting off                                                                                                                                                                                   | 2026-12-11: `Settings:PathAssistant` retrieved to `reference/samples/`. The Files setting has no query: read in Setup by the developer, as the tech lead named, 2026-12-11 |
| API version                            | 68.0 (`sourceApiVersion`)                                                                                                                                        | 68.0                                                                                                                                                                                                                  | 2026-12-11: `sf org display`                                                                                                                                               |

### Test personas

Created for WC-2 as `[AUTH]` steps authorised by QA (WC-2 `test.md` section 6), and kept for later stories. Synthetic users with `@example.com` addresses. **At most three can be active at a time:** the org has four Salesforce licences and the administrator uses one.

| Persona                                | Profile                     | Role           | Access                 | Time zone, locale   | Active | Checked                                                                                                                                                                                                  |
| -------------------------------------- | --------------------------- | -------------- | ---------------------- | ------------------- | ------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Agent ("WC2 Test Agent")               | Minimum Access - Salesforce | Service Agent  | `Claims_Agent_Group`   | Asia/Kolkata, en_IN | No     | 2026-12-12, `/sdd-project`: `User` and `PermissionSetAssignment` queries                                                                                                                                 |
| Other agent ("WC2 Test Other Agent")   | Minimum Access - Salesforce | Service Agent  | `Claims_Agent_Group`   | Asia/Kolkata, en_IN | No     | 2026-12-12, as above                                                                                                                                                                                     |
| Manager ("WC2 Test Manager")           | Minimum Access - Salesforce | Claims Manager | `Claims_Manager_Group` | Asia/Kolkata, en_IN | No     | 2026-12-12, `/sdd-project`: `User` and `PermissionSetAssignment` queries. `Claims_Manager_Group` in place of `Claims_Base`, `[AUTH]` step for WC-3 plan step 10, authorised by the tech lead, 2026-12-12 |
| Service head ("WC3 Test Service Head") | Minimum Access - Salesforce | Service Head   | `Claims_Base`          | Asia/Kolkata, en_IN | No     | 2026-12-12, `/sdd-project`: created inactive, `[AUTH]` step for WC-3 plan step 10, authorised by the tech lead, 2026-12-12; checked by `User` and `PermissionSetAssignment` queries                      |
| Reader                                 | Not created                 | None           | `Claims_Base`          |                     |        |                                                                                                                                                                                                          |

Turning a persona on or off is the story's own `[AUTH]` step, in its plan, with clean-up. Creating the service head or reader, or changing a persona's profile, role or base access, is an `[AUTH]` step for `/sdd-project WC`; with three personas already, a new one means another stays inactive.

## Metadata conventions

- `objects/` starts with two standard objects retrieved from the org, Account and Asset. Never deploy either as a whole; for a new field on Asset, deploy the field file, not the object.
- Base permission set: `Claims_Base`. Every new field is added to it in the same change.

## Documents

| Document         | Where                                                                                              |
| ---------------- | -------------------------------------------------------------------------------------------------- |
| Requirements     | `projects/WC/requirements.md`                                                                      |
| Design           | `projects/WC/design.md`                                                                            |
| Stories          | `projects/WC/stories.md`                                                                           |
| Story folders    | `projects/WC/<KEY>-<name>/`, each with `spec.md`, `plan.md`, `build.md`, `test.md` and `report.md` |
| Decision records | `projects/WC/decisions/`                                                                           |

## Extra standards

None. The repo-wide constitution and standards apply.

## Notes

Documents written before this workflow:

- The requirements list stories rather than features (section 10). They are kept as they are.
- WC-1's spec is not business-only: it names components, metadata and API names. It is kept as it is.
- WC-1 has no `build.md` or `test.md`. Its `report.md` holds its build and test records, with QA's sign-off line, because it was written before build and test had documents of their own. It is kept as it is.

### Template map

Where WC keeps what each template asks for, for the differences that could not be fixed without changing approved content, renumbering, or a business decision. Skills read WC's documents through this map. "Not recorded" means the content does not exist yet. Sections added on 2026-12-10 as "None: written before this template" are listed where their number differs from the template's.

**project.md** (`templates/sdd-project.md`)

| Template                                      | Where WC keeps it                                                            |
| --------------------------------------------- | ---------------------------------------------------------------------------- |
| Project: Purpose                              | Not recorded here. The purpose is in `requirements.md` section 1.            |
| Development org: Alias, type, source tracking | One bullet each in prose, not as labelled lines                              |
| Order of sections                             | Metadata conventions comes before Documents                                  |
| Metadata conventions: shared test helper      | Not recorded here. `TestDataFactory`, in `design.md` 4.5 and WC-1's plan 4.1 |
| Metadata conventions: naming convention       | Not recorded                                                                 |
| Teams and areas                               | Not applicable: one team (`design.md` OQ-26)                                 |

**project.local.md** (`templates/sdd-project.local.md`): matches its template. Not changed.

**requirements.md** (`templates/sdd-requirements.md`)

| Template                        | Where WC keeps it                                                                                                                                        |
| ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Approval line                   | Not recorded: Status is Approved, with no role or date                                                                                                   |
| 3. People: How many             | Not recorded                                                                                                                                             |
| 4. Glossary                     | Section 4. It also names Salesforce objects (Account, Asset), which the template keeps out                                                               |
| 6. Features                     | Not recorded: section 10 lists stories instead (section 11 says so)                                                                                      |
| 7. Business rules               | Section 6. Rules are named, not numbered R1 to Rn. No "Applies to" column: every rule applies to all. "Admin can change" is one sentence under the table |
| 8. Reporting                    | Section 7                                                                                                                                                |
| 9. Other systems                | Section 8, Supplier integration                                                                                                                          |
| 10. Data to bring in            | Not applicable: section 9 puts migrating old data out of scope                                                                                           |
| 11. Non-functional needs        | Section 12, none recorded. Business hours and time zone are in section 6; supplier keys in section 8                                                     |
| 12. Constraints and assumptions | Section 13, none recorded                                                                                                                                |
| 13. Out of scope                | Section 9                                                                                                                                                |
| 14. Feature areas and owners    | Not applicable: one team                                                                                                                                 |
| 15. Questions and decisions     | Section 14. The answered questions are in `design.md` section 11                                                                                         |
| (none)                          | Section 10, Delivery: the stories and their business outcomes. The template puts this in the story list                                                  |

**design.md** (`templates/sdd-design.md`)

| Template                                | Where WC keeps it                                                            |
| --------------------------------------- | ---------------------------------------------------------------------------- |
| Approval line                           | Not recorded: Status is Approved, with no role or date (added on 2026-12-06) |
| 2. Data model                           | Section 2, Objects and fields. Record types per object: not recorded         |
| 4.2 Record states                       | 4.2, Claim status moves                                                      |
| 4.4 Apex                                | 4.5                                                                          |
| 4.5 Asynchronous and scheduled work     | Queueable jobs in 4.5 and 6.3 to 6.5; the scheduled Flow in 4.3              |
| 4.6 Approvals and notifications         | Approval processes in 4.4; the late-claim notification in 4.3                |
| 5.1 Users and licences                  | 5.7, none recorded                                                           |
| 5.2 Sharing                             | 5.1 Sharing defaults, 5.2 Role hierarchy and 5.3 Sharing rules               |
| 5.3 Permission sets                     | 5.4                                                                          |
| 5.4 Work that runs in system context    | 5.5                                                                          |
| 5.5 Sensitive data                      | 5.6, Data                                                                    |
| 6. Integrations                         | Section 6, Supplier integration                                              |
| 7. User interface; 7.1 LWC              | Section 7, Screens. 7.1 not applicable: no custom components (section 1)     |
| 9. Configuration                        | Section 9, Settings an admin can change                                      |
| 10. Data loads and migration            | Not applicable: synthetic data only (5.6)                                    |
| 11. Volumes and limits                  | Section 14, none recorded. Callout limits are in 6.5                         |
| 12. Languages and locales               | Not applicable: one language, one currency and one time zone (section 12)    |
| 13, 14. Environments; shared components | Not applicable: optional, large projects only                                |
| 15. Org facts to verify                 | Section 12                                                                   |
| 16. Constitution check                  | Section 13                                                                   |
| 17. Questions and decisions             | Section 11. Review decisions of 2026-12-06 are also listed at the top        |
| (none)                                  | Section 10: moved to `stories.md`                                            |

**stories.md** (`templates/sdd-stories.md`)

| Template column or section | Where WC keeps it                                                   |
| -------------------------- | ------------------------------------------------------------------- |
| Key                        | Column "Story". WC-3b is a key with a letter                        |
| Kind                       | No column: every story is a feature story                           |
| Business outcome           | `requirements.md` section 10                                        |
| Features                   | Not recorded: the requirements have no features                     |
| Delivers (design refs)     | Column "Builds", which names components rather than design sections |
| 5. Waves and teams         | Not applicable: optional, large projects only                       |

**decisions/0001** (`templates/sdd-decision.md`): not changed, because a superseded record keeps its original text.

| Template                | Where WC keeps it                                                |
| ----------------------- | ---------------------------------------------------------------- |
| Scope, written by       | "Story: WC-1"; which document it was written for is not recorded |
| Options considered      | The last paragraph of Context                                    |
| Unverified points       | The table in Decision                                            |
| Approval                | Approved by the project owner, not the tech lead                 |
| Questions and decisions | Not recorded                                                     |
| (none)                  | A History bullet in the header                                   |

**WC-1's spec, plan and report**: not changed. They predate the templates.

| Template                                    | Where WC-1 keeps it                                                                                                                                          |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| spec: approval line                         | Not recorded                                                                                                                                                 |
| spec 1. The story                           | 1, What the story delivers. No "As a … I want … so that" sentence. 1.1 and 1.2 list components and fields, which the template puts in the plan               |
| spec 2. Business rules                      | Not a section: the rules are in the criteria                                                                                                                 |
| spec 3. Acceptance criteria                 | 2. Areas 2.1 and 2.2; access 2.3; screens 2.4; messages within the criteria. 2.5, Quality and delivery, holds technical checks the template puts in the plan |
| spec 4. Out of scope                        | 3                                                                                                                                                            |
| spec 6. Questions and decisions             | 4, Points for review                                                                                                                                         |
| plan: approval line                         | Not recorded as a line; the History line says approved on 2026-12-08                                                                                         |
| plan 2. What is built                       | 3, Metadata to create, in order, and 3.1 The Flow                                                                                                            |
| plan 3. Org facts to check first            | 2                                                                                                                                                            |
| plan 4. Tests and checks                    | 4. The criteria map is within 4.1 to 4.5; manual checks are 5.1 to 5.3                                                                                       |
| plan 5 to 7                                 | 5 to 7                                                                                                                                                       |
| plan 8. Questions and decisions             | 8, 9 and 10                                                                                                                                                  |
| (none)                                      | plan 11: results, moved to `report.md`                                                                                                                       |
| build.md 1. Org checks                      | Not recorded as results                                                                                                                                      |
| build.md 4 to 6                             | report 1 to 3                                                                                                                                                |
| build.md 7. Org changes                     | report 5                                                                                                                                                     |
| test.md 2. Org test runs                    | report 4                                                                                                                                                     |
| test.md 3. Acceptance criteria              | Not a table: criteria results are within report 3 to 6                                                                                                       |
| test.md 4 and 6. Manual checks, org changes | report 6                                                                                                                                                     |
| test.md approval                            | The line "Test part (sections 4 and 6) signed off: QA, 2026-12-10" in the report                                                                             |
| report 1 to 3. Delivered, open, rollback    | report 6, and plan 6                                                                                                                                         |
| report 4. PR description                    | Not recorded: PR #2 on GitHub                                                                                                                                |
| report 5. What the templates missed         | Not recorded                                                                                                                                                 |
