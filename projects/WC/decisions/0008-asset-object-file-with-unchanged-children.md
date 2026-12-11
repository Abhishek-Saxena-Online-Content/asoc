Status: Approved

# 0008: Asset's compact layout is assigned by deploying the Asset object file, which also sends Asset's other components in source unchanged

- Date: 2026-12-12
- Scope: story WC-3; written by `/sdd-plan` for `projects/WC/WC-3-eligibility/plan.md`, sections 2.1 (row 31), 2.9, 3 (check 8, B14), 5 (steps 2, 6, 7 and 9), 6 and 7, from plan question P14
- Supersedes: `projects/WC/decisions/0007-asset-compact-layout-from-object-file.md`, marked Superseded by the tech lead on 2026-12-12 (plan P14).
- Departs from: `CLAUDE.md`, Repository facts: "Never deploy a standard object as a whole, or all of `force-app`. Deploy only the components a change touches; for a new field on a standard object, deploy the field file, not the object."; and `projects/WC/project.md`, Metadata conventions: "Never deploy either as a whole"; and `projects/WC/design.md` section 2.2: "only the field file is deployed, never the whole Asset object". Unlike 0007, the deployment also sends Asset components the change doesn't touch. Because of the design departure, the architect approves the WC-3 plan as well as the tech lead.
- Constitution: no exception

## Context

0007's context still holds: criterion 43 needs an Asset compact layout, and assigning one is the `compactLayoutAssignment` element of the Asset object file (`CustomObject`). This record adds what WC-3's build round 2 found on 2026-12-12 (`projects/WC/WC-3-eligibility/build.md`, section 1, B14):

- Passing `objects/Asset/Asset.object-meta.xml` itself to `--source-dir` also sends every Asset component in source with it. Validations `0Afg800000PmxVeCAJ` and `0Afg800000PnHuACAV` both listed the Asset object Changed, `Asset_Highlights` and `Asset.Warranty_Excluded__c` Created, and the 40 other Asset field files and the `AllAssets` list view in source, each Unchanged: 72 components for the plan's 31 rows.
- 0007 allowed no Asset component except the object, the compact layout and the new field, so the build stopped before deployment and the decision came back to the tech lead (0007, Consequences).
- "Unchanged" is the Metadata API's report that the component in the deployment matches the org's. That the deployment then writes nothing to those components is not yet proved by a retrieve after a deployment.

## Options considered

1. **Assign by hand in Setup** (0007 option 1, its fallback), then record it in source without deploying it. Keeps the rule and removes the design departure, but the org's setting comes from a manual step. Rejected by the tech lead, 2026-12-12 (plan P14).
2. **Allow the Unchanged Asset components:** deploy the object file as 0007 says, and accept the other Asset components in source in the component list as long as each is Unchanged, with a retrieve before and after to show that nothing else changed. Chosen by the tech lead, 2026-12-12 (plan P14).
3. **No compact layout** (0007 option 3). Rejected, as in 0007: it changes how criterion 43 is met without the PO.

A route that sends the object file without its other components was not looked into. Option 2 uses the CLI behaviour B14 recorded; any other route would need its own proof.

## Decision

For WC-3 only, the Asset object file `objects/Asset/Asset.object-meta.xml` is deployed, once, to assign the compact layout `Asset_Highlights`. The CLI also sends the Asset components that are in source, and they are allowed when unchanged:

- Before building, `/sdd-build` retrieves Asset read-only into `reference/samples/` and compares it with source: the object file, and every field file and list view in source that the org already has. Any difference stops the build. Fields and list views that exist only in the org are ignored.
- In source, the object file's only change is `compactLayoutAssignment`, from `SYSTEM` to `Asset_Highlights`. `git diff` on `objects/Asset` shows that line, the new field file and the new compact layout, and nothing else.
- The file goes in the WC-3 deployment with `--source-dir` naming the file itself, never the `objects/Asset` folder. The validation's and the deployment's component lists must show:
  - the Asset object as Changed;
  - `Asset_Highlights` and `Asset.Warranty_Excluded__c` as Created;
  - every other Asset component as Unchanged. At the time of writing that is the 40 other field files and the `AllAssets` list view.

  Any other Asset component that is Changed, Created or Deleted stops the build, and so does any Account component.

- After the deployment, Asset is retrieved again and compared with the copy from before building. Only `compactLayoutAssignment` has changed in the object file, the field files and the list view are as they were, and the new field and compact layout match source.
- The authorisation for the deployment names the Asset object file. It says that the file changes the header of every user's pump page, and that Asset's other components in source are sent unchanged.

The rule still holds for every other change. Account is not touched. A later story that needs this again writes its own record.

## Unverified points

| Unverified point                                                                          | Checked by                                                                                                                                     |
| ----------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| The org's Asset object file, field files and list view still match source                 | Plan section 3, check 8: a fresh retrieve into `reference/samples/` and a diff, before building                                                |
| A component reported Unchanged is not written by the deployment                           | Plan step 9: a retrieve after the deployment, compared with check 8's copy (plan B14)                                                          |
| A compact layout deployed in the same deployment can be assigned by the object file in it | Validation `0Afg800000PnHuACAV` succeeded with it (`build.md`, section 5); plan step 9 confirms the assignment in the org after the deployment |

## Consequences

- The plan changes row 31's note, 2.9, check 8 and B14 in section 3, steps 2, 7 and 9, the deployment order, rollback and section 7 to name this record in place of 0007. Step 7's authorisation wording changes, so the developer agrees to it again.
- If a check before building finds a difference, or a component list shows any Asset or Account component other than those allowed above, the build stops and the tech lead decides again. Option 1 is the fallback.
- If step 9 finds that a component reported Unchanged has changed, it is recorded in `build.md` and reported to the tech lead, and the build stops before plan step 10. The copy from check 8 is what the component is deployed back to, with authorisation.
- Rollback: deploy the object file again with `compactLayoutAssignment` `SYSTEM`, the same way and with the same component-list rule, with authorisation.
- `CLAUDE.md` and `project.md` are not changed. This record is the exception, for this one change.
- What B14 found goes into `docs/platform-facts.md` through `/sdd-report`: passing a standard object's file to `--source-dir` sends its child components in source too.
- Look at this again if a later story needs another top-level Asset or Account setting. The tech lead may then prefer to change the rule in `CLAUDE.md` through a pull request.

## Approval

- Approved by: Tech lead
- Date: 2026-12-12

## Questions and decisions

- 2026-12-12, plan P14: the tech lead chose option 2.

## Unapproved changes

None.
