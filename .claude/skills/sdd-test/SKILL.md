---
name: sdd-test
description: Test one deployed story against its spec in the development org, with QA, and write test.md, stage 7 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-test $0

Stage 7 of `docs/workflow.md`. Run by QA, who owns `test.md`. `$0` is the story key. Its prefix is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-test.md`.

## Branch

Work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, `CLAUDE.md`, then the project's `project.md` and `project.local.md` (workflow.md section 7). Find the story folder. If `project.md` says this story's build and test records are in its report, stop: it was tested before this stage had its own document.
2. Read the story's `spec.md`, `plan.md` and `build.md`. Stop if any is Draft, and say which. Approved or Partially approved is enough.
3. If `test.md` exists and has open unapproved changes, show each to QA with a recommendation, and let QA settle them: one yes accepts every recommendation, or they go one by one.
4. Read `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, the standards for each technology in the plan, and the template.
5. Verify the org's identity as `CLAUDE.md` says. Run the sdd-agent-org-checker agent to check that the org holds what build.md section 9 says is there, and wait for its report. Pass only the project key and "build.md section 9 of `$0`", nothing else. If it reports a conflict, or a check it could not run that you cannot check read-only yourself, stop. If the report has a block marked "for project.local.md only", write it into `project.local.md` and nowhere else.
6. Run the story's tests in the org, as plan section 4 and `CLAUDE.md` give them. Follow each run to its final result.
7. Manual checks are optional. List every manual check in plan section 4.9 for QA, by number and title with the criterion it covers, marking any criterion the plan's section 4.1 calls "manual only". If the plan doesn't number them, number them M1, M2 and on in plan order. Ask QA once: run all of them, pick some (by number), or skip them all. Record the choice and the date in test.md section 4. Don't ask again or press for more.
8. Personas and data, only for the checks QA chose. Use the project's test personas from `project.md`'s Org baseline, by persona name. If one a chosen check needs is missing, creating it is a `/sdd-project` step: say so, and QA either drops that check or stops here. If one is inactive, turning it on is the plan's own `[AUTH]` step, with its clean-up; if the plan has no such step, say so, and QA either drops that check or stops here. Creating data for a chosen check is an `[AUTH]` step too. Turn on no persona and create no data for a check QA did not choose.
9. Go through the chosen checks with QA. Record who ran each one, as which persona, what was seen (messages word for word), and whether QA observed it or it rests on a report.
10. In test.md section 4, list every manual check from plan section 4.9 with its full instructions: the criterion, the setup, the persona, the action, the expected result and the clean-up. Mark each "Run", with what was seen; "Not run (optional)" if QA didn't choose it; or "Not run" with why, if QA chose it and it could not be finished.
11. Give every acceptance criterion in spec section 3 a result: passed, failed or not checked, with the evidence it rests on (run ID, org record, seen by Claude, or a person's report by role). A criterion whose only check is a manual check that was not run is "Not checked (manual check not run)", never "Passed". For a defect, run the steps to reproduce in spec section 1.2 again.
12. Write `test.md` from the template as you go. If it holds an earlier round, this is a new round: replace each section with this round's results, and keep one line for the old round under "Earlier rounds", with its commit and test-run IDs.
13. When done, summarise the results and anything open, including the manual checks not run and the criteria left not checked because of them. These don't stop QA approving `test.md`. Ask QA whether to approve `test.md`.

## `[AUTH]` steps

Before each step that changes an org, stop. That includes turning a persona on or off, creating or cleaning up data for a check, and sending data to another system's test endpoint. Take these steps only for the manual checks QA chose to run, and clean up what they did. Say the action, the data and the target org alias. Wait for QA's yes, in words, to that step. A yes covers that step alone. Record it in test.md section 6. If QA goes ahead without a yes, record the authorisation as "Pending" and ask for it at once; `test.md` isn't approved while one is pending, unless the tech lead decides it stands. Use synthetic data only.

If you learn that anyone changed the org by hand outside a plan step, record it in test.md section 6 at once, marked "Not a plan step", and say whether it changes what is being tested.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `test.md`'s body when QA runs this skill; anyone else's changes to it go in as unapproved changes. Write `Status: Approved` and the approval line only after QA's yes to this document in this sitting.
- In any other document, only add unapproved changes. Never edit its body, settle its items, or set its Status other than to Partially approved when adding an item.
- Never weaken a test, leave a criterion out of `test.md`, or call something passing that wasn't run and observed. A manual check not run is neither a pass nor a failure: its criterion is "Not checked (manual check not run)" unless another check gives it a result.
- A failure goes back to `/sdd-build` for a new round. A failure that shows the spec or plan is wrong: check the other documents, propose the smallest change that keeps them consistent, and with QA's agreement add it to that document as an unapproved change for its owner. A change to a business rule or criterion is for the PO, and must be settled before the next build round starts. Don't fix code or change a body in this skill.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. A document without an "Unapproved changes" section has none. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- Write only `test.md`, unapproved changes in other documents, and the org checker's usernames in `project.local.md`.
- Never commit or push unless asked.
