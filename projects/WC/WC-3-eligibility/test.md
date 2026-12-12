Status: Approved

Approved: QA, 2026-12-12

# WC-3 test: Ineligible claims rejected automatically with a reason

Tests `projects/WC/WC-3-eligibility/spec.md` (Approved) against `projects/WC/WC-3-eligibility/build.md` (Approved), using the checks in `projects/WC/WC-3-eligibility/plan.md` (Approved). Development org `asoc`. Round 3: build round 4, which fixed F1 (criterion 43).

Earlier rounds:

- Round 1, 2026-12-12, recorded in commit dfc05b4, tested f356d9c, run `707g8000014EnsT` (124 of 124 passed). Criterion 43 failed (F1); 15 passed; 31 not checked, because QA deferred M1 in part and M2 to M8.
- Round 2, 2026-12-12, recorded in commit 4cf4892, tested f356d9c, run `707g8000014JxoL` (124 of 124 passed); M1 to M4 run, M5 to M8 skipped. Criterion 43 failed (F1); 29 passed; 17 not checked.

## 1. What was tested

- Version: f356d9c (`force-app` as 002a245), deployed by `0Afg800000PnSmLCAV` (build round 3), with build round 4's `Claims_Base` deployed by `0Afg800000PouDVCAZ`. `build.md` section 9 calls round 4 "working tree on 4cf4892, to be committed"; it is committed as afb205b, which changes only `Claims_Base` under `force-app`. `Claim_BeforeSave_AutoReject` version 1 and `Warranty_AfterSave_Validate` version 2 active (`build.md` sections 6 and 9).
- Checked in the org, read-only, 2026-12-12, after the identity check passed (Developer Edition, not a sandbox, Id as `project.local.md`):
  - The `sdd-agent-org-checker` agent on `build.md` section 9: `Claim_BeforeSave_AutoReject` active at version 1 and `Warranty_AfterSave_Validate` at version 2, each the latest; `Claims_Manager_Group` assigned to the Manager persona only; Agent and Other agent `Claims_Agent_Group`, Service head `Claims_Base`; all four personas inactive; `Claims_Base` grants Read, not Edit, on `Asset.AccountId`, `InstallDate`, `SerialNumber`, `Status` and `Warranty_Excluded__c` (`FieldPermissions`). No conflicts. It could not read which deployment the org holds.
  - Read by Claude: `sf project deploy report` on `0Afg800000PnSmLCAV`, Succeeded, not check-only, 72 of 72, no errors; and on `0Afg800000PouDVCAZ`, Succeeded, not check-only, 1 of 1, no errors.

The org holds what `build.md` section 9 says.

## 2. Org test runs

| Run               | Scope                                                                                                                                                                                                                                                               | Version exercised                                                                      | Result                                                                                                                                                                        | Story coverage                                                                                                                                                                                                                                    |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `707g8000014MGRl` | Plan step 14: the ten classes, `ClaimAutoRejectTest`, `PumpExclusionTest`, `WarrantyCorrectionTest`, `WarrantyTest`, `WarrantyOverlapTest`, `WarrantyAccessTest`, `ClaimTest`, `ClaimAccessTest`, `ClaimFileRulesTest`, `ClaimWarrantyTest`. 2026-12-12, India time | Deployed f356d9c with round 4's `Claims_Base` (afb205b), both new Flow versions Active | **Passed**: 124 of 124 test methods (the CLI reports 127 with the three `@TestSetup` methods), 0 failed, 0 skipped. Every test the plan 4.1 criteria map names ran and passed | Not applicable as a percentage: WC-3 adds no Apex class or trigger. Its Flows and validation rules are exercised by the Apex DML tests (plan 4.6). The run covered `ClaimFileRules` and `ContentDocumentLinkTrigger` (WC-2) at 100%; org-wide 64% |

## 3. Acceptance criteria

Run `707g8000014MGRl` is the Apex evidence for every row that names a test. As QA decided in round 1, 2026-12-12, a criterion whose plan check includes a manual check that was not run is "Not checked (manual check not run)", with its Apex result shown, and is not counted as passed. No manual check was run in this round (section 4). Round 3: 14 passed, 0 failed, 33 not checked.

