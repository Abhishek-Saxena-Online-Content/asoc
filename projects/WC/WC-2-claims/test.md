Status: Draft

# WC-2 test: Claims filed from the pump's page, with photos

Tests `projects/WC/WC-2-claims/spec.md` (Approved, PO, 2026-12-11) against `projects/WC/WC-2-claims/build.md` (Approved, developer, 2026-12-11), using the checks in `projects/WC/WC-2-claims/plan.md` (Approved, tech lead, 2026-12-11). Development org `asoc`.

Run by `/sdd-test` for QA, 2026-12-11, `sf` CLI 2.157.8. Usernames, record IDs and the org Id are not recorded here.

## 1. What was tested

- Version: commit `dd7220f` on `feature/WC-2-claims`. It is `6e5a395` plus plan 2.1 rows 20 to 22 (`ContentDocumentLinkTrigger`, `ClaimFileRules`, `ClaimFileRulesTest`), the source build.md says was deployed by job `0Afg800000PehkbCAB` while those rows were still uncommitted. `git diff 6e5a395 dd7220f -- force-app` shows only those six files. The Flow `Claim_BeforeSave_SetWarranty` was activated by the developer in build step 7.
- Checked in the org, read-only, 2026-12-11:
  - Identity: Developer Edition, not a sandbox, and the Id matches `project.local.md`. Passed.
  - Deployment `0Afg800000PehkbCAB` (`sf project deploy report`): Succeeded, 32 of 32 components, no errors, not check-only.
  - `Claim_BeforeSave_SetWarranty`: version 1 is the only version and it is active (Tooling `Flow`, `FlowDefinitionView`). `ContentDocumentLinkTrigger`: Active, API 68, the only Apex trigger in the org. The nine test classes and `ClaimFileRules`: Active, API 68.
  - Retrieved to `reference/samples/WC-2-test/` (ignored by git) and compared with `dd7220f`: the six WC-2 Apex classes, the trigger, the four validation rules and `Claims_Reassign` are the same apart from formatting. The Flow differs only in what the platform writes on retrieve (canvas positions reset to 0, `areMetricsLoggedToDataCloud` and `assignNullValuesIfNoRecordsFound` set to false) and in `<status>Active</status>`, from build step 7. `Claims_Base` and `Claims_Agent` differ only by `viewAllFields` false, which the platform adds.
  - `sf org list metadata`: `Claim__c` (object and tab), `Asset.File_Claim`, `Claim_Record_Page`, `Claim_Status_Path`, `Claim__c.Claim_Highlights`, `Claim__c.All_Claims`, `Reassign_Claims`, the `Warranty_Claims` app and the `Asset-Asset Layout` are present. `Claim__c-Claim Layout` is the only Claim layout.
  - Assignments: `Claims_Base` and `Claims_Agent` are assigned only to the developer's administrator user, from WC-1 (WC-1 report). `Claims_Reassign` and `Claims_Agent_Group` are assigned to no one. `Claims_Agent_Group` status Updated. As build.md section 9 says.
  - The debug records from build step 6 are still in the org: one Account, one pump, two warranties and one claim, which is the only claim in the org. Step 11 removes them.

## 2. Org test runs

Plan step 8's command, run once, against the deployed version, after the Flow was activated and before any `Claims_Reassign` assignment. `ClaimTest.ownerCannotChangeWithoutReassign` relies on that order (build.md section 2).

| Run               | Scope                                                                                                                                             | Version exercised                                                        | Result                                                                                                                                                                                                                                                                  | Story coverage                                           |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `707g8000013tNUz` | `ClaimTest`, `ClaimWarrantyTest`, `ClaimAccessTest`, `ClaimFileRulesTest`, and WC-1's `WarrantyTest`, `WarrantyOverlapTest`, `WarrantyAccessTest` | Deployed org code: `dd7220f`, with `Claim_BeforeSave_SetWarranty` active | Passed. The CLI reports 86 of 86: 84 test methods and the 2 `@TestSetup` methods. `ClaimTest` 14, `ClaimWarrantyTest` 11, `ClaimAccessTest` 18, `ClaimFileRulesTest` 9, `WarrantyTest` 7, `WarrantyOverlapTest` 11, `WarrantyAccessTest` 14. No failures, none skipped. | `ClaimFileRules` 100%, `ContentDocumentLinkTrigger` 100% |

