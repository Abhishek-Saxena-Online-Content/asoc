---
name: sdd-spec
description: Draft or update one story's business-only spec with the PO, stage 4 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-spec $0

Stage 4 of `docs/workflow.md`. Run by the PO, who owns the spec. Anyone else may run it to propose changes, which go in as unapproved changes. `$0` is the story key, such as `<KEY>-<n>`. Its prefix is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-spec.md`.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Stop if it is missing.
2. Read the story list, requirements and design `project.md` names. Stop if any is Draft, and say which. Approved or Partially approved is enough; where the spec relies on an unapproved change, name the item there.
3. Find `$0`'s row in the story list. Stop if it isn't there: a new story, defect or technical story is added with `/sdd-stories` first. Its kind is in the Kind column; with no Kind column, it is a feature story.
4. Branch: show the story's branch name, as `CLAUDE.md` names it, with the same short name as the story folder. If the branch exists, switch to it; if not, create it from an up-to-date `main`. Before switching branches, check `git status`. If there are local changes, stop and ask what to do with them; never discard or stash them on your own.
5. Find or create the story folder, on that branch, using the pattern `project.md` gives. Show its name before creating it.
6. If `spec.md` has open unapproved changes and the PO is running this skill, show each with a recommendation first, and let the PO settle them: one yes accepts every recommendation, or they go one by one.
7. Read `docs/constitution.md`, `docs/platform-facts.md` and the template. Use the kind to choose the optional blocks: foundation, defect or technical.
8. Fill the template with the PO, in business language only. Take rules from the requirements, each with its source. Ask the PO for any value that is missing. Never invent a rule; list a gap in "Questions and decisions". Write criteria QA can check, covering refusals, boundaries, empty values, many records and who can't act. A criterion that a line in `docs/platform-facts.md` makes impossible or costly becomes a question for the PO, naming the line. A criterion added after approval takes the next free number, in its topic's section.
9. If `spec.md` exists, check the plan and other documents first, and propose the smallest change that keeps them all consistent. Show the difference. The PO's yes approves the spec again. Anyone else's change goes in as unapproved changes, marked for the PO; a change another document needs goes into that one the same way.
10. Summarise open questions and open unapproved changes.
11. Review: ask the PO whether to run the reviewer on this draft now, or skip it. If they say run, run the sdd-agent-reviewer agent and wait for its report. Pass only the stage (`spec`), the story (`$0`) and the path of `spec.md`, not your own view of it. Then handle its findings together with this skill's open questions, as `docs/workflow.md` section 4 (Review findings) says. If they skip, write "Review skipped, <date>" in the document's "Questions and decisions" section.
12. The tech lead checks the spec can be built and QA checks it can be tested, in a `/sdd-review` of their own. Ask the PO whether to approve the spec.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Approved` and the approval line only after the PO's yes to this document in this sitting.
- Business only: no objects, fields, API names, components or metadata. Technical detail goes in the plan.
- An unapproved change to a business rule or criterion must be settled by the PO before `/sdd-build` starts. Say so when one is added.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. A document without an "Unapproved changes" section has none. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- No org operations. Write only `spec.md`, and unapproved changes in other documents.
- Never commit or push unless asked.