| Criterion | Checked by                                                                                                        | Result                             | Evidence                                                                                                                                                                                                                                                                   |
| --------- | ----------------------------------------------------------------------------------------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1         | `PumpExclusionTest.managerMarksAndClearsExclusion`; M1                                                            | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M1 not run                                                                                                                                                                                                                                 |
| 2         | `PumpExclusionTest.managerMarksAndClearsExclusion`; M1                                                            | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M1 not run                                                                                                                                                                                                                                 |
| 3         | `PumpExclusionTest.newPumpIsNotExcluded`                                                                          | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 4         | Local check (`build.md` section 4); M1                                                                            | Not checked (manual check not run) | Local check as recorded by `/sdd-build`; M1 not run                                                                                                                                                                                                                        |
| 5         | `PumpExclusionTest.agentAndServiceHeadCannotChangeExclusion`; M2                                                  | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M2 not run                                                                                                                                                                                                                                 |
| 6         | `ClaimAutoRejectTest.eligibleClaimStaysDraft`; M3                                                                 | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M3 not run                                                                                                                                                                                                                                 |
| 7         | `ClaimAutoRejectTest.excludedPumpRejected`; M3                                                                    | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M3 not run                                                                                                                                                                                                                                 |
| 8         | `ClaimAutoRejectTest.noWarrantyRejected`; M3                                                                      | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M3 not run                                                                                                                                                                                                                                 |
| 9         | `ClaimAutoRejectTest.noWarrantyBeforeFirstStart`                                                                  | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 10        | `ClaimAutoRejectTest.failedAfterEndShowsWarrantyAndReason`; M3                                                    | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M3 not run                                                                                                                                                                                                                                 |
| 11        | `ClaimAutoRejectTest.lastDayCovered`; M3                                                                          | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M3 not run                                                                                                                                                                                                                                 |
| 12        | `ClaimAutoRejectTest.dayAfterEndRejected`                                                                         | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 13        | `ClaimAutoRejectTest.exclusionIsFirstReason` (pumps B and E)                                                      | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 14        | `ClaimAutoRejectTest.noWarrantyNeverGetsEndedReason`                                                              | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 15        | `ClaimAutoRejectTest.excludedPumpRejected`; M3                                                                    | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M3 not run                                                                                                                                                                                                                                 |
| 16        | `ClaimAutoRejectTest.failureDateChangeRechecks`; M4                                                               | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M4 not run                                                                                                                                                                                                                                 |
| 17        | `ClaimAutoRejectTest.pumpChangeRechecks`; M4                                                                      | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M4 not run                                                                                                                                                                                                                                 |
| 18        | `ClaimAutoRejectTest.otherChangesDoNotRecheck`; M4                                                                | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M4 not run                                                                                                                                                                                                                                 |
| 19        | `ClaimAutoRejectTest.exclusionAfterFilingWaitsForChange`; M5                                                      | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M5 not run                                                                                                                                                                                                                                 |
| 20        | `ClaimAutoRejectTest.clearingExclusionKeepsRejectedClaims`; M5                                                    | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M5 not run                                                                                                                                                                                                                                 |
| 21        | `ClaimAutoRejectTest.noOneChangesReasonMarkOrStatus`; M8                                                          | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M8 not run                                                                                                                                                                                                                                 |
| 22        | `ClaimAutoRejectTest.noOneChangesReasonMarkOrStatus`; `ClaimAccessTest.basePermissionsOnClaim`; M8                | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M8 not run                                                                                                                                                                                                                                 |
| 23        | `ClaimAutoRejectTest.bulkOf200AcrossPumps`                                                                        | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 24        | `ClaimAutoRejectTest.agentCannotSetStatusOnCreate`; M3                                                            | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M3 not run                                                                                                                                                                                                                                 |
| 25        | `ClaimAutoRejectTest.newClaimInOtherStatusRefused`                                                                | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 26        | `ClaimAutoRejectTest.newClaimAsRejectedRefused` (eligible and ineligible pump)                                    | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 27        | `WarrantyCorrectionTest.agentCreatesWarranty`; `WarrantyAccessTest.agentCreatesWarranty`; M6                      | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M6 not run                                                                                                                                                                                                                                 |
| 28        | `WarrantyCorrectionTest.agentRefusedPumpChange`; M6                                                               | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M6 not run                                                                                                                                                                                                                                 |
| 29        | `WarrantyCorrectionTest.agentRefusedStartDateChange`; M6                                                          | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M6 not run                                                                                                                                                                                                                                 |
| 30        | `WarrantyCorrectionTest.agentRefusedEndDateChange`; `WarrantyAccessTest.agentEditsWarrantyOwnedByAnotherUser`; M6 | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M6 not run                                                                                                                                                                                                                                 |
| 31        | `WarrantyCorrectionTest.managerChangesDates`; `managerCorrectsWarrantyOwnedOutsideTeam`; M7                       | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M7 not run                                                                                                                                                                                                                                 |
| 32        | `WarrantyCorrectionTest.managerEndBeforeStartRefused`; `WarrantyTest.refusesEndBeforeStartOnUpdate`; M7           | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M7 not run                                                                                                                                                                                                                                 |
| 33        | `WarrantyCorrectionTest.managerOverlapRefused`; `WarrantyOverlapTest` update tests; M7                            | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M7 not run                                                                                                                                                                                                                                 |
| 34        | `WarrantyCorrectionTest.managerMovesWarrantyWithoutClaims`; M7                                                    | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M7 not run                                                                                                                                                                                                                                 |
| 35        | `WarrantyCorrectionTest.pumpChangeRefusedWhenWarrantyHasClaims`; M7                                               | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M7 not run                                                                                                                                                                                                                                 |
| 36        | `WarrantyCorrectionTest.datesChangeKeepsClaims`; M7                                                               | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M7 not run                                                                                                                                                                                                                                 |
| 37        | `WarrantyCorrectionTest.serviceHeadCannotChangeWarranty`; M8                                                      | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M8 not run                                                                                                                                                                                                                                 |
| 38        | `WarrantyCorrectionTest.bulkPumpChangeOf200WithClaimsRefused`                                                     | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 39        | `PumpExclusionTest.managerChangesOnlyExclusionAndName`; `managerCannotFileOrChangeClaims`; plan check 3.7         | Passed                             | `707g8000014MGRl`; plan check 7 in `build.md` section 1 (round 4), read-only. Round 4 grants `Claims_Base` Read, not Edit, on the four Asset fields; `Claims_Manager` keeps Edit on `Warranty_Excluded__c` only (`build.md` section 6 after-checks)                        |
| 40        | `WarrantyCorrectionTest.agentRefused*` (three); `ClaimAccessTest` agent tests                                     | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 41        | `PumpExclusionTest.readersReadButCannotChange`; M2, M8                                                            | Not checked (manual check not run) | Apex passed, `707g8000014MGRl`; M2 and M8 not run                                                                                                                                                                                                                          |
| 42        | `ClaimAccessTest` sharing tests, unchanged; `PumpExclusionTest.managerCannotFileOrChangeClaims`                   | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |
| 43        | Local check (`build.md` section 4); org check after deployment; M1, on a pump with a Status                       | Not checked (manual check not run) | Org check passed: `Claims_Base` grants Read, not Edit, on `Asset.Status`, `SerialNumber`, `InstallDate` and `AccountId` (`FieldPermissions`, the org checker in section 1, and `build.md` section 6). M1 not run, so no one has seen Status beside the mark on a pump page |
| 44        | Local check (`build.md` section 4); M3                                                                            | Not checked (manual check not run) | Local check as recorded by `/sdd-build`; M3 not run                                                                                                                                                                                                                        |
| 45        | M1, M6                                                                                                            | Not checked (manual check not run) | Manual only; M1 and M6 not run                                                                                                                                                                                                                                             |
| 46        | Local check (`build.md` section 4); manual checks on desktop only                                                 | Passed                             | Local check as recorded by `/sdd-build`: nothing for the Small form factor; round 4 changes only `Claims_Base`. No manual check run in this round                                                                                                                          |
| 47        | `ClaimAutoRejectTest.firstDayOfSecondWarrantyCovered`                                                             | Passed                             | `707g8000014MGRl`                                                                                                                                                                                                                                                          |

