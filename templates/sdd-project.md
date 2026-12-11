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
