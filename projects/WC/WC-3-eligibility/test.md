Status: Approved

Approved: QA, 2026-12-12

# WC-3 test: Ineligible claims rejected automatically with a reason

Tests `projects/WC/WC-3-eligibility/spec.md` (Approved) against `projects/WC/WC-3-eligibility/build.md` (Approved), using the checks in `projects/WC/WC-3-eligibility/plan.md` (Approved). Development org `asoc`. Round 2: the same deployed version as round 1, to run the manual checks round 1 deferred (QA, 2026-12-12). No build round since round 1.

Earlier rounds:

- Round 1, 2026-12-12, recorded in commit dfc05b4, tested f356d9c, run `707g8000014EnsT` (124 of 124 passed). Criterion 43 failed (F1); 15 passed; 31 not checked, because QA deferred M1 in part and M2 to M8.

## 1. What was tested

- Version: commit f356d9c (`force-app` as committed in 002a245), deployed by `0Afg800000PnSmLCAV`; `Claim_BeforeSave_AutoReject` version 1 and `Warranty_AfterSave_Validate` version 2 activated in plan step 8 (`build.md` sections 6 and 9).
- Checked in the org, read-only, `sf` CLI, 2026-12-12 08:15 to 08:20 India time, after the identity check passed (Developer Edition, not a sandbox, Id as `project.local.md`):
  - Tooling `FlowDefinition`: `Claim_BeforeSave_AutoReject` version 1, `Warranty_AfterSave_Validate` version 2 and `Claim_BeforeSave_SetWarranty` version 1 Active, each the latest version.
  - Fields `Asset.Warranty_Excluded__c`, `Claim__c.Rejection_Reason__c` and `Claim__c.Auto_Rejected__c`; custom permission `Correct_Warranty_Details`; permission sets `Claims_Base` and `Claims_Manager`; `Claims_Manager_Group` and `Claims_Agent_Group` status Updated: all present.
  - Validation rules: the nine on Claim and Warranty, all active, as round 1.
  - Personas: all four inactive, Minimum Access - Salesforce, roles as `project.md`, Asia/Kolkata, en_IN; Agent and Other agent `Claims_Agent_Group`, Manager `Claims_Manager_Group` (plan step 10), Service head `Claims_Base`. Salesforce licences 4 total, 1 used.
  - Asset field access: no `FieldPermissions` row on `Asset.Status`, `SerialNumber`, `InstallDate` or `AccountId` in `Claims_Base`, `Claims_Agent` or `Claims_Manager`: F1 still stands.
  - Data: no claims or warranties; one asset and six accounts from before this story. The six debug records `build.md` section 9 lists were deleted in round 1's step 15.

