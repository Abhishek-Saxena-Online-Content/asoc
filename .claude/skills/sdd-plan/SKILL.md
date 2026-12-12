---
name: sdd-plan
description: Draft or update one story's technical plan for the tech lead, from the spec and design, stage 5 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-plan $0

Stage 5 of `docs/workflow.md`. Run by the tech lead, who owns the plan. Anyone else may run it to propose changes, which go in as unapproved changes. `$0` is the story key. Its prefix is the project key.

Templates: `${CLAUDE_PROJECT_DIR}/templates/sdd-plan.md`, and `${CLAUDE_PROJECT_DIR}/templates/sdd-decision.md` for decision records.

## Branch

Work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own. Decision records and design changes made for this story stay on this branch.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, then the project's `project.md` (workflow.md section 7). Find the story folder.
2. Read the story's `spec.md` and the design. Stop if either is Draft, and say which. Approved or Partially approved is enough; where the plan relies on an unapproved change, name the item there.
3. If `plan.md`, or a decision record it names, has open unapproved changes and the tech lead is running this skill, show each with a recommendation first, and let the tech lead settle them: one yes accepts every recommendation, or they go one by one.
4. Read `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, the standards for every technology the story touches (`CLAUDE.md` says which), the extra standards `project.md` lists, `docs/platform-facts.md`, the Org baseline in `project.md`, and the template.
5. Inspect the repository for the components, automation and tests the story touches. Reuse safe patterns and report unsafe ones.
6. Fill the template. Every component and test traces to the spec and design. Map every criterion to a test or check, and prefer an automated test wherever one can do the job. In section 4.1, mark "manual only" any criterion that only a manual check covers, with why no automated test can. Mark every step that changes an org `[AUTH]`. A defect needs a test that fails before the fix.
   - Every platform behaviour the plan relies on, listed in `docs/platform-facts.md` or not, gets a test or a read-only check in plan section 3, which `/sdd-build` runs before the first deployment.
   - Manual checks are optional. Write each in section 4.9 in full, numbered and marked optional, so anyone can run it later: the criterion, the setup, the persona, the action, the expected result and the clean-up. Manual checks use the project's test personas, by persona name. A persona the story needs that doesn't exist is a step before build: `/sdd-project` creates it, as an `[AUTH]` step. Turning an existing persona on or off is this plan's own `[AUTH]` step, with its clean-up, and keeps the number active within what the Org baseline says the licences allow.
   - After any deployment that changes access (permission sets, profiles, layouts, record types, apps, tab settings, pages or sharing), add the persona check step: read-only checks by the org checker, which are required; then, optionally, a named role logs in as each persona and opens the pages the story touches.
   - Every manual or `[AUTH]` step names the role that does it. For every `[AUTH]` step, ask that role, or the person speaking for it, to agree, and record the agreement and date in plan section 5 before asking for approval. Optional manual checks and the optional persona login need no agreement: write "Not needed (optional)".
7. A departure from a standard or the design, an exception to the constitution, or system-context work gets a decision record, at `Status: Draft`, in the decisions folder `project.md` names, with the next free number. Name it in the plan. A departure from the design also needs the architect's approval of the plan.
8. If `plan.md` exists, check the spec, design and decision records first, and propose the smallest change that keeps them all consistent. Show the difference. The tech lead's yes approves the plan again. Anyone else's change goes in as unapproved changes; a change another document needs goes into that one the same way.
9. Summarise open questions, open unapproved changes, and decision records waiting for the tech lead.
10. Org check: ask the tech lead whether to run the org checker on plan section 3 now, or skip it. If they say run, run the sdd-agent-org-checker agent and wait for its report. Pass only the project key and "plan section 3 of `$0`", nothing else. Write each result next to its check in section 3, with the date: passed, conflict, or not run and why. If they skip, mark every check "not run, skipped <date>". Checks not run stay for `/sdd-build`. Handle each conflict as `docs/workflow.md` section 4 (Org checks) says: change the plan where it is wrong, with the tech lead; a conflict with the spec, the design, a decision record or the Org baseline goes to that document's owner. If the report has a block marked "for project.local.md only", write it into `project.local.md` and nowhere else.
11. Review: ask the tech lead whether to run the reviewer on this draft now, or skip it. If they say run, run the sdd-agent-reviewer agent and wait for its report. Pass only the stage (`plan`), the story (`$0`) and the path of `plan.md`, not your own view of it. Then handle its findings together with this skill's open questions, as `docs/workflow.md` section 4 (Review findings) says. If they skip, write "Review skipped, <date>" in the document's "Questions and decisions" section.
12. Ask the tech lead whether to approve the plan. Don't ask while an `[AUTH]` step lacks its role's agreement, or while an org check conflict is open.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Approved` and the approval line only after the owner's yes to that one document in this sitting: the tech lead (and the architect, if it departs from the design) for the plan, the tech lead for a decision record.
- Planning only: build nothing. Touch the org only through the sdd-agent-org-checker agent in step 10, never directly: no retrieves, validations, deployments or test runs. Org facts go in plan section 3, and `/sdd-build` checks them again before building.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. A document without an "Unapproved changes" section has none. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- Write only `plan.md`, its decision records, unapproved changes in other documents, and the org checker's usernames in `project.local.md`.
- Never commit or push unless asked.
