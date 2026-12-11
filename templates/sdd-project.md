# <Project name> (<KEY>)

<!--
Template for projects/<KEY>/project.md. /sdd-project writes it; /sdd-requirements runs those steps when it is missing.
A config file, so it has no Status: the tech lead approves changes in the pull request. A change made for a story goes on that story's branch and in its pull request.
Anything not decided yet stays as a placeholder in the form "TBD: <what is needed, and from whom>".
Never put an org ID, URL, user name, email address or secret here. Private facts go in project.local.md.
-->

Project configuration, as `docs/workflow.md` describes. It has no Status: changes are reviewed in the pull request. Private facts are in `project.local.md` beside this file, which git ignores.

## Project

<!-- <KEY> is the story key prefix used in the issue tracker. -->

- Key: `<KEY>`
- Name: <project name>
- Purpose: <one sentence on what the project is for>

## Development org

<!-- The one org this project's skills may change. Named by alias only. -->

- Alias: `<alias>`. Always pass `--target-org <alias>`.
- Organisation type, for the identity check in `CLAUDE.md`: <Developer Edition | Sandbox | Scratch org | TBD>. The expected Id is in `project.local.md`.
- Source tracking: <on | off>. <!-- If off: every retrieve and deploy names --metadata or --source-dir. -->
- <Any other fact about the org that changes how commands run, or "None.">

## Org baseline

<!--
The org facts every story relies on, checked once per project so stories don't find them late. /sdd-project checks each one read-only and records what it found, the date and how. A fact it can't read by query is read in Setup by a named role, and says so. If the org doesn't match what is expected, the fix is a manual [AUTH] step for the role the tech lead names, recorded here when done.
A change made to the org by hand outside a plan step, outside any story, is recorded here at once.
Usernames and IDs never go here: they are in project.local.md. Delete rows that don't apply, and add any fact the design depends on.
-->

| Fact                                   | Expected                                         | Found    | Checked: date and how             |
| -------------------------------------- | ------------------------------------------------ | -------- | --------------------------------- |
| Currency, and whether multi-currency   | <currency>                                       | <result> | <date>, <query, or Setup by role> |
| Org time zone and locale               | <time zone, locale>                              | <result> | <date>, <how>                     |
| App users' time zone and locale        | <time zone, locale>                              | <result> | <date>, <how>                     |
| Licences free, per licence type        | <enough for the personas and app users>          | <result> | <date>, <how>                     |
| App users' profile                     | <profile>, with access from permission sets only | <result> | <date>, <how>                     |
| Lightning Experience for app users     | <granted by which permission set>                | <result> | <date>, <how>                     |
| Page layouts on the app users' profile | <object: layout, for every object the app shows> | <result> | <date>, compared object by object |
| Org settings stories need              | <such as Path enabled, or "None">                | <result> | <date>, <how>                     |
| API version                            | <sourceApiVersion>                               | <result> | <date>, <how>                     |

### Test personas

<!-- Created once per project by /sdd-project, each as an [AUTH] step, and reused by every story; synthetic only. Changing one's profile, role or base access is an [AUTH] step for /sdd-project too. Turning an existing persona on or off is a story's own [AUTH] step, in its plan, with clean-up; the Active column shows the state the last story left. Note here how many personas the licences allow to be active at once. Temporary assignments a story's checks need are that story's own [AUTH] steps, cleaned up after. Usernames are in project.local.md. -->

| Persona   | Profile   | Role   | Access            | Time zone, locale | Active      | Checked |
| --------- | --------- | ------ | ----------------- | ----------------- | ----------- | ------- |
| <persona> | <profile> | <role> | <permission sets> | <tz, locale>      | <yes or no> | <date>  |

## Documents

<!-- Skills find every document through this table. Paths are from the repository root. -->

| Document         | Where                                                                                                           |
| ---------------- | --------------------------------------------------------------------------------------------------------------- |
| Requirements     | `projects/<KEY>/requirements.md`                                                                                |
| Design           | `projects/<KEY>/design.md`                                                                                      |
| Stories          | `projects/<KEY>/stories.md`                                                                                     |
| Story folders    | `projects/<KEY>/<KEY>-<n>-<short-name>/`, each with `spec.md`, `plan.md`, `build.md`, `test.md` and `report.md` |
| Decision records | `projects/<KEY>/decisions/`                                                                                     |

## Metadata conventions

<!-- Facts every plan needs. Leave a TBD until the design decides them. -->

- Base permission set: <API name | TBD>. Every new field is added to it in the same change (`docs/standards/metadata.md`).
- Standard objects kept in source: <list | none>. None is ever deployed as a whole.
- Shared test data helper: <Apex class name | none yet>.
- Naming prefix or convention, if the project uses one: <convention | none>.

## Extra standards

<!-- Only standards this project adds to the repo-wide constitution and docs/standards/. -->

None. The repo-wide constitution and standards apply.

## Teams and areas

<!-- Optional: large projects only. Delete for a single-team project. -->

| Feature area | Team   | PO     | Tech lead | Shared components it owns |
| ------------ | ------ | ------ | --------- | ------------------------- |
| <area>       | <team> | <role> | <role>    | <components or none>      |

## Notes

<!-- Documents that don't follow the templates, and why. Delete if there are none. -->
