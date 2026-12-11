Status: Approved

Approved: Tech lead, 2026-12-11

# WC-2 report: Claims filed from the pump's page, with photos

Sums up `projects/WC/WC-2-claims/build.md` (Approved, developer, 2026-12-11) and `projects/WC/WC-2-claims/test.md` (Approved, QA, 2026-12-11), for `projects/WC/WC-2-claims/spec.md` (Approved, PO, 2026-12-11) and `projects/WC/WC-2-claims/plan.md` (Approved, tech lead and architect, 2026-12-11). Branch `feature/WC-2-claims`. Decision records 0003, 0004 and 0006 are Approved; 0002 and 0005 are Superseded (build.md header).

Every statement below names the record it comes from. Where a point is only in the plan, it says so, and it is given for reference, not as a result.

## 1. What was delivered

**Criteria: 48 passed, 0 failed, 0 not checked** (test.md section 3, counted from the final results of the third build round).

- 21 criteria rest on Apex tests alone: 4, 6, 9 to 11, 14 to 20, 22 to 24, 28, 31, 34, 36, 37 and 43. They passed in org run `707g8000013tNUz` and again in run `707g800001430CD`, against the version now in the org (test.md sections 2 and 3).
- 27 criteria also needed a manual check. They passed on QA's report, and for 12 of them the org also showed the result: 3, 25 to 27, 32, 33, 35, 44 to 48 (test.md section 3). The other 15 (1, 2, 5, 7, 8, 12, 13, 21, 29, 30, 38 to 42) are on screen only and rest on QA's report alone. The message wording QA saw was not recorded (test.md sections 3 and 8).
- Org test run `707g800001430CD`: 87 of 87 passed (85 test methods and 2 `@TestSetup` methods) in seven classes. Coverage was 100% for `ClaimFileRules` and for `ContentDocumentLinkTrigger` (test.md section 2).

What users get: a service agent opens a pump in the Warranty Claims app and uses File Claim to file a claim with the failure date, what happened and the expected repair cost. The claim's number takes the form `CLM-` and five digits. It starts as Draft and is owned by the agent. The before-save Flow fills in the warranty from the pump and the failure date. The agent adds files of any type and removes their own. Managers and the service head see their team's claims through the role hierarchy, but can't add or remove a claim's photos: `ContentDocumentLinkTrigger` and `ClaimFileRules` refuse it (decision record 0004). Other agents can't see the claim. Only holders of `Claims_Reassign` can change a claim's owner, from the Claims list view (test.md sections 3 and 4; build.md sections 5 and 6).

Delivered in three build rounds (build.md header):

1. **First round.** Stopped at validation: a manager who can only read a claim could attach and unlink files. The PO kept rule 8 (build.md Q3), and the trigger and `ClaimFileRules` were added under decision record 0004.
2. **Second round.** Deployed as `0Afg800000PehkbCAB` (32 components). The Flow was activated by hand afterwards (build.md sections 6 and 7).
3. **Third round.** Fixed test.md's F1 and F2, which only the manual checks found:
   - F1: no user on the minimal profile had Lightning Experience. `Claims_Base` now grants Lightning Experience User (`0Afg800000PiqVxCAJ`).
   - F2: the Minimum Access - Salesforce profile had no Asset layout, so the pump page failed. The repository's first profile file assigns the Account, Asset, Claim and Warranty layouts and nothing else (`0Afg800000Pj5tBCAR`, decision record 0006). This is an approved exception to constitution principle 5.

   Both are marked fixed on QA's report and the org's evidence (test.md section 7).

Departures from the plan (build.md section 2). None of them changes what was built or what the tests prove:

- Plan 3.2's currency query can't run in a single-currency org, so the currency was read from a formatted value instead.
- `CompactLayout`, `ListView` and `PathAssistant` have no `description` field in API 68.0, so those three components have no description.
- Validation refused `CreatedDate` as the sort field for the Asset page's Claims list. The plan's fallback, `NAME` descending, was used.
- The Asset action list was built from the UI API's live list of the pump page's actions.
- Three tests were changed after validation, and none was weakened: `agentReadsClaimWarranty`'s setup, `managerCannotAddOrRemovePhotos` collecting all three attempts, and a precondition in `ownerCannotChangeWithoutReassign`.
- `ClaimFileRulesTest` finds its personas by username prefix.
- Inside a test, a permission set group's aggregate permission set shows its members' user permissions, so plan 4.3's fallback was not needed.