The developer's run `707g8000013tlKK` (build.md section 9) was a run of the same command by `/sdd-build`. It is not a result of this test stage, and it is not counted here.

## 3. Acceptance criteria

"Run `707g8000013tNUz`" means the named tests passed in that run. A criterion that also needs a manual check is not passed until that check is observed.

| Criterion | Checked by                                                                                                                                                                              | Result                                |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- |
| 1         | M1                                                                                                                                                                                      | Pending: M1                           |
| 2         | M1                                                                                                                                                                                      | Pending: M1                           |
| 3         | `ClaimTest.insertDefaultsAndOwner`, `ClaimAccessTest.agentFilesClaimForPump` (run `707g8000013tNUz`); M1 for the number format and the message                                          | Apex passed; pending M1               |
| 4         | `ClaimTest.savesWithOnlyFailureDate` (run `707g8000013tNUz`)                                                                                                                            | Passed                                |
| 5         | `ClaimTest.refusesMissingFailureDate` (run `707g8000013tNUz`); M1                                                                                                                       | Apex passed; pending M1               |
| 6         | `ClaimTest.acceptsFailureDateToday` (run `707g8000013tNUz`, as the administrator on Asia/Kolkata)                                                                                       | Passed                                |
| 7         | `ClaimTest.refusesFailureDateTomorrow` (run `707g8000013tNUz`); M1                                                                                                                      | Apex passed; pending M1               |
| 8         | `ClaimTest.refusesZeroOrNegativeAmount` (run `707g8000013tNUz`); M1                                                                                                                     | Apex passed; pending M1               |
| 9         | `ClaimTest.refusesZeroOrNegativeAmount` (run `707g8000013tNUz`)                                                                                                                         | Passed                                |
| 10        | `ClaimTest.acceptsSmallestPositiveAmount` (run `707g8000013tNUz`)                                                                                                                       | Passed                                |
| 11        | `ClaimTest.whatHappenedHoldsFiveThousandCharacters`, `refusesWhatHappenedOverLimit` (run `707g8000013tNUz`)                                                                             | Passed                                |
| 12        | M2                                                                                                                                                                                      | Pending: M2                           |
| 13        | `ClaimAccessTest.readerCannotCreateClaim`, `managerCannotFileClaim` (run `707g8000013tNUz`); M3                                                                                         | Apex passed; pending M3               |
| 14        | `ClaimWarrantyTest.picksLatestStartOnOrBeforeFailure` (run `707g8000013tNUz`)                                                                                                           | Passed                                |
| 15        | `ClaimWarrantyTest.startDayPicksNewWarranty` (run `707g8000013tNUz`)                                                                                                                    | Passed                                |
| 16        | `ClaimWarrantyTest.lastDayKeepsOldWarranty` (run `707g8000013tNUz`)                                                                                                                     | Passed                                |
| 17        | `ClaimWarrantyTest.beforeAnyWarrantyLeavesBlank` (run `707g8000013tNUz`)                                                                                                                | Passed                                |
| 18        | `ClaimWarrantyTest.pumpWithoutWarrantiesLeavesBlank` (run `707g8000013tNUz`)                                                                                                            | Passed                                |
| 19        | `ClaimWarrantyTest.endedWarrantyIsStillAssigned` (run `707g8000013tNUz`)                                                                                                                | Passed                                |
| 20        | `ClaimWarrantyTest.failureDateChangeRecalculates` (run `707g8000013tNUz`)                                                                                                               | Passed                                |
| 21        | `ClaimAccessTest.agentCannotEditWarrantyOrStatus` (run `707g8000013tNUz`); M4                                                                                                           | Apex passed; pending M4               |
| 22        | `ClaimTest.refusesWarrantyOfAnotherPump` (run `707g8000013tNUz`)                                                                                                                        | Passed                                |
| 23        | `ClaimWarrantyTest.newWarrantyDoesNotChangeExistingClaims`, `bulkUpdateWithoutRelevantChangeKeepsWarranty` (run `707g8000013tNUz`)                                                      | Passed                                |
| 24        | `ClaimWarrantyTest.bulkInsertOf200AcrossPumps`, `bulkUpdateWithoutRelevantChangeKeepsWarranty` (run `707g8000013tNUz`); by automated test, as QA accepted (spec Q4)                     | Passed                                |
| 25        | `ClaimAccessTest.agentAddsPhotosOfAnyType`, `ClaimFileRulesTest.agentLinksFileTo200OwnClaims` (run `707g8000013tNUz`); M5                                                               | Apex passed; pending M5               |
| 26        | `ClaimAccessTest.agentAddsPhotosOfAnyType` (run `707g8000013tNUz`); M5                                                                                                                  | Apex passed; pending M5               |
| 27        | `ClaimTest.savesWithOnlyFailureDate` (run `707g8000013tNUz`); M5 for the empty photos area                                                                                              | Apex passed; pending M5               |
| 28        | `ClaimAccessTest.photosFollowClaimVisibility` (run `707g8000013tNUz`)                                                                                                                   | Passed                                |
| 29        | M4                                                                                                                                                                                      | Pending: M4                           |
| 30        | `ClaimAccessTest.agentCannotEditWarrantyOrStatus` (run `707g8000013tNUz`); M4                                                                                                           | Apex passed; pending M4               |
| 31        | `ClaimAccessTest.agentEditsOwnDraftClaim` (run `707g8000013tNUz`)                                                                                                                       | Passed                                |
| 32        | `ClaimAccessTest.otherAgentCannotSeeClaim` (run `707g8000013tNUz`). M6's other-agent part not yet run: a third licence is now free (section 8)                                          | Apex passed; pending M6 (other agent) |
| 33        | `ClaimAccessTest.managerSeesTeamClaims`, `photosFollowClaimVisibility` (run `707g8000013tNUz`); M6                                                                                      | Apex passed; pending M6               |
| 34        | `ClaimAccessTest.serviceHeadSeesAllClaims` (run `707g8000013tNUz`)                                                                                                                      | Passed                                |
| 35        | `ClaimTest.ownerCannotChangeWithoutReassign`, `ClaimAccessTest.noOneButReassignHoldersHandsOverClaim`, `reassignPermissionSetGrantsOnlyTheCustomPermission` (run `707g8000013tNUz`); M8 | Apex passed; pending M8               |
| 36        | `ClaimAccessTest.noOneButAdministratorsDeletesClaims`, `basePermissionsOnClaim`, `ClaimTest.administratorDeletesClaim` (run `707g8000013tNUz`)                                          | Passed                                |
| 37        | `ClaimAccessTest.agentReadsClaimWarranty`, WC-1's `WarrantyAccessTest.readerReadsWarrantiesIncludingActive` (run `707g8000013tNUz`)                                                     | Passed                                |
| 38        | M2                                                                                                                                                                                      | Pending: M2                           |
| 39        | M4                                                                                                                                                                                      | Pending: M4                           |
| 40        | `ClaimAccessTest.basePermissionsOnClaim` (run `707g8000013tNUz`); M6                                                                                                                    | Apex passed; pending M6               |
| 41        | M7                                                                                                                                                                                      | Pending: M7                           |
| 42        | M1 to M8 on a desktop browser                                                                                                                                                           | Pending: M1 to M8                     |
| 43        | `ClaimWarrantyTest.pumpChangeRecalculates` (run `707g8000013tNUz`)                                                                                                                      | Passed                                |
| 44        | `ClaimAccessTest.agentRemovesOwnPhoto`, `ClaimFileRulesTest.agentUnlinksFileFromOwnClaim` (run `707g8000013tNUz`); M5                                                                   | Apex passed; pending M5               |
| 45        | `ClaimAccessTest.managerCannotAddOrRemovePhotos`, `ClaimFileRulesTest.managerRefusedWithMessage` (run `707g8000013tNUz`); M6                                                            | Apex passed; pending M6               |
| 46        | `ClaimTest.reassignPermissionAllowsOwnerChange` (run `707g8000013tNUz`); M8                                                                                                             | Apex passed; pending M8               |
| 47        | `ClaimFileRulesTest.serviceHeadCannotAddOrRemovePhotos`, `managerUploadOfSeveralFilesRefused`, `bulkLinksMixedClaimsAndOtherRecords` (run `707g8000013tNUz`); M6 for the manager only   | Apex passed; pending M6               |
| 48        | `ClaimFileRulesTest.filesOnOtherRecordsUnaffected`, `bulkLinksMixedClaimsAndOtherRecords`, and WC-1's tests (run `707g8000013tNUz`); M6 (manager's file on a pump)                      | Apex passed; pending M6               |

