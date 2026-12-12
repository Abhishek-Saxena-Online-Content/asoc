Status: Approved

Approved: Tech lead, 2026-12-12

# WC-3 report: Ineligible claims rejected automatically with a reason

Sums up `projects/WC/WC-3-eligibility/build.md` (Approved) and `projects/WC/WC-3-eligibility/test.md` (Approved), for `projects/WC/WC-3-eligibility/spec.md` (Approved) and `projects/WC/WC-3-eligibility/plan.md` (Approved). Branch `feature/WC-3-eligibility`.

## 1. What was delivered

Against the spec's 47 criteria (test.md section 3, round 3): **14 passed, 0 failed, 33 not checked**. Every pass rests on Apex run `707g8000014MGRl` (124 of 124 test methods passed), a read-only org check or a local check recorded in build.md; none rests on a person's report alone. The 33 not checked each name a manual check QA chose not to run in round 3 (test.md section 4). All but criterion 45 also have a passing Apex test or a local or org check (test.md section 8).

What users get (spec section 1; deployed as build.md section 9 says): when an agent files a claim, or changes a Draft claim's pump or failure date, the claim is checked. A claim for an excluded pump, with no warranty on the failure date, or that failed after its warranty ended becomes Rejected at once, with the reason and the automatic mark; an eligible claim stays Draft. Claims managers mark pumps excluded and correct a warranty's pump and dates; agents can no longer change those after creating a warranty. App users can now read a pump's Status, Serial Number, Account and Install Date, so the exclusion mark shows next to Status at the top of the pump page (build round 4, the fix for F1).

