# Warranty Claims (WC)

Project configuration, as `docs/workflow.md` describes. It has no Status: changes are reviewed in the pull request. Private facts are in `project.local.md` beside this file, which git ignores.

## Project

- Key: `WC`
- Name: Warranty Claims, the course app.

## Development org

- Alias `asoc`, a Developer Edition used only for this course. It is the only org this project may change. Always pass `--target-org asoc`, even though it is the default org.
- Identity, for the check in `CLAUDE.md`: OrganizationType `Developer Edition`. The expected Id is in `project.local.md`; a fresh clone has none, so ask the tech lead for it before any org work.
- The org has no source tracking. A bare retrieve or deploy fails: always pass `--metadata` or `--source-dir`, plus `--target-org asoc`.

## Metadata

- `objects/` starts with two standard objects retrieved from the org, Account and Asset. Never deploy either as a whole; for a new field on Asset, deploy the field file, not the object.
- Base permission set: `Claims_Base`. Every new field is added to it in the same change.

## Documents

| Document         | Where                                                                                              |
| ---------------- | -------------------------------------------------------------------------------------------------- |
| Requirements     | `projects/WC/requirements.md`                                                                      |
| Design           | `projects/WC/design.md`                                                                            |
| Stories          | `projects/WC/stories.md`                                                                           |
| Story folders    | `projects/WC/<KEY>-<name>/`, each with `spec.md`, `plan.md`, `build.md`, `test.md` and `report.md` |
| Decision records | `projects/WC/decisions/`                                                                           |

## Extra standards

None. The repo-wide constitution and standards apply.

## Documents written before this workflow

- The requirements list stories rather than features (section 10). They are kept as they are.
- WC-1's spec is not business-only: it names components, metadata and API names. It is kept as it is.
- WC-1 has no `build.md` or `test.md`. Its `report.md` holds its build and test records, with QA's sign-off line, because it was written before build and test had documents of their own. It is kept as it is.
