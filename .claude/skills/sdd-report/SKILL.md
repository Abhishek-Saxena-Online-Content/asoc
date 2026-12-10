---
name: sdd-report
description: Sum up one story's approved build and test records in report.md, with the PR description, stage 8 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-report $0

Stage 8 of `docs/workflow.md`. Run by the developer. `$0` is the story key. Its prefix is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-report.md`.

## Branch

Work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Find the story folder. If `project.md` says this story's build and test records are in its report, stop: that report already exists in its older form.
2. Read the story's `build.md` and `test.md`. Stop if either is not `Status: Approved`. Read `spec.md` and `plan.md` for reference.
3. Read `docs/constitution.md` and the template.
4. Fill the template from `build.md` and `test.md` only. Every statement says which record it comes from. Add no result of your own.
5. Write the PR description in report section 4. It contains nothing private.
6. For report section 5, "What the templates missed", ask the developer what didn't fit in each of the story's documents, as well as what you found.
7. Summarise what remains open.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Draft` only. Write an approval line only after asking, and only when the tech lead says yes to this document.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- No org operations. Write only `report.md`.
- Never commit or push unless asked.