- Checked again when round 2 resumed, 2026-12-12, after the identity check passed: the `sdd-agent-org-checker` agent on `build.md` section 9. The Flow versions passed. There were two conflicts, both with section 9 as written before plan step 10 and round 1: `Claims_Manager_Group` is assigned to the Manager persona (plan step 10), and the six debug records are gone (round 1's step 15), with this round's step 12 and M3 to M4 records in their place (section 6). The checker could not read the deployment. Read by Claude: `sf project deploy report` on `0Afg800000PnSmLCAV`, Succeeded, not check-only, 72 of 72, no errors. QA proposed a change to section 9, which the developer approved, 2026-12-12.

The org holds what `build.md` section 9 says.

## 2. Org test runs

| Run               | Scope                                                                                                                                                                                                                                                                     | Version exercised                                    | Result                                                                                                                                                                        | Story coverage                                                                                                                                                                                                                                    |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `707g8000014JxoL` | Plan step 14: the ten classes, `ClaimAutoRejectTest`, `PumpExclusionTest`, `WarrantyCorrectionTest`, `WarrantyTest`, `WarrantyOverlapTest`, `WarrantyAccessTest`, `ClaimTest`, `ClaimAccessTest`, `ClaimFileRulesTest`, `ClaimWarrantyTest`. 2026-12-12, 08:16 India time | Deployed f356d9c, with both new Flow versions Active | **Passed**: 124 of 124 test methods (the CLI reports 127 with the three `@TestSetup` methods), 0 failed, 0 skipped. Every test the plan 4.1 criteria map names ran and passed | Not applicable as a percentage: WC-3 adds no Apex class or trigger. Its Flows and validation rules are exercised by the Apex DML tests (plan 4.6). The run covered `ClaimFileRules` and `ContentDocumentLinkTrigger` (WC-2) at 100%; org-wide 64% |

## 3. Acceptance criteria

Run `707g8000014JxoL` is the Apex evidence for every row that names a test. QA decided in round 1, 2026-12-12, that a criterion whose plan check includes a manual check that was not run is "Not checked (manual check not run)", with its Apex result shown, and is not counted as passed. Round 2: 29 passed, 1 failed (43), 17 not checked.

| Criterion | Checked by                                                                                                        | Result                             | Evidence                                                                                                                                                                                                                                                                       |
| --------- | ----------------------------------------------------------------------------------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 1         | `PumpExclusionTest.managerMarksAndClearsExclusion`; M1                                                            | Passed                             | Apex passed, `707g8000014JxoL`. M1: QA as Manager ticked pump A's mark; screenshot read by Claude and query: true, last modified by WC2 Test Manager                                                                                                                           |
| 2         | `PumpExclusionTest.managerMarksAndClearsExclusion`; M1                                                            | Passed                             | Apex passed, `707g8000014JxoL`. M1: QA as Manager cleared it; screenshot read by Claude and query: false, last modified by WC2 Test Manager                                                                                                                                    |
| 3         | `PumpExclusionTest.newPumpIsNotExcluded`                                                                          | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 4         | Local check (`build.md` section 4); M1                                                                            | Passed                             | `build.md` section 4 local check; M1: no reason asked, QA's report and screenshot                                                                                                                                                                                              |
| 5         | `PumpExclusionTest.agentAndServiceHeadCannotChangeExclusion`; M2                                                  | Passed                             | Apex passed, `707g8000014JxoL`. M2: Agent and Service head, no Edit and no inline edit; screenshots read by Claude; query: pump B unchanged                                                                                                                                    |
| 6         | `ClaimAutoRejectTest.eligibleClaimStaysDraft`; M3                                                                 | Passed                             | Apex passed, `707g8000014JxoL`. M3 `CLM-00007`: screenshot and query                                                                                                                                                                                                           |
| 7         | `ClaimAutoRejectTest.excludedPumpRejected`; M3                                                                    | Passed                             | Apex passed, `707g8000014JxoL`. M3 `CLM-00008`: screenshot and query                                                                                                                                                                                                           |
| 8         | `ClaimAutoRejectTest.noWarrantyRejected`; M3                                                                      | Passed                             | Apex passed, `707g8000014JxoL`. M3 `CLM-00009`: screenshot and query                                                                                                                                                                                                           |
| 9         | `ClaimAutoRejectTest.noWarrantyBeforeFirstStart`                                                                  | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 10        | `ClaimAutoRejectTest.failedAfterEndShowsWarrantyAndReason`; M3                                                    | Passed                             | Apex passed, `707g8000014JxoL`. M3 `CLM-00010`: screenshot and query                                                                                                                                                                                                           |
| 11        | `ClaimAutoRejectTest.lastDayCovered`; M3                                                                          | Passed                             | Apex passed, `707g8000014JxoL`. M3 `CLM-00011`: screenshot and query                                                                                                                                                                                                           |
| 12        | `ClaimAutoRejectTest.dayAfterEndRejected`                                                                         | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 13        | `ClaimAutoRejectTest.exclusionIsFirstReason` (pumps B and E)                                                      | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 14        | `ClaimAutoRejectTest.noWarrantyNeverGetsEndedReason`                                                              | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 15        | `ClaimAutoRejectTest.excludedPumpRejected`; M3                                                                    | Passed                             | Apex passed, `707g8000014JxoL`. M3: `CLM-00008` page, Status Rejected on the path, reason and mark shown; screenshot read by Claude                                                                                                                                            |
| 16        | `ClaimAutoRejectTest.failureDateChangeRechecks`; M4                                                               | Passed                             | Apex passed, `707g8000014JxoL`. M4 `CLM-00007`: end state by query; no screenshot, QA's report                                                                                                                                                                                 |
| 17        | `ClaimAutoRejectTest.pumpChangeRechecks`; M4                                                                      | Passed                             | Apex passed, `707g8000014JxoL`. M4 `CLM-00012`: end state by query; no screenshot, QA's report                                                                                                                                                                                 |
| 18        | `ClaimAutoRejectTest.otherChangesDoNotRecheck`; M4                                                                | Passed                             | Apex passed, `707g8000014JxoL`: the test excludes the pump first, so it shows the edits don't start the check. M4 (`CLM-00011`, query; `CLM-00012`, QA's report) stayed Draft, but on eligible claims, so it can't tell a re-check from none                                   |
| 19        | `ClaimAutoRejectTest.exclusionAfterFilingWaitsForChange`; M5                                                      | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M5 not run                                                                                                                                                                                                                                     |
| 20        | `ClaimAutoRejectTest.clearingExclusionKeepsRejectedClaims`; M5                                                    | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M5 not run                                                                                                                                                                                                                                     |
| 21        | `ClaimAutoRejectTest.noOneChangesReasonMarkOrStatus`; M8                                                          | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M8 not run                                                                                                                                                                                                                                     |
| 22        | `ClaimAutoRejectTest.noOneChangesReasonMarkOrStatus`; `ClaimAccessTest.basePermissionsOnClaim`; M8                | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M8 not run. Seen in M3: no inline edit on the reason and mark for Agent (`CLM-00008`) or Service head (`CLM-00007`), screenshots                                                                                                               |
| 23        | `ClaimAutoRejectTest.bulkOf200AcrossPumps`                                                                        | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 24        | `ClaimAutoRejectTest.agentCannotSetStatusOnCreate`; M3                                                            | Passed                             | Apex passed, `707g8000014JxoL`. M3: File Claim form has no Status field; every M3 claim Draft or Rejected; screenshots and query                                                                                                                                               |
| 25        | `ClaimAutoRejectTest.newClaimInOtherStatusRefused`                                                                | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 26        | `ClaimAutoRejectTest.newClaimAsRejectedRefused` (eligible and ineligible pump)                                    | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 27        | `WarrantyCorrectionTest.agentCreatesWarranty`; `WarrantyAccessTest.agentCreatesWarranty`; M6                      | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M6 not run                                                                                                                                                                                                                                     |
| 28        | `WarrantyCorrectionTest.agentRefusedPumpChange`; M6                                                               | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M6 not run                                                                                                                                                                                                                                     |
| 29        | `WarrantyCorrectionTest.agentRefusedStartDateChange`; M6                                                          | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M6 not run                                                                                                                                                                                                                                     |
| 30        | `WarrantyCorrectionTest.agentRefusedEndDateChange`; `WarrantyAccessTest.agentEditsWarrantyOwnedByAnotherUser`; M6 | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M6 not run                                                                                                                                                                                                                                     |
| 31        | `WarrantyCorrectionTest.managerChangesDates`; `managerCorrectsWarrantyOwnedOutsideTeam`; M7                       | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M7 not run                                                                                                                                                                                                                                     |
| 32        | `WarrantyCorrectionTest.managerEndBeforeStartRefused`; `WarrantyTest.refusesEndBeforeStartOnUpdate`; M7           | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M7 not run                                                                                                                                                                                                                                     |
| 33        | `WarrantyCorrectionTest.managerOverlapRefused`; `WarrantyOverlapTest` update tests; M7                            | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M7 not run                                                                                                                                                                                                                                     |
| 34        | `WarrantyCorrectionTest.managerMovesWarrantyWithoutClaims`; M7                                                    | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M7 not run                                                                                                                                                                                                                                     |
| 35        | `WarrantyCorrectionTest.pumpChangeRefusedWhenWarrantyHasClaims`; M7                                               | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M7 not run                                                                                                                                                                                                                                     |
| 36        | `WarrantyCorrectionTest.datesChangeKeepsClaims`; M7                                                               | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M7 not run                                                                                                                                                                                                                                     |
| 37        | `WarrantyCorrectionTest.serviceHeadCannotChangeWarranty`; M8                                                      | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M8 not run. Seen in the persona check: Service head has no Edit and no inline edit on `WTY-00016`, screenshot                                                                                                                                  |
| 38        | `WarrantyCorrectionTest.bulkPumpChangeOf200WithClaimsRefused`                                                     | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 39        | `PumpExclusionTest.managerChangesOnlyExclusionAndName`; `managerCannotFileOrChangeClaims`; plan check 3.7         | Passed                             | `707g8000014JxoL`; plan check 7 in `build.md` section 1, read-only. Persona check: Manager has inline edit on Asset Name and the mark only, and no File Claim, screenshot                                                                                                      |
| 40        | `WarrantyCorrectionTest.agentRefused*` (three); `ClaimAccessTest` agent tests                                     | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 41        | `PumpExclusionTest.readersReadButCannotChange`; M2, M8                                                            | Not checked (manual check not run) | Apex passed, `707g8000014JxoL`; M2 run (Service head reads pump B's mark, can't change it), M8 not run                                                                                                                                                                         |
| 42        | `ClaimAccessTest` sharing tests, unchanged; `PumpExclusionTest.managerCannotFileOrChangeClaims`                   | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |
| 43        | Local check (`build.md` section 4); M1; persona check (step 11)                                                   | **Failed**                         | F1 (section 7): the mark is at the top of the pump page, but Status is not shown, because app users have no Read on it. Seen on pump A, which has Status Installed, in the persona check and in M1; screenshots read by Claude, observed by QA; `FieldPermissions` query       |
| 44        | Local check (`build.md` section 4); M3                                                                            | Passed                             | `build.md` section 4 local check. M3: on `CLM-00008` the reason and mark show in the details with their help text, word for word as spec 3.7; on `CLM-00007` (eligible, Draft, opened as Service head) the reason is empty and the mark not ticked; screenshots read by Claude |
| 45        | M1, M6                                                                                                            | Not checked (manual check not run) | Keyboard: ticking and clearing the mark, QA's report (M1). Correcting a warranty by keyboard: M6 not run. Screen reader: declined by QA                                                                                                                                        |
| 46        | Local check (`build.md` section 4); manual checks on desktop only                                                 | Passed                             | `build.md` section 4: nothing for the Small form factor. Every manual check run was in a desktop browser (Chrome, Firefox, Safari), QA's report and screenshots; no mobile check                                                                                               |
| 47        | `ClaimAutoRejectTest.firstDayOfSecondWarrantyCovered`                                                             | Passed                             | `707g8000014JxoL`                                                                                                                                                                                                                                                              |

