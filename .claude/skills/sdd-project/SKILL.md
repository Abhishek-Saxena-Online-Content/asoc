---
name: sdd-project
description: Create or update a project's project.md and its git-ignored local file, stage 0 of docs/workflow.md.
argument-hint: <KEY>
disable-model-invocation: true
---

# /sdd-project $0

Stage 0 of `docs/workflow.md`. Run by the tech lead, who owns `project.md`. `$0` is the project key, the story key prefix.

Templates: `${CLAUDE_PROJECT_DIR}/templates/sdd-project.md` and `${CLAUDE_PROJECT_DIR}/templates/sdd-project.local.md`.

## Branch

If this change is made for a story and that story's branch is checked out, stay on it: every change made for a story goes in its one PR (workflow.md section 1). Otherwise this is work that isn't a story: show a branch name as `CLAUDE.md` names such work, for setting up or updating project `$0`, and if you are not already on it, create it from an up-to-date `main`. Before switching branches, check `git status`. If there are local changes, stop and ask what to do with them; never discard or stash them on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md` and `CLAUDE.md`. The project folder is where workflow.md section 7 puts it.
2. If the project folder for `$0` exists, read its `project.md` and `project.local.md`. This run updates them, keeping what is already there unless the tech lead changes it.
3. Fill `project.md` from its template, with the tech lead. Ask for each value. Anything not yet decided becomes `TBD: <what is needed, and from whom>`.
4. Fill `project.local.md` from its template with the private facts the tech lead gives. Before writing it, confirm git ignores it (`git check-ignore`). If not, stop and report.
5. If the tech lead names an org alias, you may run the identity query in `CLAUDE.md` to fill in the organisation type. It is read-only. Its Id goes only into `project.local.md`.
6. For an update, check the documents that rely on `project.md` first, and propose the smallest change that keeps them consistent. Show the difference. Summarise what is still TBD.

## Rules

- `project.md` has no Status and no unapproved changes. The tech lead approves its changes in the PR: the story's PR when made for a story. Never write an approval.
- Never put an org ID, URL, user name or secret in `project.md`. Never put a password, token or key in either file, and never ask for one.
- No other org operations. Change no file outside the project folder.
- Never commit or push unless asked.
