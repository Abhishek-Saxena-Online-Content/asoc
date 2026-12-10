Status: Approved

Approved: Tech lead, 2026-12-10

History: moved on 2026-12-10 from section 11 of `plan.md`, where it was "Results (2026-12-08 and 2026-12-09)". Sections renumbered 1 to 6. Unchanged apart from that, references to the plan marked "plan", and the heading of section 6.

History: WC-1 was merged in PR #2 after this record was written, so "Nothing pushed" and "no pull request" below are out of date.

# WC-1 report: Warranties recorded against each pump, with valid dates

Results of `projects/WC/WC-1-warranties/plan.md` (Approved), built from `projects/WC/WC-1-warranties/spec.md` (Approved). Criteria are the spec's.

Kept apart as CLAUDE.md asks: local checks, deployment validation, deployment, and org test runs. Record IDs are not listed; job and run IDs are. Branch `feature/WC-1-warranties`, commits `7bfd596` (layout as retrieved), `50ac05d` (build), `fd0d8d5` (validation fixes), `d69beeb` (app tests). Nothing pushed.

## 1. Local checks

| Check                                 | Result                                                                                                                                                                        |
| ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Prettier on changed files             | Pass, and on every commit through the pre-commit hook.                                                                                                                        |
| `npm run prettier:verify`             | Fails on the same 93 files as before the story (pre-existing, none is WC-1).                                                                                                  |
| `npm run lint`                        | Exits 2: no Aura or LWC JavaScript in the repository (pre-existing).                                                                                                          |
| Code Analyzer 5.16.0                  | Only `ApexUnitTestClassShouldHaveRunAs` (severity 4): 7 in `WarrantyAccessTest`, 6 in `WarrantyTest`. Accepted: the tests run as users in `System.runAs` through the factory. |
| Criterion 22, no profile change       | Pass: no `profiles/` file in the branch's diff against `main`.                                                                                                                |
| Criterion 27, descriptions            | Pass: object, 4 fields, validation rule, Flow and its 3 elements. The Start element has none, by design (plan section 10).                                                    |
| Criterion 32, no IDs, URLs, addresses | Pass on 2026-12-09: 26 files searched, no hits.                                                                                                                               |

## 2. Deployment validation (check-only, nothing persisted)

| Job                  | Components | Tests           | Outcome                                                                                                            |
| -------------------- | ---------- | --------------- | ------------------------------------------------------------------------------------------------------------------ |
| `0Afg800000P9h5mCAB` | 19 of 23   | None ran        | Failed: Flow Start description; two role descriptions over 80 characters; sharing rule (role missing as a result). |
| `0Afg800000P9NexCAF` | 23 of 23   | 14 of 22 passed | Failed: 8 tests (auto-number digits, three denial signals, Active read, two app tests).                            |
| `0Afg800000PASB7CAP` | 23 of 23   | 20 of 22 passed | Failed: the two app tests only.                                                                                    |

Validation settled the guide's open points: `recordTriggerType` `CreateAndUpdate` on an after-save Flow, a Custom Error with no connector, `errorDisplayField` `End_Date__c`, the Asset related list and column names, `allInternalUsers`, and the order of `sharedTo` and `sharedFrom` were all accepted.

## 3. Deployment

| Job                  | What                                                     | Outcome                                                    |
| -------------------- | -------------------------------------------------------- | ---------------------------------------------------------- |
| `0Afg800000PAYJmCAP` | Plan step 4: 23 components of commit `fd0d8d5`, no tests | Succeeded: 22 created, Asset layout changed, nothing else. |
| `0Afg800000PAdRVCA1` | `WarrantyAccessTest` of commit `d69beeb`, no tests       | Succeeded: that one class.                                 |

Read-only after-checks: Flow version 1 deployed as Draft; `Claims_Agent_Group` status Updated; the platform created "Warranty Layout"; `Claims_Base` grants exactly one app, `Warranty_Claims` (criterion 19); the deployed app matches the source, with tabs Accounts, Assets, Warranties, Reports and Dashboards (criterion 23).

## 4. Org test runs (against deployed code)

| Run               | Classes                                      | Result                                                                                                                                   |
| ----------------- | -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `707g800001374B7` | `WarrantyTest`, `WarrantyAccessTest`         | 20 of 22: the two app tests failed (plan section 10, item 7).                                                                            |
| `707g80000135XsM` | The same, after option A                     | 21 of 21 passed (`appAndTabVisibleToReader` removed).                                                                                    |
| `707g8000013RIJh` | All three, with the Flow active (2026-12-09) | 32 of 32 passed: `WarrantyTest` 7, `WarrantyOverlapTest` 11, `WarrantyAccessTest` 14. Includes the bulk of 200 and the in-batch overlap. |

The WC-1 classes are tests only, so there is no WC-1 code coverage; the coverage in the result belongs to other classes. The overlap tests assert the spec's message but no status code, so the status code Apex sees for the Custom Error is not recorded.

## 5. Org changes after deployment

- **Assignments (2026-12-08, authorised):** `Claims_Base` and `Claims_Agent` to the user's own administrator user (plan section 10, item 8). No other user.
- **Synthetic data (2026-12-08, authorised):** one Account, "WC-1 Debug Pump 1" and "WC-1 Debug Pump 2", and warranties A (`WTY-00001`, Pump 1, 1 Jan to 31 Dec 2026), B (`WTY-00002`, Pump 1, 1 Jun 2026 to 31 May 2027, overlapping A while the Flow was Draft) and C (`WTY-00003`, Pump 2, same dates as B). The read-back showed all three Active. `WTY-00001` for the first record confirms criterion 1 on a real record.
- **Debug run (plan step 6, by the user in Flow Builder):** B found A and showed the spec's error message; C ended without an error. The user confirmed all three checks.
- **Warranty B deleted (2026-12-09, authorised).** A and C remain.
- **Flow activated:** version 1 became active on 2026-12-09 at 09:30 UTC, done by the user in Flow Builder. A read-only check confirmed it is the version deployed in plan step 4. The source file stays Draft.

## 6. Manual checks, clean-up and what remains

- Manual checks in plan 5.1 (run mode and entry formula of the active Flow), 5.2 (Warranties related list on both pumps) and 5.3 (Warranty Claims in the App Launcher) were done by the user on 2026-12-09, who reported them complete. They are the user's report: the results were not shown to me in detail, and I did not independently re-check them. Criterion 12 rests on plan 5.1; the overlap tests ran as the administrator.
- Plan step 10 clean-up: done on 2026-12-09, authorised. Warranties A and C, both pumps and the Account were deleted in that order; read-only counts afterwards show none left. They sit in the recycle bin for 15 days. `asoc` holds no WC-1 data.
- Required after delivery, not done: assign the Service Agent role and `Claims_Agent_Group` to agents, `Claims_Base` to other users. Until then no one but the administrator sees the app.
- Nothing pushed, no pull request.

Test part (sections 4 and 6) signed off: QA, 2026-12-10