Not a defect story: no cause or regression to report.

## 2. What remains open

- **Required after delivery:**
  - No permission set or group is assigned to any real user. build.md section 9 says the build assigned none. test.md section 6, step 11, removed `Claims_Reassign` and deactivated the three test users, who are kept for WC-3. The assignments the story needs are listed in plan section 6 (reference): `Claims_Agent_Group` and the Service Agent role for agents; `Claims_Base` and a role for managers and the service head; `Claims_Reassign` for the administrators the tech lead names. Each assignment is an [AUTH] step.
  - In any other org, these steps from build.md section 7, done by hand in `asoc`, are needed again: enable Path in Setup before the deployment; set the currency to INR and the time zone to Asia/Kolkata, as design 12 expects (Q1); activate `Claim_BeforeSave_SetWarranty` after a debug run. Each is an [AUTH] step.
- **Failed or not checked:**
  - No criterion failed or was left unchecked (test.md section 3).
  - Criterion 47 for the service head: not checked on screen, because no service head user exists. It rests on `ClaimFileRulesTest.serviceHeadCannotAddOrRemovePhotos` (test.md section 8).
  - Criterion 32, the other agent's part: no data changes, so it rests on QA's report alone (test.md section 8).
  - Criterion 3: M1 was run with values other than the spec's (test.md sections 3 and 4).
  - The Flow debug run of build step 7 was never reported. Its results are not recorded anywhere (build.md sections 7 and 9; test.md section 8).
  - Code Analyzer was not rerun on the first round's test classes after the post-validation test changes (build.md section 4).
- **Unverified:**
  - What QA saw on screen in M1 to M8, including the exact wording of messages (criteria 7, 8 and 45, and spec 3.7). Claude saw no screen (test.md sections 3, 4 and 8).
  - Decision record 0006's claim that the profile file changes nothing else on the profile. It was checked only for what the after-checks read (build.md section 6).
  - Whether the Files setting "Set file access to Set by Record" would change the platform's default for readers. It was not checked (build.md Q3).
  - Whether each recorded Files setting is the org's default (build.md section 1, 3.4).
- **Records to settle before merge:**
  - test.md section 6 records that QA ran plan step 10's data changes in `asoc` (claims, files) "without a yes in words", with confirmation "pending". It was never given before step 11 cleaned up. The tech lead decides whether that stands.
  - test.md section 8's first bullet still says M1 to M8 are blocked. That text is from the first round; sections 3, 4 and 7 supersede it.
- **Follow-up:** No defect or story raised by key. Suggestions from the records:
  - Add the components with no `description` field to `docs/standards/metadata.md` (build.md section 2).
  - Whether to correct plan 3.2's currency query is for the tech lead (build.md Q1).
  - The three deactivated test users are kept for WC-3 (test.md section 6).

## 3. Deployment order and rollback limits

**Order, as build.md recorded it for `asoc`** (sections 6 and 7):

1. Org settings, by hand: currency INR, time zone Asia/Kolkata, and the administrator user's time zone (Q1). Then enable Path.
2. `0Afg800000PehkbCAB`: 32 components. It includes the object, Flow (as Draft), trigger, Apex, layouts, permission sets and group, app, and `Claim_Record_Page` as the org default for Claim.
3. Activate `Claim_BeforeSave_SetWarranty`, by hand.
4. `0Afg800000PiqVxCAJ`: `Claims_Base` (Lightning Experience User) and `ClaimAccessTest`.
5. `0Afg800000Pj5tBCAR`: the profile `Minimum Access - Salesforce`, with layout assignments only. The four layouts must already exist in the target org.

All three deployments used `--test-level NoTestRun` after a check-only validation of the same source (build.md sections 5 and 6). The plan intends a single deployment in another org (plan section 6, reference). build.md and test.md record no deployment beyond `asoc`.

**What a rollback can't undo**, from what build.md and test.md record:

- The org-level currency and time zone changes, and enabling Path (build.md section 7). They are not part of the source.
- The profile's layout assignments: "Kept" after clean-up (test.md section 6). Plan section 6 (reference) says they can be moved to another layout but not removed, and that rolling them back brings F2 back.
- Deploying `Claims_Base` removed the `PreventClassicExperience` permission that QA had added by hand. App users can now switch to Salesforce Classic (build.md Q4 and section 6).
- `ContentDocumentLinkTrigger` runs on every file link added to or removed from any record in the org, not only claims (build.md section 6).
- The test records deleted at step 11, and the `.jpg` removed in M5, are in the recycle bin and not purged (test.md section 6).

