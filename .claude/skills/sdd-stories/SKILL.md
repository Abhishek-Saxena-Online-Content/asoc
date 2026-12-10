---
name: sdd-stories
description: Draft or update a project's story list with the PO, from approved requirements and design, stage 3 of docs/workflow.md.
argument-hint: <KEY>
disable-model-invocation: true
---

# /sdd-stories $0

Stage 3 of `docs/workflow.md`. Run by the PO. `$0` is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-stories.md`.

## Branch

This is work that isn't a story. Show a branch name as `CLAUDE.md` names such work, for the story list of project `$0`. If you are not already on that branch, create it from an up-to-date `main`. Before switching branches, check `git status`. If there are local changes, stop and ask what to do with them; never discard or stash them on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Stop if it is missing.
2. Read the requirements and design `project.md` names. Stop if either is not `Status: Approved`, and say which.
3. Read `docs/constitution.md` and the template.
4. Slice each feature into stories to the sizing rules in workflow.md section 5. Give each story its kind, outcome, features, what it delivers and its dependencies, in delivery order. Name foundation stories for the PO to approve by name.
5. A defect or technical story the PO adds goes in as a row of that kind.
6. If the list exists, keep its keys and never renumber. Keep its columns: in a list without a Kind column, add one only if the PO agrees, and only when a story isn't a feature story. Show the difference. An amended Approved list goes back to Draft.
7. Summarise open questions. Suggest a `/sdd-review` in a fresh session, where the architect checks dependencies and sizes.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Draft` only. Write an approval line only after asking, and only when the PO says yes to this document.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- No org operations. Write only the story list.
- Never commit or push unless asked.