## 4. Manual checks

Setup (plan step 9, section 6), checked read-only after it was created:

- "WC2 Test Agent": Minimum Access - Salesforce, Service Agent role, `Claims_Agent_Group`, Asia/Kolkata, locale en_IN.
- "WC2 Test Manager": Minimum Access - Salesforce, Claims Manager role, `Claims_Base` only, Asia/Kolkata, locale en_IN. Also the user without agent access for M3.
- `Claims_Reassign` assigned to the developer's administrator user, for M8 only.
- "WC2 Test Account"; pump "WC2 Test Pump M1" with warranties 01/04/2022 to 31/03/2024 and 01/04/2024 to 31/03/2027; pump "WC2 Test Pump M2" with none.

Checks M1 to M8: blocked, none run. QA reported, 2026-12-11, when starting the checks, that the Minimum Access - Salesforce profile has no Lightning Experience enabled, so the test users can't use the Lightning app. Confirmed read-only the same day: `PermissionsLightningExperienceUser` is false on the profile and on `Claims_Base`, `Claims_Agent`, `Claims_Agent_Group` and `Claims_Reassign`. Section 7, F1.

Observed after QA's own change to `Claims_Base` (section 6), 2026-12-11. QA logged in as WC2 Test Agent and saw the Warranty Claims app with its Accounts, Assets, Warranties and Claims tabs, and opened pump M1. The pump page's Details tab showed "Looks like there's a problem." and the error "One or more profiles have no page layout assigned for the 'Asset' Object." No File Claim or record detail was reachable, so no check could start. Screenshot kept by QA; its URL, record ID and username are not copied here. Section 7, F2.