build.md and test.md record no rollback, and none was tried. The rollback steps, component by component, are in plan section 6 (reference, untested).

## 4. PR description

```markdown
WC-2: Claims filed from the pump's page, with photos

A service agent files a warranty claim from a pump's page in the Warranty Claims app. The pump's warranty is filled in by a before-save Flow, the claim starts as Draft and stays with the agent who filed it, and the agent attaches photos or other files. Managers and the service head see their team's claims but can't add or remove their files (enforced by a `ContentDocumentLink` trigger, decision record 0004). Only holders of `Claims_Reassign` can change a claim's owner. The story also grants Lightning Experience through `Claims_Base` and assigns four layouts on the Minimum Access - Salesforce profile (decision record 0006), the two gaps the manual checks found.

- Spec, plan, build, test and report: `projects/WC/WC-2-claims/`
- Decision records: `projects/WC/decisions/` 0003, 0004, 0006 (Approved); 0002, 0005 (Superseded)
- Criteria: 48 passed, 0 failed, 0 not checked. 27 of them include a manual check that rests on QA's report; message wording was not recorded.
- Org test run: 87 of 87 passed; `ClaimFileRules` and `ContentDocumentLinkTrigger` at 100% coverage.
- Open:
  - No permission sets or groups assigned to real users yet (each an [AUTH] step).
  - In other orgs, Path, the currency and time zone, and Flow activation are manual steps.
  - The Flow debug run was not reported.
  - Criterion 47 for the service head is checked by Apex only.
  - One step 10 authorisation is unconfirmed in `test.md` section 6.
  - Rollback limits are in `report.md` section 3.
```

## 5. What the templates missed

From Claude's reading of the story's documents. The developer had nothing to add (2026-12-11).

| Document  | What didn't fit                                                                                                                                                                                                                                                                                                           | Suggested change                                                                                                                                                                                      |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| spec      | Criteria added by amendments (43 to 48) were placed in their topic sections, so the numbers run out of order (for example 24, 43, 25).                                                                                                                                                                                    | Say how criteria added after approval are numbered and placed.                                                                                                                                        |
| plan      | Two test failures sent the plan back twice. The amendments became new sections 3.8 and 3.9 and steps 9a to 9g, and approval now needs both the tech lead and the architect. The template has no place for amendments made after build or test started.                                                                    | Add an "Amendments" section, or a rule for numbering steps and sections added after approval.                                                                                                         |
| build.md  | There were three build rounds, and the template assumes one. Round summaries are stacked at the top, newest first; section 1's "What happened next" paragraphs run out of order; and section 9 keeps the stale first-round text above the third round's. Section 8 (Data load results) was left out, with no "None" line. | Give the template a round structure, for example a "Round" column in sections 4 to 7 and one "Ready for test" block per round. Make clear whether an optional section is deleted or kept with "None". |
| build.md  | A debug run before Flow activation has no place to record its result, so it was recorded only as "not reported".                                                                                                                                                                                                          | Add a row or section for the Flow debug run, with its result or the reason it is missing.                                                                                                             |
| test.md   | The template's Result column can't tell apart a result on QA's report, one that Claude saw, and one the org shows. A second table was added to section 3. The first-round "Pending" table was kept above it, and section 8's first bullet still reads "blocked".                                                          | Add an "Evidence" column (QA's report, org record, Apex run). For a resumed test, replace superseded rows, or mark them superseded.                                                                   |
| test.md   | Section 6's "Authorised by" column had to hold "QA, by running the checks; confirmation pending": an authorisation asked for but never given in words.                                                                                                                                                                    | Give the template a way to record an authorisation that is still pending, and say what blocks approval until it is given.                                                                             |
| report.md | The template asks for rollback limits and deployment order "from build.md or test.md" only, but neither record has a rollback section. The rollback plan is in plan section 6. The PR line "Criteria: n passed" also hides whether a pass rests on a report or on evidence.                                               | Let section 3 cite plan section 6 for rollback steps, marked as untested, or add a rollback field to `build.md`. Add an evidence split to the PR's criteria line.                                     |

## 7. Questions and decisions