## 4. Manual checks

QA's choice: none, 2026-12-12. No persona was turned on and no data was created.

### Persona check (plan step 11)

Read-only part: run by `/sdd-build` after `0Afg800000PouDVCAZ` (`build.md` section 6), and the persona assignments and status checked again in section 1. Logins: not done (optional); no persona was turned on.

### M1: Mark and clear a pump's exclusion

- **Criterion:** 1, 2, 4, 43, 45 (45 manual only)
- **Setup:** Pump A, not excluded, Status Installed (step 12)
- **Persona:** Manager (`Claims_Manager_Group`, Claims Manager role); run by QA
- **Action:** Pump A's page: Excluded from Warranty next to Status at the top, not ticked, with its help text. Using the keyboard only: Edit, tick, Save; then clear and save. With VoiceOver on, the field's label is announced
- **Expected result:** Ticked after the first save, not ticked after the second; no reason asked; the mark next to Status at the top; VoiceOver announces the label
- **Clean-up:** Leave pump A not excluded; records deleted in step 15
- **Outcome:** Not run (optional)

### M2: Agent and service head can't change the mark

- **Criterion:** 5, 41
- **Setup:** Pump B, excluded (step 12)
- **Persona:** Agent (`Claims_Agent_Group`), then Service head (`Claims_Base`); run by QA
- **Action:** Open pump B's page as each
- **Expected result:** The mark shows ticked; neither can tick or clear it: no Edit on the pump, no inline edit
- **Clean-up:** None: nothing is saved
- **Outcome:** Not run (optional)