## 5. Defect retest

None: WC-2 is a feature story.

## 6. Org changes during testing

The test run in section 2 changed no data: Apex tests roll back. The retrieve in section 1 only read from the org.

| Action                                                                                                                                                                                                                                                                                                                                                                                                                                            | Org    | Authorised by | Date       | Cleaned up                                                                                                   |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------ | ------------- | ---------- | ------------------------------------------------------------------------------------------------------------ |
| Plan step 9: two synthetic users, "WC2 Test Agent" (Service Agent, `Claims_Agent_Group`) and "WC2 Test Manager" (Claims Manager, `Claims_Base`), with `@example.com` addresses; `Claims_Reassign` assigned to the developer's administrator user; Account "WC2 Test Account", pumps M1 and M2, two warranties on M1 (`sf data create record`)                                                                                                     | `asoc` | QA            | 2026-12-11 | Not yet: step 11. Records deleted, `Claims_Reassign` assignment removed, users deactivated and kept for WC-3 |
| Plan step 10: manual checks M1 to M8, by QA in the browser: claims filed by the agent on pump M1, files uploaded to and removed from claims, the manager's refused file attempts and a file on pump M1, attempted owner changes. Authorised, then blocked by F1 (section 7) before any check ran. Checked read-only afterwards: the only claim in the org is build step 6's debug claim, and the test pumps have no files, so nothing was created | `asoc` | QA            | 2026-12-11 | Nothing to clean up. A new authorisation is needed when the checks resume                                    |
| Not a plan step, not authorised through this stage: QA added the Lightning Experience User permission to `Claims_Base` by hand in Setup, to try the checks after F1. The org shows `Claims_Base` changed at 2026-12-11 03:26 UTC. `Claims_Base` in `dd7220f` does not grant it, so the org now differs from the tested version for every holder of `Claims_Base`, including the agent through `Claims_Agent_Group`                                | `asoc` | QA, by hand   | 2026-12-11 | No. Kept or reverted by the fix for F1, when the plan decides how Lightning access is granted                |
| Part of plan step 11, taken early: the `Claims_Reassign` assignment removed from the developer's administrator user, so `ClaimTest.ownerCannotChangeWithoutReassign` can pass in the F1 and F2 fix's validation. Checked read-only afterwards: no one holds `Claims_Reassign`. M8 will need it assigned again, with a new authorisation                                                                                                           | `asoc` | QA            | 2026-12-11 | Yes: this is the clean-up of step 9's assignment                                                             |

## 7. Failures

