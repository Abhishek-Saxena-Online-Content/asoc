---
name: sdd-design
description: Draft or update a project's solution design with the architect, from the requirements, stage 2 of docs/workflow.md.
argument-hint: <KEY>
disable-model-invocation: true
---

# /sdd-design $0

Stage 2 of `docs/workflow.md`. Run by the architect, who owns the design. Anyone else may run it to propose changes, which go in as unapproved changes. `$0` is the project key.

Templates: `${CLAUDE_PROJECT_DIR}/templates/sdd-design.md`, and `${CLAUDE_PROJECT_DIR}/templates/sdd-decision.md` for decision records.

## Branch

If this change is made for a story and that story's branch is checked out, stay on it: every change made for a story goes in its one PR (workflow.md section 1). Otherwise this is work that isn't a story: show a branch name as `CLAUDE.md` names such work, for the design of project `$0`, and if you are not already on it, create it from an up-to-date `main`. Before switching branches, check `git status`. If there are local changes, stop and ask what to do with them; never discard or stash them on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Stop if it is missing.
2. Read the requirements `project.md` names. Stop if they are Draft, and say so. Approved or Partially approved is enough; where the design relies on an unapproved change, name the item there.
3. If the design, or a decision record it names, has open unapproved changes and its owner is running this skill, show each with a recommendation first, and let the owner settle them: one yes accepts every recommendation, or they go one by one.
4. Read `docs/constitution.md`, every standard in `docs/standards/`, the extra standards `project.md` lists, and the template.
5. Fill the template with the architect. Cover every feature and rule, or list it as a question. Nothing goes beyond the requirements. List org facts as unverified; don't query the org.
6. A departure from a standard, an exception to the constitution, or system-context work gets a decision record, at `Status: Draft`, in the decisions folder `project.md` names, with the next free number. Name it in the design.
7. If the design exists, check the requirements, story list, specs and plans that rely on it first, and propose the smallest change that keeps them all consistent. Show the difference. The architect's yes approves the design again. Anyone else's change goes in as unapproved changes; a change another document needs goes into that one the same way.
8. Summarise open questions, open unapproved changes, and decision records waiting for the tech lead.
9. Review: ask the architect whether to run the reviewer on this draft now, or skip it. If they say run, run the sdd-agent-reviewer agent and wait for its report. Pass only the stage (`design`), the story (the story key if this change is made for a story, otherwise `none`) and the path of the design, not your own view of it. Then handle its findings together with this skill's open questions, as `docs/workflow.md` section 4 (Review findings) says. If they skip, write "Review skipped, <date>" in the document's "Questions and decisions" section.
10. Ask the architect whether to approve the design.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Approved` and the approval line only after the owner's yes to that one document in this sitting: the architect for the design, the tech lead for a decision record.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. A document without an "Unapproved changes" section has none. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- No org operations. Write only the design, its decision records, and unapproved changes in other documents.
- Never commit or push unless asked.