## 4. Manual checks

QA's choice: some (M1 to M4), 2026-12-12. Round 2 started to run all eight (plan step 13); QA ran M1 to M4, then decided on 2026-12-12 to skip M5 to M8, before build round 4. Screen reader (criterion 45, M1 and M6): declined by QA.

### Persona check (plan step 11)

Read-only part, 2026-12-12: each persona's assignments and group status as section 1; three Salesforce licences free before activation.

Logins, 2026-12-12 08:32 India time: QA logged in as each persona and opened "WC3 Test Pump A" (step 12: Status Installed, serial number, account and install date set). Agent in desktop Chrome, Manager in desktop Firefox, Service head in desktop Safari (the plan names Chrome). Observed by QA; screenshots read by Claude. Then each opened pump A's warranty `WTY-00016`, 08:33 to 08:35 India time, same browsers, observed by QA, screenshot read by Claude. Both pages opened for every persona, with no error.

| Persona      | Pump page                                                                                                                                                                                      |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Agent        | Actions File Claim, Submit for Approval, View Asset Hierarchy; no Edit. Header: Excluded from Warranty, not ticked. Details: Asset Name; Excluded from Warranty with help icon; no inline edit |
| Manager      | Edit, Submit for Approval, View Asset Hierarchy; no File Claim. Header as Agent. Details: inline edit on Asset Name and Excluded from Warranty only                                            |
| Service head | Submit for Approval, View Asset Hierarchy; no Edit, no File Claim, no inline edit. Header as Agent                                                                                             |

