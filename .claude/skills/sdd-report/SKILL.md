---
name: sdd-report
description: Sum up one story's build and test records in report.md, with the PR description, stage 8 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-report $0

Stage 8 of `docs/workflow.md`. Run by the developer. The tech lead owns and approves `report.md`. `$0` is the story key. Its prefix is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-report.md`.

## Branch

Work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Find the story folder. If `project.md` says this story's build and test records are in its report, stop: that report already exists in its older form.
2. Read the story's `build.md` and `test.md`. Stop if either is Draft, and say which. Approved or Partially approved is enough. Read `spec.md` and `plan.md` for reference.
3. If `report.md` exists, has open unapproved changes, and the tech lead is in this session, show each with a recommendation, and let the tech lead settle them: one yes accepts every recommendation, or they go one by one.
4. Read `docs/constitution.md` and the template.
5. Fill the template from `build.md` and `test.md` only. Every statement says which record it comes from. Add no result of your own.
6. In report section 2, list every unapproved change still open in the documents the story relies on (requirements, design, story list, spec, plan, decision records, build and test records), by owner. List also, from test.md sections 3 and 4, every manual check not run and every criterion left "Not checked (manual check not run)", and from build.md section 6 every persona login not done, so the tech lead sees them before the merge. They don't block the merge.
7. Write the PR description in report section 4. It contains nothing private.
8. For report section 5, "What the templates missed", ask the developer what didn't fit in each of the story's documents, as well as what you found.
9. Platform facts: from `build.md` and `test.md`, list every platform behaviour the story learnt the hard way (a failed validation, a stopped build, a failed check) that `docs/platform-facts.md` doesn't have, or has wrong. `docs/platform-facts.md` is owned by the tech lead and approved in the PR, like `project.md`. With the developer's agreement, propose one line each in `docs/platform-facts.md`, for the tech lead to approve in the PR, with the story and date, under its heading, and list them in report section 5. Correct a line the story disproved, with the story and date.
10. If `report.md` exists and the person running this skill is not the tech lead, put changes in as unapproved changes instead of editing the body. Summarise what remains open, and ask the tech lead, when present, whether to approve `report.md`.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. A new report is written as Draft. Once the tech lead has approved it, only the tech lead's own changes go in the body; anyone else's go in as unapproved changes. Write `Status: Approved` and the approval line only after the tech lead's yes to this document in this sitting.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. A document without an "Unapproved changes" section has none. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- Rollback steps no record tried may be cited from plan section 6, marked "plan, untested". The PR's criteria line splits passes on a run or org record from passes on a report alone.
- Merging is not part of this skill. If the tech lead asks Claude to merge, follow `docs/workflow.md` section 4, Merging.
- No org operations. Write only `report.md`, lines in `docs/platform-facts.md`, and unapproved changes in other documents.
- Never commit or push unless asked.
