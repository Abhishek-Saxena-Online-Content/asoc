---
name: sdd-stories
description: Draft or update a project's story list with the PO, from the requirements and design, stage 3 of docs/workflow.md.
argument-hint: <KEY>
disable-model-invocation: true
---

# /sdd-stories $0

Stage 3 of `docs/workflow.md`. Run by the PO, who owns the story list. Anyone else may run it to propose changes, which go in as unapproved changes. `$0` is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-stories.md`.

## Branch

If this change is made for a story and that story's branch is checked out, stay on it: every change made for a story goes in its one PR (workflow.md section 1). Otherwise this is work that isn't a story: show a branch name as `CLAUDE.md` names such work, for the story list of project `$0`, and if you are not already on it, create it from an up-to-date `main`. Before switching branches, check `git status`. If there are local changes, stop and ask what to do with them; never discard or stash them on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Stop if it is missing.
2. Read the requirements and design `project.md` names. Stop if either is Draft, and say which. Approved or Partially approved is enough; where the list relies on an unapproved change, name the item there.
3. If the story list has open unapproved changes and the PO is running this skill, show each with a recommendation first, and let the PO settle them: one yes accepts every recommendation, or they go one by one.
4. Read `docs/constitution.md` and the template.
5. Slice each feature into stories to the sizing rules in workflow.md section 5. Give each story its kind, outcome, features, what it delivers and its dependencies, in delivery order. Name foundation stories for the PO to approve by name.
6. A defect or technical story goes in as a row of that kind: in the body when the PO adds it, or as an unapproved change for the PO when anyone else does.
7. If the list exists, keep its keys and never renumber. Keep its columns: in a list without a Kind column, add one only if the PO agrees, and only when a story isn't a feature story. Check the specs and plans that rely on the list first, and propose the smallest change that keeps them all consistent. Show the difference. The PO's yes approves the list again.
8. Summarise open questions and open unapproved changes. Suggest a `/sdd-review` in a fresh session, where the architect checks dependencies and sizes. Ask the PO whether to approve the list.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Approved` and the approval line only after the PO's yes to this document in this sitting.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. A document without an "Unapproved changes" section has none. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- No org operations. Write only the story list, and unapproved changes in other documents.
- Never commit or push unless asked.