| Persona      | Warranty page                                                                                                                                                                |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Agent        | Edit, Clone, Printable View; inline edit on End Date, Pump and Start Date, each with help icon (agents keep Edit; the rules refuse the save, M6); change-owner icon on Owner |
| Manager      | Edit, Printable View; no Clone; inline edit on End Date, Pump and Start Date, each with help icon; change-owner icon on Owner                                                |
| Service head | Printable View only; no Edit, no inline edit, no change-owner icon. Help icons shown                                                                                         |

On every pump page the header shows only Excluded from Warranty, and Details only Asset Name, Excluded from Warranty, Created By and Last Modified By: no Status, Serial Number, Account or Install Date, although pump A has all four. This confirms F1 on a pump with a Status (section 7).

### M1: Mark and clear a pump's exclusion

- **Criterion:** 1, 2, 4, 43, 45 (45 manual only)
- **Setup:** Pump A, not excluded (step 12)
- **Persona:** Manager (`Claims_Manager_Group`, Claims Manager role); run by QA
- **Action:** Pump A's page: Excluded from Warranty next to Status at the top, not ticked, with its help text. Using the keyboard only: Edit, tick, Save; then clear and save. With VoiceOver on, the field's label is announced
- **Expected result:** Ticked after the first save, not ticked after the second; no reason asked; the mark next to Status at the top; VoiceOver announces the label
- **Clean-up:** Leave pump A not excluded; records deleted in step 15
- **Outcome:** Run, except the screen-reader part, which QA declined. Mark ticked and cleared; criterion 43 failed (F1).

