---
name: sdd-test
description: Test one deployed story against its approved spec in the development org, with QA, and write test.md, stage 7 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-test $0

Stage 7 of `docs/workflow.md`. Run by QA. `$0` is the story key. Its prefix is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-test.md`.

## Branch

Work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, `CLAUDE.md`, then the project's `project.md` and `project.local.md` (workflow.md section 7). Find the story folder. If `project.md` says this story's build and test records are in its report, stop: it was tested before this stage had its own document.
2. Read the story's `spec.md`, `plan.md` and `build.md`. Stop if any is not `Status: Approved`, and say which.
3. Read `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, the standards for each technology in the plan, and the template.
4. Verify the org's identity as `CLAUDE.md` says. Check read-only that the org holds what build.md section 9 says is there. If it doesn't, stop.
5. Run the story's tests in the org, as plan section 4 and `CLAUDE.md` give them. Follow each run to its final result.
6. Go through the manual checks in plan section 4.9 with QA. Record who ran each one, as which user, what was seen, and whether QA observed it.
7. Give every acceptance criterion in spec section 3 a result: passed, failed or not checked. For a defect, run the steps to reproduce in spec section 1.2 again.
8. Write `test.md` from the template as you go. When done, summarise the results and anything open.

## `[AUTH]` steps

Before each step that changes an org, stop. That includes creating or cleaning up data for a check, and sending data to another system's test endpoint. Say the action, the data and the target org alias. Wait for QA's yes to that step. A yes covers that step alone. Record it in test.md section 6. Use synthetic data only.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Draft` only. Write an approval line only after asking, and only when QA says yes to this document.
- Never weaken a test, skip a criterion, or call something passing that wasn't run and observed.
- A failure goes back to `/sdd-build`. A failure that shows the spec or plan is wrong goes back to that stage. Don't fix code or change the plan in this skill.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- Write only `test.md`.
- Never commit or push unless asked.
