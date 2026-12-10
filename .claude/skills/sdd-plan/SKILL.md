---
name: sdd-plan
description: Draft or update one story's technical plan for the tech lead, from the approved spec and design, stage 5 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-plan $0

Stage 5 of `docs/workflow.md`. Run by the tech lead. `$0` is the story key. Its prefix is the project key.

Templates: `${CLAUDE_PROJECT_DIR}/templates/sdd-plan.md`, and `${CLAUDE_PROJECT_DIR}/templates/sdd-decision.md` for decision records.

## Branch

Work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Find the story folder.
2. Read the story's `spec.md` and the design. Stop if either is not `Status: Approved`, and say which.
3. Read `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, the standards for every technology the story touches (`CLAUDE.md` says which), the extra standards `project.md` lists, and the template.
4. Inspect the repository for the components, automation and tests the story touches. Reuse safe patterns and report unsafe ones.
5. Fill the template. Every component and test traces to the spec and design. Map every criterion to a test or check. Mark every step that changes an org `[AUTH]`. A defect needs a test that fails before the fix.
6. A departure from a standard or the design, an exception to the constitution, or system-context work gets a decision record, at `Status: Draft`, in the decisions folder `project.md` names, with the next free number. Name it in the plan. A departure from the design also needs the architect's approval of the plan.
7. If `plan.md` exists, show the difference. An amended Approved plan goes back to Draft.
8. Summarise open questions, and decision records waiting for the tech lead. Suggest a `/sdd-review` in a fresh session.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Draft` only. Write an approval line only after asking, and only when that person says yes to that one document: the tech lead (and the architect, if it departs from the design) for the plan, the tech lead for a decision record.
- Planning only: build nothing and run no org operation. Org facts go in plan section 3, for `/sdd-build` to check.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- Write only `plan.md` and its decision records.
- Never commit or push unless asked.