Run by QA as Manager (`Claims_Manager_Group`), desktop Firefox, 2026-12-12, on "WC3 Test Pump A" (step 12). Observed by QA; screenshots read by Claude; org read back by query after each save.

- Help text on Excluded from Warranty, seen in the screenshot, word for word: "Tick if this pump is excluded from warranty cover, for example because it was installed without approval. Claims for it are rejected automatically." Matches spec 3.7.
- Before: the mark not ticked, in the header and in Details.
- Tick, first attempt (08:37): QA reported "ticked and saved", but the screenshot showed the mark not ticked and Last Modified By the administrator at 08:23, and the query found `Warranty_Excluded__c` false, last modified by the administrator at 08:23. The save had not reached the org. No error was reported. Not counted.
- Tick, second attempt (08:38): with the keyboard alone (QA's report). Screenshot: ticked in the header and in Details, Last Modified By WC2 Test Manager at 08:38. Query: `Warranty_Excluded__c` true, last modified by WC2 Test Manager at 08:38:20.
- No reason was asked for (QA's report; the screenshot shows no other field).
- Header: Excluded from Warranty only, no Status, although pump A has Status Installed. Criterion 43 fails (F1, section 7).
- Clear (08:39): with the keyboard alone (QA's report). Screenshot: not ticked in the header and in Details, Last Modified By WC2 Test Manager at 08:39; no message. Query: `Warranty_Excluded__c` false, last modified by WC2 Test Manager at 08:39:41. Pump A left not excluded, as M1 requires.
- Screen reader: declined by QA (above).

### M2: Agent and service head can't change the mark

- **Criterion:** 5, 41
- **Setup:** Pump B, excluded (step 12)
- **Persona:** Agent (`Claims_Agent_Group`), then Service head (`Claims_Base`); run by QA
- **Action:** Open pump B's page as each
- **Expected result:** The mark shows ticked; neither can tick or clear it: no Edit on the pump, no inline edit
- **Clean-up:** None: nothing is saved
- **Outcome:** Run.

Run by QA, 2026-12-12, on "WC3 Test Pump B" (step 12, excluded). Observed by QA; screenshots read by Claude. Read only: nothing was saved.

- Agent, desktop Chrome, 08:42: the mark ticked in the header and in Details. Actions File Claim, Submit for Approval, View Asset Hierarchy; no Edit, no inline edit on any field.
- Service head, desktop Safari, 08:43: the mark ticked in the header and in Details. Actions Submit for Approval, View Asset Hierarchy; no Edit, no inline edit on any field.
- Query afterwards: pump B `Warranty_Excluded__c` true, last modified by the administrator at 08:23 (step 12), so unchanged.

### M3: Claims filed with File Claim

- **Criterion:** 6–8, 10, 11, 15, 24, 44
- **Setup:** Pumps A to D (step 12)
- **Persona:** Agent (`Claims_Agent_Group`); run by QA
- **Action:** With File Claim: A 02/12/2026; B 02/12/2026; D; C 01/06/2024; C 31/03/2024. Open each claim's page
- **Expected result:** A → Draft, 2024 warranty, reason empty, mark not ticked; B → Rejected, "The pump is excluded from warranty.", mark ticked; D → Rejected, "The claim has no warranty."; C 01/06/2024 → Rejected, 2021 warranty shown, "The pump failed after its warranty ended."; C 31/03/2024 → Draft. On each claim's page the reason and mark show in the details with their help text, and the status on the path
- **Clean-up:** Claims deleted in step 15
- **Outcome:** Run.

Run by QA as Agent (`Claims_Agent_Group`), desktop Chrome, 2026-12-12 08:45 to 08:51, each claim filed with File Claim on the pump's page, claim amount ₹1,000.00. Observed by QA; screenshots read by Claude; org read back by query.

| Claim       | Pump, failure date | Seen on screen                                                                                                                          | Query                                                                         |
| ----------- | ------------------ | --------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| `CLM-00007` | A, 02/12/2026      | Pump A's Claims list: Draft. Claim page: path at Draft, Warranty `WTY-00016`, Status Draft                                              | Draft; `WTY-00016`; reason empty; mark false; created by WC2 Test Agent       |
| `CLM-00008` | B, 02/12/2026      | Pump B's Claims list: Rejected. Claim page: path at Rejected, Warranty `WTY-00017`, Status Rejected                                     | Rejected; `WTY-00017`; "The pump is excluded from warranty."; mark true       |
| `CLM-00009` | D, 02/12/2026      | After saving: "Claim saved. Add photos on the claim page." Pump D's Claims list: Rejected. Claim page: path at Rejected, Warranty empty | Rejected; no warranty; "The claim has no warranty."; mark true                |
| `CLM-00010` | C, 01/06/2024      | Pump C's Claims list: Rejected. Claim page: path at Rejected, Warranty `WTY-00018`, Status Rejected                                     | Rejected; `WTY-00018`; "The pump failed after its warranty ended."; mark true |
| `CLM-00011` | C, 31/03/2024      | Pump C's Claims list: Draft                                                                                                             | Draft; `WTY-00018`; reason empty; mark false                                  |

- File Claim form, opened on pump C, 08:53: Pump (filled in, read-only), Failure Date (required), What Happened, Claim Amount; no Status field (criterion 24). Cancelled: query afterwards, still five claims, none changed after 08:51.
- `CLM-00008` details, 08:54: Rejection Reason "The pump is excluded from warranty." and Auto Rejected ticked, each with help icon and no inline edit; Status Rejected on the path.
- Rejection Reason help text, seen in the screenshot, word for word: "Why the claim was rejected. Filled in automatically for ineligible claims; the approver enters it when rejecting." Matches spec 3.7.
- Auto Rejected help text, on `CLM-00008` as Agent, 08:55, seen in the screenshot, word for word: "Ticked when the claim was rejected automatically because it wasn't eligible." Matches spec 3.7.
- `CLM-00007` details, 08:55, opened as Service head in desktop Safari (not as Agent): Rejection Reason empty, Auto Rejected not ticked, each with help icon (criterion 44, eligible Draft claim). The Service head could open a claim the Agent filed; no Edit button and no inline edit on the fields shown. Incidental to M8, which is run separately.

### M4: Re-check on pump and failure date changes

- **Criterion:** 16–18
- **Setup:** Two Draft claims for pump A, from M3 or new
- **Persona:** Agent (`Claims_Agent_Group`); run by QA
- **Action:** Change one claim's failure date to 15/03/2022. On the other, change only What Happened and Claim Amount; then change its pump to B
- **Expected result:** First → Rejected, "The claim has no warranty.". Second → still Draft after the edit; Rejected, "The pump is excluded from warranty." after the pump change
- **Clean-up:** Claims deleted in step 15
- **Outcome:** Run. No screenshots: what was seen rests on QA's report; end states read back by query.

Run by QA as Agent, desktop Chrome, 2026-12-12 08:57 to 09:01. No screenshots: what was seen rests on QA's report ("all passed"); end states read back by query. Claim has no field history, so intermediate states can't be read back.

- New claim for pump A, failure date 02/12/2026: `CLM-00012`, created by WC2 Test Agent at 08:57. Draft at creation: QA's report.
- `CLM-00007`: failure date changed to 15/03/2022 (criterion 16). Query: Rejected, no warranty, "The claim has no warranty.", mark true; last modified by WC2 Test Agent at 08:58:57.
- `CLM-00012`: only What Happened and Claim Amount changed (criterion 18). Still Draft afterwards: QA's report only. Query shows the amount saved as 2000, but the claim was changed again in the next step.
- Repeat for criterion 18, QA's suggestion accepted, 09:03: on `CLM-00011` (pump C, 31/03/2024, Draft) the Agent changed Claim Amount to 2000 and reported changing What Happened. Query: still Draft, `WTY-00018`, reason empty, mark false, amount 2000, What Happened empty (not saved), last modified by WC2 Test Agent at 09:03:18. The claim is eligible, so it would stay Draft even if the edit had started a re-check: neither this nor the plan's M4 step tells the two apart. That edits don't start the check rests on `ClaimAutoRejectTest.otherChangesDoNotRecheck` (run `707g8000014JxoL`), which excludes the pump first.
- `CLM-00012`: pump changed to B (criterion 17). Query: Rejected, warranty `WTY-00017`, "The pump is excluded from warranty.", mark true; last modified by WC2 Test Agent at 09:01:08.

### M5: Marking and clearing exclusion around existing claims

- **Criterion:** 19, 20
- **Setup:** A new Draft claim for pump A
- **Persona:** Agent and Manager; run by QA
- **Action:** Manager marks A excluded. Agent changes the claim's failure date to 01/12/2026. Manager clears A, then clears B. Agent files a new claim for B, 02/12/2026
- **Expected result:** After marking, the claim is still Draft; after the date change, Rejected, "The pump is excluded from warranty."; B's rejected claims keep their reason; the new claim for B is Draft
- **Clean-up:** Manager marks B excluded again; records deleted in step 15
- **Outcome:** Not run (optional): QA decided, 2026-12-12, to skip it in this round.

### M6: Agent creates a warranty; corrections refused

- **Criterion:** 27–30, 45 (45 manual only)
- **Setup:** Pump D, no warranty
- **Persona:** Agent (`Claims_Agent_Group`); run by QA
- **Action:** Create a warranty for pump D, 01/04/2025 to 31/03/2026. On it, change the pump, then the start date, then the end date, each alone. Using the keyboard only; with VoiceOver on
- **Expected result:** Created. Each change not saved, with its message on its field: "Only a claims manager can change the pump, to correct a mistake."; "Only a claims manager can change the start date, to correct a mistake."; "The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake." VoiceOver announces each message
- **Clean-up:** Records deleted in step 15
- **Outcome:** Not run (optional): QA decided, 2026-12-12, to skip it in this round.

### M7: Manager corrects warranties

- **Criterion:** 31–36
- **Setup:** D's warranty from M6; pump F, no warranties; C's warranty with M3's rejected claim
- **Persona:** Manager (`Claims_Manager_Group`); run by QA
- **Action:** On D's warranty: end date before start; then start and end changed; then end date into an overlap with a second D warranty the Manager creates; then pump changed to F. On C's warranty: pump changed; then dates changed
- **Expected result:** "End date must be on or after the start date."; saved; "This warranty's dates overlap another warranty for the same pump."; saved, and shows on F's page; "This warranty already has claims, so its pump can't be changed. Record a new warranty for the right pump." at the top of the page; saved, and the claim keeps its warranty and status
- **Clean-up:** Records deleted in step 15
- **Outcome:** Not run (optional): QA decided, 2026-12-12, to skip it in this round.

### M8: Rejected claim read-only; service head reads only

- **Criterion:** 21, 22, 37, 41
- **Setup:** B's rejected claim from M3; C's warranty
- **Persona:** Agent, then Service head (`Claims_Base`); run by QA
- **Action:** Agent tries to change Status, reason or mark on B's rejected claim. Service head opens the claim and C's warranty
- **Expected result:** Agent: the fields are read-only and the path doesn't move the claim. Service head reads both, with no Edit
- **Clean-up:** None: nothing is saved
- **Outcome:** Not run (optional): QA decided, 2026-12-12, to skip it in this round.

## 5. Defect retest

Not applicable: WC-3 is a feature story.

## 6. Org changes during testing

The org changes before testing are in `build.md` section 7, `project.md` (plan step 10) and round 1. No authorisation is pending. No change by hand outside a plan step was found.

| Action                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           | Org    | Authorised by | Date             | Cleaned up                           |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------ | ------------- | ---------------- | ------------------------------------ |
| Plan step 11: turned on users Agent, Manager and Service head (`IsActive` true, read back). Salesforce licences now 4 of 4 used                                                                                                                                                                                                                                                                                                                                                                  | `asoc` | QA            | 2026-12-12 08:23 | Yes: step 15                         |
| Plan step 12: created 1 Account ("WC3 Test Account"); 6 pumps, "WC3 Test Pump A" to "F", each Status Installed, serial number WC3-SN-A to F, install date 15/03/2021, B and E excluded; 5 warranties: A `WTY-00015` 01/04/2022 to 31/03/2024 and `WTY-00016` 01/04/2024 to 31/03/2027, B `WTY-00017` 01/04/2024 to 31/03/2027, C `WTY-00018` and E `WTY-00019` 01/04/2021 to 31/03/2024; D and F none. Read back by query                                                                        | `asoc` | QA            | 2026-12-12 08:23 | Yes: step 15                         |
| Plan step 13: manual checks M1 to M4 (M5 to M8 skipped). Created claims `CLM-00007` to `CLM-00012`; changed pump A's mark (ticked, then cleared) and `CLM-00007`, `CLM-00011` and `CLM-00012`. Read back by query: pump A not excluded, B and E excluded, as step 12 left them                                                                                                                                                                                                                   | `asoc` | QA            | 2026-12-12       | Yes: step 15                         |
| Plan step 15: deleted, as the administrator, claims `CLM-00007` to `CLM-00012`, warranties `WTY-00015` to `WTY-00019`, pumps "WC3 Test Pump A" to "F" and "WC3 Test Account", in that order; turned off users Agent, Manager and Service head. Read back by query: no claims or warranties, 1 asset and 6 accounts as before testing, none named WC3; all four personas inactive; Salesforce licences 1 of 4 used. Manager keeps `Claims_Manager_Group` and Service head stays, as the plan says | `asoc` | QA            | 2026-12-12       | Not applicable: this is the clean-up |

## 7. Failures

- **F1, failed (criterion 43; design 7.1).** App users can't read a pump's Status, Serial Number, Account or Install Date: no Read on `Asset.Status`, `SerialNumber`, `InstallDate` or `AccountId` in `Claims_Base`, `Claims_Agent`, `Claims_Manager` or the Minimum Access - Salesforce profile (`FieldPermissions` query). So the pump page shows Excluded from Warranty at the top, but not next to the pump's status. Seen in round 1's persona check, and in round 2 on pump A, which has Status Installed (persona check and M1). The gap predates WC-3 (WC-2 granted no Read on these fields), but criterion 43 depends on it. Goes back to `/sdd-build` for round 4: the plan now gives `Claims_Base` Read on the four fields (plan 2.6, 4.1), proposed by QA and approved by the tech lead, 2026-12-12. Its result belongs to test round 3.

## 8. Not tested

| Check       | Criteria       | Not run                                |
| ----------- | -------------- | -------------------------------------- |
| M1, in part | 45             | The screen-reader part: declined by QA |
| M5          | 19, 20         | All: skipped by QA, 2026-12-12         |
| M6          | 27–30, 45      | All: skipped by QA, 2026-12-12         |
| M7          | 31–36          | All: skipped by QA, 2026-12-12         |
| M8          | 21, 22, 37, 41 | All: skipped by QA, 2026-12-12         |

Criteria left "Not checked (manual check not run)": 19, 20, 21, 22, 27 to 37, 41 and 45. Each has a passing Apex test in run `707g8000014JxoL` except 45, which only M1 and M6 cover.

Also not tested:

- **Screen reader (criterion 45).** No screen reader was used.
- **Mobile.** Out of scope (spec section 4, criterion 46).
- **Date-relative tests.** `build.md` section 2 notes that `ClaimTest.insertDefaultsAndOwner` will fail from 01/04/2027, when its claim falls after the test warranty. For the tech lead.
- **Build round 4.** Not deployed yet. What it changes (`Claims_Base`) is for test round 3.

## 9. Questions and decisions

None.

## 10. Unapproved changes

None.