Rounds (build.md and test.md, "Earlier rounds"): build round 3 deployed the story (`0Afg800000PnSmLCAV`, 72 of 72) and both Flows were activated; test rounds 1 and 2 failed criterion 43 (F1: no Read on the pump's Status and other details). Build round 4 deployed `Claims_Base` alone (`0Afg800000PouDVCAZ`, after validation `0Afg800000PosRpCAJ`, 124 of 124 passed); test round 3 tested it.

Departures from the plan (build.md section 2):

- Round 4 built, validated and deployed only `Claims_Base` (row 12), as plan section 5's "Later build rounds" allows, approved by the tech lead, 2026-12-12.
- `Claims_Base`'s description was not changed: it already covers the four Asset fields, and is 250 of 255 characters.
- Earlier departures were settled in the plan before deployment: decision record 0008, superseding 0007, deploys the Asset object file with its other components Unchanged (build.md, round 2 line and B14).

## 2. What remains open

- **Required after delivery:** none recorded. build.md section 9: both Flows active, `Claims_Manager_Group` assigned to the Manager persona only, all four personas inactive. Giving `Claims_Manager_Group` to real claims managers, with the Claims Manager role, is an org change outside this story (plan section 6).
- **Failed or not checked:** nothing failed in round 3 (test.md section 7). **Criterion 43**, F1's criterion, is not checked: the access fix is confirmed read-only (`Claims_Base` grants Read, not Edit, on `Asset.Status`, `SerialNumber`, `InstallDate` and `AccountId`; test.md sections 1 and 3, build.md section 6), but no one has seen Status beside the mark on a pump page since the fix, because M1 was not run.
- **Optional checks not done** (they don't block the merge):
  - Manual checks M1 to M8, all not run in round 3: QA chose none, 2026-12-12 (test.md section 4).
  - Criteria left "Not checked (manual check not run)": 1, 2, 4 to 8, 10, 11, 15 to 22, 24, 27 to 37, 41 and 43 to 45 (test.md section 8). Criterion 45 (keyboard and screen reader) is covered only by M1 and M6. Test round 2 ran M1 to M4 on the same claim behaviour (test.md, "Earlier rounds"), but QA's rule counts only the current round.
  - Persona logins after build round 4's deployment: not done (build.md section 6), and not done in test round 3 (test.md section 4).
- **Unverified:**
  - Criterion 43 on a pump page (above).
  - B15: the manager's owner change was refused, but the exception's type and message were not recorded (build.md section 1).
  - Screen reader: never used (test.md section 8). Mobile: out of scope (criterion 46).
  - `ClaimTest.insertDefaultsAndOwner` will fail from 01/04/2027, when its claim's failure date falls after the test warranty (build.md section 2; test.md section 8). For the tech lead.
  - Risks the plan lists as unverified: an administrator can still move a rejected claim to another status; claims managers can change a pump's name, parent asset and address; Draft claims are not re-checked when a pump is marked or a warranty corrected; a claim saved at the same moment its warranty's pump changes could pass the Flow's check (plan section 6).
- **Follow-up:** none raised by key. The date-relative test above is for the tech lead to decide.
- **Unapproved changes still open:** none. Requirements, design and story list have no "Unapproved changes" section; spec, plan, build.md, test.md and decision records 0003, 0004, 0006 and 0008 list none (0001, 0002, 0005 and 0007 are Superseded).

## 3. Deployment order and rollback limits

Deployment order, as build.md recorded it in the development org:

1. Rows 1 to 31 of plan 2.1 in one deployment (`0Afg800000PnSmLCAV`, build round 3), with the Asset object file assigning `Asset_Highlights` and Asset's other components sent Unchanged (0008; build.md B14).
2. Activation of `Claim_BeforeSave_AutoReject` version 1 and `Warranty_AfterSave_Validate` version 2, after debug runs (plan step 8; build.md, round 3 line and section 9). Source keeps both Flows Draft.
3. `Claims_Base` with Read on the four Asset fields (`0Afg800000PouDVCAZ`, build round 4).
4. Assigning `Claims_Manager_Group` to the Manager persona was a `/sdd-project` step (plan step 10).

Beyond the development org, the plan deploys everything in one deployment (steps 1 and 3 together, from the merged source), then activates the Flows (plan section 6, plan, untested).

Rollback limits (plan section 6, plan, untested):

- Claims already rejected stay Rejected, with their reason and mark, when the Flows are deactivated; turning them back to Draft is a data change, [AUTH], for the PO to decide.
- Deleting the new fields loses the exclusion marks and rejection reasons.
- Flow activation is undone by hand in Setup: deactivate `Claim_BeforeSave_AutoReject`, reactivate the WC-1 version of `Warranty_AfterSave_Validate`.
- The compact layout is unassigned by deploying the Asset object file again with `compactLayoutAssignment` `SYSTEM`, under 0008's component-list rule.
- The Manager persona's group assignment is removed before the permission sets can be deleted.

## 4. PR description

```markdown
WC-3: Ineligible claims rejected automatically with a reason

A claim for an excluded pump, with no warranty on the failure date, or that failed after its warranty ended is rejected as it is saved, with the reason and an automatic mark; eligible claims stay Draft. Claims managers mark pumps excluded and correct a warranty's pump and dates; agents can no longer change those after creating a warranty. App users can now read a pump's Status, Serial Number, Account and Install Date, so the exclusion mark shows beside Status on the pump page.

- Spec, plan, build, test and report: `projects/WC/WC-3-eligibility/`
- Decision record: `projects/WC/decisions/0008-asset-object-file-with-unchanged-children.md` (supersedes 0007)
- Criteria: 14 passed, 0 failed, 33 not checked; of the passes, 14 on a test run or org record, 0 on a person's report alone
- Tests: Apex run `707g8000014MGRl`, 124 of 124 passed, against the deployed version with both Flows active
- Open:
  - Manual checks M1 to M8 not run in test round 3 (QA's choice). Criteria not checked because of it: 1, 2, 4–8, 10, 11, 15–22, 24, 27–37, 41, 43–45. Criterion 43 (F1's fix) is confirmed by a read-only access check but not yet seen on a pump page; criterion 45 has no other check.
  - Persona logins after the last deployment not done (optional).
  - `ClaimTest.insertDefaultsAndOwner` will fail from 01/04/2027 (date-relative test data), for the tech lead.
  - No unapproved changes open.
```

## 5. What the templates missed

From Claude's reading of the story's documents. The developer had nothing to add (2026-12-12).

| Document          | What didn't fit                                                                                                                                                                                                              | Suggested change                                                                                                                                                                   |
| ----------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| spec              | Criterion 47, added in review, sits after 23, out of order (as in WC-2).                                                                                                                                                     | Say how criteria added after the first draft are numbered and placed.                                                                                                              |
| plan and build.md | Later build rounds had no place: the plan gained a "Later build rounds" paragraph, and build round 4's org checks 3 and 4 reported "conflicts" that were the expected state after round 3.                                   | Give the plan template a later-rounds rule (what is rebuilt, validated and redeployed), and let org checks state what they expect after an earlier round's deployment.             |
| build.md          | Section 8 (Data load results) is missing rather than kept as "None"; the "Also learnt" Account Read line appears twice in section 1; section 9 still says round 4 is "to be committed" after it was committed as afb205b.    | Make the skill keep every section, and update section 9 when the round is committed, or name the commit only once it exists.                                                       |
| build.md          | Section 9 names the version by commit and deployment job, which the read-only org checker can't read; `/sdd-test` read the deployment reports itself.                                                                        | Have section 9 also list facts the checker can read (active Flow versions, assignments, field permissions), or let `/sdd-test` read the deployment report as a named step.         |
| test.md           | A new round replaces every section, so criteria a person checked in round 2 on components round 4 didn't change now read "Not checked". The template can't carry an earlier round's result forward for unchanged components. | Allow a criterion to keep an earlier round's result when the build round since then didn't touch what it covers, citing that round and its evidence; or say plainly that it can't. |
| report.md         | build.md has no deployment-order or rollback record across rounds, so section 3 cites plan section 6, marked untested.                                                                                                       | Add a cumulative deployment-order line to build.md section 9, or keep citing plan section 6.                                                                                       |

Platform facts added to `docs/platform-facts.md`: none, by the developer's decision, 2026-12-12. build.md section 1 marks B1 to B9, B13 to B15 and the Account Read dependency of Asset access as "Adds"; they stay recorded there.

## 7. Questions and decisions

None.

## 8. Unapproved changes

None.