### M3: Claims filed with File Claim

- **Criterion:** 6–8, 10, 11, 15, 24, 44
- **Setup:** Pumps A to D (step 12)
- **Persona:** Agent (`Claims_Agent_Group`); run by QA
- **Action:** With File Claim: A 02/12/2026; B 02/12/2026; D; C 01/06/2024; C 31/03/2024. Open each claim's page
- **Expected result:** A → Draft, 2024 warranty, reason empty, mark not ticked; B → Rejected, "The pump is excluded from warranty.", mark ticked; D → Rejected, "The claim has no warranty."; C 01/06/2024 → Rejected, 2021 warranty shown, "The pump failed after its warranty ended."; C 31/03/2024 → Draft. On each claim's page the reason and mark show in the details with their help text, and the status on the path
- **Clean-up:** Claims deleted in step 15
- **Outcome:** Not run (optional)

### M4: Re-check on pump and failure date changes

- **Criterion:** 16–18
- **Setup:** Two Draft claims for pump A, from M3 or new
- **Persona:** Agent (`Claims_Agent_Group`); run by QA
- **Action:** Change one claim's failure date to 15/03/2022. On the other, change only What Happened and Claim Amount; then change its pump to B
- **Expected result:** First → Rejected, "The claim has no warranty.". Second → still Draft after the edit; Rejected, "The pump is excluded from warranty." after the pump change
- **Clean-up:** Claims deleted in step 15
- **Outcome:** Not run (optional)

### M5: Marking and clearing exclusion around existing claims

- **Criterion:** 19, 20
- **Setup:** A new Draft claim for pump A
- **Persona:** Agent and Manager; run by QA
- **Action:** Manager marks A excluded. Agent changes the claim's failure date to 01/12/2026. Manager clears A, then clears B. Agent files a new claim for B, 02/12/2026
- **Expected result:** After marking, the claim is still Draft; after the date change, Rejected, "The pump is excluded from warranty."; B's rejected claims keep their reason; the new claim for B is Draft
- **Clean-up:** Manager marks B excluded again; records deleted in step 15
- **Outcome:** Not run (optional)

### M6: Agent creates a warranty; corrections refused

