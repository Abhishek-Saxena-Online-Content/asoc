---
name: sdd-build
description: Build one story from its plan, deploy it to the development org once every document it relies on is Approved and a person authorises it, and write build.md, stage 6 of docs/workflow.md.
argument-hint: <STORY-KEY>
disable-model-invocation: true
---

# /sdd-build $0

Stage 6 of `docs/workflow.md`. Run by the developer, who owns `build.md`. `$0` is the story key. Its prefix is the project key.

Template: `${CLAUDE_PROJECT_DIR}/templates/sdd-build.md`.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, `CLAUDE.md`, then the project's `project.md` and `project.local.md` (workflow.md section 7). Find the story folder. If `project.md` says this story's build and test records are in its report, stop: it was built before this stage had its own document.
2. Read the documents the story relies on: its `spec.md` and `plan.md`, the requirements, the design, the story list, and every decision record they name. Stop if any is Draft, and say which. Approved or Partially approved is enough to build and validate.
3. Business-rule check: if any open unapproved change in those documents adds, changes or removes a business rule or an acceptance criterion, stop. List each one for the PO, with its document and number (workflow.md section 4).
4. If `build.md` exists and has open unapproved changes, show each to the developer with a recommendation, and let them settle them: one yes accepts every recommendation, or they go one by one.
5. Read `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, the standards for each technology in the plan, the extra standards `project.md` lists, `docs/platform-facts.md`, the Org baseline in `project.md`, and the template.
6. Branch: work on the story's branch, as `CLAUDE.md` names it, which `/sdd-spec` created. If it doesn't exist, or isn't checked out, stop and say so. Never create it or switch to it on your own.
7. Verify the org's identity as `CLAUDE.md` says, before the first org operation. Stop if it doesn't match.
8. Run the sdd-agent-org-checker agent on the org checks in plan section 3, including the Org baseline facts the story relies on and every check the plan marks "not run", and wait for its report. Pass only the project key and "plan section 3 of `$0`", nothing else. Run yourself, read-only, what it marks "not run" because it needs a retrieve, such as a metadata sample; a check that needs a validation or test run is yours too. Record every result in build.md section 1. If the report has a block marked "for project.local.md only", write it into `project.local.md` and nowhere else. If a result conflicts with the plan or the baseline, stop and report. Run the plan's platform-behaviour checks before the first deployment of the story; if one fails, stop before anything is deployed and report it, with the line in `docs/platform-facts.md` it confirms, contradicts or adds.
9. Follow the delivery steps in plan section 5, in order. For a defect or technical story, take the run in build.md section 3 first. Build exactly what plan section 2 lists, with any unapproved change the plan names, then run the local checks and the deployment validation.
10. If the plan can't be followed as written, check the other documents first, then propose the smallest change that keeps them all consistent. With the developer's agreement, add it to the plan as an unapproved change for the tech lead, and to any other document it touches, and name it in build.md section 2. Building and validation may go on. A change to a business rule or criterion stops the work that depends on it until the PO settles it.
11. Deployment gate, before every deployment: read the documents in step 2 again. Each must be Approved, with no unapproved changes. If one is not, deploy nothing: list the open items by owner (document, item number, one line on what it changes) and stop. Record the gate in build.md section 6.
12. Deploy only the components plan section 2.1 lists, with the commands in `CLAUDE.md`. Follow each job to its final result. Never retry a failed deployment automatically.
    - Persona check, after any deployment that changes access (permission sets, profiles, layouts, record types, apps, tab settings, pages or sharing): first run the sdd-agent-org-checker agent on the persona check's read-only part, passing only the project key and "the persona check in plan section 5 of `$0`, read-only part", and wait for its report: each persona's permissions, layout assignments per object and app visibility. This read-only part is required. Then ask the role the plan names once whether they want to log in as the test personas now: this login is optional and never blocks the build or its approval. If they do, they log in by Setup's Login As or their own means and open the pages the story touches. Never ask for a password. Record the read-only results in build.md section 6, and for each persona either who logged in, the pages opened and what they saw, or "Login not done (optional)". A page that fails in a login that was done stops the build there.
13. Write `build.md` from the template as you go, recording every check, job and org change with the version it used. If it holds an earlier round, this is a new round: replace each section with this round's results, and keep one line for the old round under "Earlier rounds", with its commit and job IDs.
14. When done, summarise the results, departures, unapproved changes raised and what is ready for test. Ask the developer whether to approve `build.md`.

## `[AUTH]` steps

Before each step the plan marks `[AUTH]`, and before anything else that changes an org, stop. For a deployment, pass the gate in step 11 first. Say the action, what it touches and the target org alias. Wait for the developer's yes to that step. A yes covers that step alone. Record the step, who did it and who authorised it in build.md section 7. Steps a person does by hand, such as entering credential values, are theirs to do: never ask for the values.

## Rules

- Follow `docs/workflow.md` sections 1 and 4. Write `build.md`'s body when the developer runs this skill; anyone else's changes to it go in as unapproved changes. Write `Status: Approved` and the approval line only after the developer's yes to this document in this sitting.
- In any other document, only add unapproved changes. Never edit its body, settle its items, or set its Status other than to Partially approved when adding an item.
- Build nothing beyond the plan and the unapproved changes it names. If the plan can't be followed, take step 10.
- Flows are deployed as Draft. Activation is a separate `[AUTH]` step after a debug run; record the debug run's result with the activation, or that it was not reported.
- If you learn that anyone changed the org by hand outside a plan step, record it in build.md section 7 at once, marked "Not a plan step", with who did it, and say whether it changes what was built, validated or deployed.
- Never bypass the pre-commit hook. Never change a profile, or the files `CLAUDE.md` protects, without agreement.
- Back from `/sdd-test` with a failure: start a new round (step 13), from step 1.
- Documents written before the templates may not match them. Follow what `project.md` notes about them. A story list without a Kind column means every story is a feature story. A document without an "Unapproved changes" section has none. If something a step needs is not where the template puts it, look where the document or `project.md` says it is; if it is not there either, stop and ask.
- Never commit or push unless asked.
