---
name: sdd-design
description: Draft or update a project's solution design with the architect, from approved requirements, stage 2 of docs/workflow.md.
argument-hint: <KEY>
disable-model-invocation: true
---

# /sdd-design $0

Stage 2 of `docs/workflow.md`. Run by the architect. `$0` is the project key.

Templates: `${CLAUDE_PROJECT_DIR}/templates/sdd-design.md`, and `${CLAUDE_PROJECT_DIR}/templates/sdd-decision.md` for decision records.

## Branch

This is work that isn't a story. Show a branch name as `CLAUDE.md` names such work, for the design of project `$0`. If you are not already on that branch, create it from an up-to-date `main`. Before switching branches, check `git status`. If there are local changes, stop and ask what to do with them; never discard or stash them on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Stop if it is missing.
2. Read the requirements `project.md` names. Stop if they are not `Status: Approved`, and say so.
3. Read `docs/constitution.md`, every standard in `docs/standards/`, the extra standards `project.md` lists, and the template.
4. Fill the template with the architect. Cover every feature and rule, or list it as a question. Nothing goes beyond the requirements. List org facts as unverified; don't query the org.
5. A departure from a standard, an exception to the constitution, or system-context work gets a decision record, at `Status: Draft`, in the decisions folder `project.md` names, with the next free number. Name it in the design.
6. If the design exists, show the difference. An amended Approved design goes back to Draft.
7. Summarise open questions, and decision records waiting for the tech lead. Suggest a `/sdd-review` in a fresh session.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Draft` only. Write an approval line only after asking, and only when that person says yes to that one document: the architect for the design, the tech lead for a decision record.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- No org operations. Write only the design and its decision records.
- Never commit or push unless asked.