- **Criterion:** 27–30, 45 (45 manual only)
- **Setup:** Pump D, no warranty
- **Persona:** Agent (`Claims_Agent_Group`); run by QA
- **Action:** Create a warranty for pump D, 01/04/2025 to 31/03/2026. On it, change the pump, then the start date, then the end date, each alone. Using the keyboard only; with VoiceOver on
- **Expected result:** Created. Each change not saved, with its message on its field: "Only a claims manager can change the pump, to correct a mistake."; "Only a claims manager can change the start date, to correct a mistake."; "The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake." VoiceOver announces each message
- **Clean-up:** Records deleted in step 15
- **Outcome:** Not run (optional)

### M7: Manager corrects warranties

- **Criterion:** 31–36
- **Setup:** D's warranty from M6; pump F, no warranties; C's warranty with M3's rejected claim
- **Persona:** Manager (`Claims_Manager_Group`); run by QA
- **Action:** On D's warranty: end date before start; then start and end changed; then end date into an overlap with a second D warranty the Manager creates; then pump changed to F. On C's warranty: pump changed; then dates changed
- **Expected result:** "End date must be on or after the start date."; saved; "This warranty's dates overlap another warranty for the same pump."; saved, and shows on F's page; "This warranty already has claims, so its pump can't be changed. Record a new warranty for the right pump." at the top of the page; saved, and the claim keeps its warranty and status
- **Clean-up:** Records deleted in step 15
- **Outcome:** Not run (optional)

### M8: Rejected claim read-only; service head reads only

- **Criterion:** 21, 22, 37, 41
- **Setup:** B's rejected claim from M3; C's warranty
- **Persona:** Agent, then Service head (`Claims_Base`); run by QA
- **Action:** Agent tries to change Status, reason or mark on B's rejected claim. Service head opens the claim and C's warranty
- **Expected result:** Agent: the fields are read-only and the path doesn't move the claim. Service head reads both, with no Edit
- **Clean-up:** None: nothing is saved
- **Outcome:** Not run (optional)

## 5. Defect retest

Not applicable: WC-3 is a feature story.

## 6. Org changes during testing

None in this round: QA chose no manual checks, so plan steps 11 (turning personas on), 12, 13 and 15 were not taken. The org operations were read-only (identity check, org checker, deployment reports) and the Apex test run, whose test data is rolled back. The org changes before testing are in `build.md` section 7. No authorisation is pending. No change by hand outside a plan step was found.

## 7. Failures

None in this round. F1 (round 2, criterion 43) went back to `/sdd-build` round 4, which deployed `Claims_Base` with Read on the four Asset fields. The access fix is confirmed read-only (section 3, criterion 43), but criterion 43 stays not checked, because M1 was not run.

## 8. Not tested

| Check | Criteria                | Not run                      |
| ----- | ----------------------- | ---------------------------- |
| M1    | 1, 2, 4, 43, 45         | Not chosen by QA, 2026-12-12 |
| M2    | 5, 41                   | Not chosen by QA, 2026-12-12 |
| M3    | 6–8, 10, 11, 15, 24, 44 | Not chosen by QA, 2026-12-12 |
| M4    | 16–18                   | Not chosen by QA, 2026-12-12 |
| M5    | 19, 20                  | Not chosen by QA, 2026-12-12 |
| M6    | 27–30, 45               | Not chosen by QA, 2026-12-12 |
| M7    | 31–36                   | Not chosen by QA, 2026-12-12 |
| M8    | 21, 22, 37, 41          | Not chosen by QA, 2026-12-12 |

Criteria left "Not checked (manual check not run)": 1, 2, 4 to 8, 10, 11, 15 to 22, 24, 27 to 37, 41 and 43 to 45. Each has a passing Apex test in run `707g8000014MGRl` or a local or org check, except 45, which only M1 and M6 cover. Criterion 43's page (Status beside the mark at the top of a pump page) has not been seen since the fix.

Also not tested:

- **Persona logins.** Optional; not done in build round 4 or here.
- **Screen reader (criterion 45).** No screen reader was used.
- **Mobile.** Out of scope (spec section 4, criterion 46).
- **Date-relative tests.** `build.md` section 2 notes that `ClaimTest.insertDefaultsAndOwner` will fail from 01/04/2027, when its claim falls after the test warranty. For the tech lead.

## 9. Questions and decisions

None.

## 10. Unapproved changes

None.
