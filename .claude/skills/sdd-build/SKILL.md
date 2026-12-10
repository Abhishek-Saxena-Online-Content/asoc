---
name: sdd-build
description: Build one story from its approved plan, deploy it to the development org with authorisation, and write build.md, stage 6 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-build $0

Stage 6 of `docs/workflow.md`. Run by the developer. `$0` is the story key. Its prefix is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-build.md`.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, `CLAUDE.md`, then the project's `project.md` and `project.local.md` (workflow.md section 7). Find the story folder. If `project.md` says this story's build and test records are in its report, stop: it was built before this stage had its own document.
2. Read the story's `plan.md` and `spec.md`. Stop if either is not `Status: Approved`. Read every decision record the plan names; stop if one is not Approved.
3. Read `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, the standards for each technology in the plan, the extra standards `project.md` lists, and the template.
4. Branch: work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own.
5. Verify the org's identity as `CLAUDE.md` says, before the first org operation. Stop if it doesn't match.
6. Run the org checks in plan section 3, read-only, and record them in build.md section 1. If a result conflicts with the plan, stop and report.
7. Follow the delivery steps in plan section 5, in order. For a defect or technical story, take the run in build.md section 3 first. Build exactly what plan section 2 lists, then run the local checks.
8. Deploy only the components plan section 2.1 lists, with the commands in `CLAUDE.md`. Follow each job to its final result. Never retry a failed deployment automatically.
9. Write `build.md` from the template as you go. Record every check, job and org change with the version it used.
10. When done, summarise the results, any departures, and what is ready for test.

## `[AUTH]` steps

Before each step the plan marks `[AUTH]`, and before anything else that changes an org, stop. Say the action, what it touches and the target org alias. Wait for the developer's yes to that step. A yes covers that step alone. Record the step, who did it and who authorised it in build.md section 7. Steps a person does by hand, such as entering credential values, are theirs to do: never ask for the values.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `Status: Draft` only. Write an approval line only after asking, and only when the developer says yes to this document.
- Build nothing beyond the plan. If the plan can't be followed, stop and ask. A change to the plan sends it back to Draft, and build waits for its new approval.
- Flows are deployed as Draft. Activation is a separate `[AUTH]` step after a debug run.
- Never bypass the pre-commit hook. Never change a profile, or the files `CLAUDE.md` protects, without agreement.
- Back from `/sdd-test` with a failure: fix it, update `build.md`, and set it back to Draft.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- Never commit or push unless asked.
