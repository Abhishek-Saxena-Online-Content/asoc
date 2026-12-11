Status: Superseded

# 0007: Asset's compact layout is assigned by deploying the Asset object file on its own

- Date: 2026-12-11
- Scope: story WC-3; written by `/sdd-plan` for `projects/WC/WC-3-eligibility/plan.md`, sections 2.1 (row 31), 2.9, 3 (check 8, B14), 5 (steps 1, 2, 6, 7 and 9), 6 and 7, from plan question P1
- Departs from: `CLAUDE.md`, Repository facts: "Never deploy a standard object as a whole, or all of `force-app`. Deploy only the components a change touches; for a new field on a standard object, deploy the field file, not the object."; and `projects/WC/project.md`, Metadata conventions: "Never deploy either as a whole"; and `projects/WC/design.md` section 2.2: "only the field file is deployed, never the whole Asset object". The field file is still deployed on its own; the object file is added for the compact layout. Because of the design departure, the architect approves the WC-3 plan as well as the tech lead.
- Constitution: no exception
- History: superseded on 2026-12-12 (was Approved). See "Superseded" below.

## Context

Checked on 2026-12-11, from the source in the repository and the Metadata API Developer Guide, 68.0 (`reference/api_meta.txt`):

- WC-3 spec criterion 43: "A pump's page shows Excluded from Warranty next to the pump's status, at the top of the page." Design 7.1 shows it in the page's header beside Status. On a Lightning record page the header shows the object's compact layout.
- `force-app/main/default/objects/Asset/Asset.object-meta.xml`, retrieved from the org for WC-1, has `<compactLayoutAssignment>SYSTEM</compactLayoutAssignment>`. Asset has no compact layout in source. Which fields the system default shows is not known.
- In the guide, `compactLayoutAssignment` is an element of `CustomObject`, the type the object file holds. A `CompactLayout` is its own component and can be deployed on its own; assigning it is not.
- The object file holds only Asset's top-level settings: action overrides, `compactLayoutAssignment`, `enableFeeds`, sharing models and search layouts. Fields, list views and compact layouts are separate files under `objects/Asset/`.
- The rule in `CLAUDE.md` protects the org from a stale or partial copy of a standard object overwriting its settings. The guide does not say what a deploy of only a standard object's file does to the parts not in it.

## Options considered

1. **Follow the rule: assign by hand in Setup**, then record the assignment in source without deploying it. Keeps the rule, but the org's setting comes from a manual step, and source is changed to match afterwards. Recommended in the plan; the tech lead chose option 2.
2. **Deploy the object file on its own**, after a fresh retrieve and a diff, with only `compactLayoutAssignment` changed. The change is in source, reviewed in the PR, and rolled back by a deployment. Departs from the rule. Chosen.
3. **No compact layout**: the mark only beside Status in the Details section. Keeps the rule, but the PO would have to accept that as "the top of the page". Rejected: it changes how a criterion is met without the PO.

## Decision

For WC-3 only, the Asset object file `objects/Asset/Asset.object-meta.xml` is deployed on its own, once, to assign the compact layout `Asset_Highlights`:

- Before building, `/sdd-build` retrieves the Asset object file read-only into `reference/samples/` and compares it with source. Any difference stops the build.
- In source, the only change to the file is `compactLayoutAssignment`, from `SYSTEM` to `Asset_Highlights`. `git diff` on the file shows that one line and nothing else.
- The file goes in the WC-3 deployment with `--source-dir` naming the file itself, never the `objects/Asset` folder, together with `Asset_Highlights` and the new field file. The validation's and the deployment's component lists must show the Asset object as Changed and no Asset field, list view or other Asset component except the new field and the compact layout. Anything else stops the build.
- After the deployment, the file is retrieved again and compared: only `compactLayoutAssignment` changed.
- The authorisation for the deployment names the Asset object file and says it changes the header of every user's pump page.

The rule still holds for every other change. Account is not touched. A later story that needs this again writes its own record.

## Unverified points

| Unverified point                                                                                                                  | Checked by                                                                                                  |
| --------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| The org's Asset object settings still match the file in source                                                                    | Plan section 3, check 8: a fresh retrieve into `reference/samples/` and a diff, before building             |
| Deploying only the object file changes the top-level settings it holds and leaves Asset's fields and other components as they are | Plan step 6: the validation's component list; step 9: a retrieve after the deployment and a diff (plan B14) |
| A compact layout deployed in the same deployment can be assigned by the object file in it                                         | Plan step 6: the validation succeeds                                                                        |

## Consequences

- The plan adds row 31 to the WC-3 deployment, check 8 and B14 in section 3, and the after-check in step 9. The manual Setup step is not needed.
- If the retrieve differs from source, or the validation changes any Asset component other than the three named, the build stops and the tech lead decides again. Option 1 is the fallback.
- Rollback: deploy the object file again with `compactLayoutAssignment` `SYSTEM`, the same way, with authorisation.
- `CLAUDE.md` and `project.md` are not changed. This record is the exception, for this one change.
- Look at this again if a later story needs another top-level Asset or Account setting: the tech lead may then prefer to change the rule in `CLAUDE.md` through a pull request.

## Approval

- Approved by: Tech lead
- Date: 2026-12-11

## Superseded

- Date: 2026-12-12
- Decided by: Tech lead (plan P14)
- Why: WC-3's build round 2 found that passing the Asset object file to `--source-dir` also sends the 40 other Asset field files and the `AllAssets` list view in source, each reported Unchanged (`projects/WC/WC-3-eligibility/build.md`, section 1, B14). This record allows no Asset component but the object, the compact layout and the new field, so the build stopped before deployment. The tech lead chose to allow the Unchanged components, with Asset retrieved and compared before building and after deploying, instead of this record's fallback, option 1.
- Replaced by: `projects/WC/decisions/0008-asset-object-file-with-unchanged-children.md`.

## Questions and decisions

- 2026-12-11, plan P1: the tech lead chose option 2.

## Unapproved changes

None.
