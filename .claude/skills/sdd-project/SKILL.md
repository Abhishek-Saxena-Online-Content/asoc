---
name: sdd-project
description: Create or update a project's project.md and its git-ignored local file, check the org baseline read-only, and set up the project's test personas with authorisation, stage 0 of docs/workflow.md.
argument-hint: <KEY>
disable-model-invocation: true
---

# /sdd-project $0

Stage 0 of `docs/workflow.md`. Run by the tech lead, who owns `project.md`. `$0` is the project key, the story key prefix.

Templates: `${CLAUDE_PROJECT_DIR}/templates/sdd-project.md` and `${CLAUDE_PROJECT_DIR}/templates/sdd-project.local.md`.

## Branch

If this change is made for a story and that story's branch is checked out, stay on it: every change made for a story goes in its one PR (workflow.md section 1). Otherwise this is work that isn't a story: show a branch name as `CLAUDE.md` names such work, for setting up or updating project `$0`, and if you are not already on it, create it from an up-to-date `main`. Before switching branches, check `git status`. If there are local changes, stop and ask what to do with them; never discard or stash them on your own.

## Steps

1. Stop if `$0` is missing. Read `docs/workflow.md`, `CLAUDE.md` and `docs/platform-facts.md`. The project folder is where workflow.md section 7 puts it.
2. If the project folder for `$0` exists, read its `project.md` and `project.local.md`. This run updates them, keeping what is already there unless the tech lead changes it.
3. Fill `project.md` from its template, with the tech lead. Ask for each value. Anything not yet decided becomes `TBD: <what is needed, and from whom>`.
4. Fill `project.local.md` from its template with the private facts the tech lead gives. Before writing it, confirm git ignores it (`git check-ignore`). If not, stop and report.
5. If the tech lead names an org alias, verify the org's identity as `CLAUDE.md` says before any other org operation. Its Id goes only into `project.local.md`. Write the alias and the Id before step 6, because the org checker reads them there.
6. Org baseline, read-only. Run the sdd-agent-org-checker agent and wait for its report; pass only the project key and "the Org baseline, with its test personas", nothing else. Record each fact's result, the date and how, from the report. For a fact it marks "not run" because only a retrieve can read it, retrieve it yourself, changing nothing. If the report has a block marked "for project.local.md only", write it into `project.local.md` and nowhere else. Use queries and retrieves that change nothing; `docs/platform-facts.md` says which facts can't be read the obvious way, such as the currency in a single-currency org. Compare page layout assignments object by object and profile by profile, never by counting rows. Retrieve samples only into `reference/samples/`. A fact no query can read is read in Setup by a person: ask the tech lead who, and record that role. Where the org doesn't match what is expected, don't change it: record the difference, and the manual `[AUTH]` step and the role the tech lead names to fix it.
7. Test personas. Record each persona's user from the org checker's report (profile, role, permission sets, time zone, locale, active); its username goes only in `project.local.md`. Creating a persona, or changing its profile, role or base access, is an `[AUTH]` step, below. Turning an existing persona on or off is not this skill's: it is a story's own `[AUTH]` step, in its plan. Record how many personas the licences allow to be active at once. Personas are synthetic and created once per project; stories reuse them.
8. Show the difference to the tech lead. Summarise what is still TBD, every baseline fact that doesn't match, and every persona step waiting for authorisation.

## `[AUTH]` steps

Before creating a test persona, or changing its profile, role or base access, stop. Say the action, the persona, its profile, role, access, time zone and locale, and the target org alias. Wait for the tech lead's yes to that step; a yes covers that step alone. Use synthetic names and `@example.com` addresses. Never set, ask for or record a password: a person who needs to log in as a persona uses Setup's Login As or resets it themselves. Record each step, who authorised it and the date in the Org baseline's persona table, and the username in `project.local.md`.

A change someone made to the org by hand outside any plan step, that you learn of during this run, is recorded in the Org baseline at once, with its date and who made it.

## Rules

- `project.md` has no Status and no unapproved changes. The tech lead approves its changes in the PR: the story's PR when made for a story. Never write an approval.
- Never put an org ID, URL, username, email address or secret in `project.md`. Never put a password, token or key in either file, and never ask for one.
- No org operations except the identity check, the read-only baseline checks (queries through the org checker, and retrieves into `reference/samples/`), and authorised persona steps. Change no org setting to match the baseline.
- Change no file outside the project folder, apart from samples retrieved into `reference/samples/`.
- Never commit or push unless asked.