**F1, 2026-12-11: no non-administrator can use the Lightning app, so manual checks M1 to M8 can't run.** Found by QA at step 10.

- **What was seen:** QA reported that the test users' profile, Minimum Access - Salesforce, has no Lightning Experience. Checked read-only: the Lightning Experience User permission is off on that profile and on every WC permission set and group. It is on for System Administrator and Standard User. The test users' own preference for Lightning is on, so the missing piece is the permission.
- **Why it matters:** the plan's personas (4.2, Q3) and the assignments it requires after delivery (section 6) use a minimal profile plus the WC permission sets. Under that model no agent, manager or service head can reach File Claim, the claim page, the path or Files. That covers every criterion checked on screen: 1 to 3, 5, 7, 8, 12, 13, 21, 25 to 27, 29, 30, 33, 35, 38 to 42 and 44 to 48. The Apex tests can't show this, because Apex doesn't need the permission (testing.md: one layer passing doesn't prove the others).
- **Not a build departure:** build.md delivered what plan 2.6 and design 5.4 specify. Neither of them, nor WC-1's documents or the standards, mentions Lightning Experience User.
- **Goes back to:** `/sdd-plan` for the tech lead, and the design for the architect if the access model in design 5.4 changes. Which permission set grants Lightning access, or whether a profile is used, is their decision. `/sdd-build` then deploys the fix, and `/sdd-test` resumes at the manual checks. Nothing was changed in this stage to work around it: the test users were not moved to another profile.
- **Result after the fix:** not yet. QA's change by hand (section 6) let the agent into the Lightning app, which supports the cause, but it is not the fix: it isn't in source or the plan, and the checks still couldn't run (F2).

**F2, 2026-12-11: the pump page fails for users on the Minimum Access - Salesforce profile, because that profile has no Asset layout.** Found by QA at step 10, as the agent.

- **What was seen:** on pump M1's Details tab, "Looks like there's a problem." and "One or more profiles have no page layout assigned for the 'Asset' Object." (section 4).
- **Checked read-only:** Tooling `ProfileLayout` shows the Asset Layout assigned to 42 of the org's 44 profiles. Not to Minimum Access - Salesforce, which the plan's personas use (4.2, Q3), nor to Minimum Access - API Only Integrations. The Claim Layout is assigned to all 44.
- **Why the earlier checks missed it:** build.md section 1 (3.5) recorded "46 profile assignments, all `Asset Layout`" as a pass. That counted rows; it did not compare them profile by profile, and 4 of the 46 rows are for profiles the `Profile` query doesn't return. The gap is older than WC-2: the Asset layout and its assignments date from WC-1.
- **Why it matters:** File Claim, the pump's Claims list and criteria 1 to 3, 5, 7, 8, 12, 13 and 38 are on the pump page. Under the plan's personas no agent or manager can use it.
- **Goes back to:** `/sdd-plan` for the tech lead, with F1. Assigning a layout to a profile is a profile change, which `CLAUDE.md` says needs agreement first, and which plan 3.6 avoided for Claim. Alternatives, such as another profile for app users, are also the tech lead's and architect's decision. Nothing was changed in this stage.
- **Result after the fix:** not yet.

## 8. Not tested

- Manual checks M1 to M8: blocked by F1 and F2 (section 7). Every criterion marked "pending" in section 3 stays unchecked on screen until F1 is fixed and the checks run.
- M6's other-agent part (criterion 32 on screen): not run yet. When step 9 ran, the org had 2 free Salesforce licences, which went to the agent and manager (plan Q3). QA reported on 2026-12-11 that one more is free, and a read-only check confirmed it: 4 total, 3 used. When the checks resume, a third test user, another agent, can be created as an `[AUTH]` step, so that M6's other-agent part runs. Until then criterion 32 rests on `ClaimAccessTest.otherAgentCannotSeeClaim`.
- Criterion 47 for the service head on screen: no service head user exists (plan 4.1, Q3). It rests on `ClaimFileRulesTest.serviceHeadCannotAddOrRemovePhotos`.
- The Flow debug run of build step 7 was not reported (build.md section 9). This stage does not repeat it: the active version is checked by `ClaimWarrantyTest` in run `707g8000013tNUz` (testing.md: a debug run does not prove the deployed version).

## 9. Questions and decisions
