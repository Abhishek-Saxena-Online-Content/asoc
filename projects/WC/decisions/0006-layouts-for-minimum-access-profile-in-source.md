Status: Approved

# 0006: The app's page layouts are assigned to the Minimum Access - Salesforce profile from source, in a profile file holding only those assignments

- Date: 2026-12-11
- Scope: story WC-2; written by `/sdd-plan` for `projects/WC/WC-2-claims/plan.md`, sections 2.1 (row 25), 2.6, 2.9, 3.9, 4.8 and 5 (step 9e), from `projects/WC/WC-2-claims/build.md`, section 10, Q5
- Supersedes: `projects/WC/decisions/0005-layouts-for-minimum-access-profile.md`, marked Superseded by the tech lead on 2026-12-11 (plan P23).
- Departs from: `docs/standards/security.md`, Permissions: "Never edit profiles."; `docs/standards/metadata.md`, Access: "Never edit profiles." and Done when: "no profile files changed"; `templates/sdd-plan.md` 4.8: "No profile files changed."; and `projects/WC/design.md` section 5.4: "No profile changes".
- Constitution: exception to principle 5 ("Access is granted through permission sets, never by editing profiles"). The tech lead decided on 2026-12-11 that any profile edit falls under principle 5, even one that grants no access (plan P19, recorded in 0005). Once 0005 is superseded it is no longer in force, so this record carries the exception itself, with the same approver.

## Context

Checked on 2026-12-11, as `build.md` records:

- 0005 chose option 4: the developer assigns the layouts by hand in Setup, as plan step 9e. It rejected option 5, the same assignments in source, and said option 5 could replace option 4 later.
- The third build round stopped at step 9e. The developer won't make the assignments by hand, and asks for them to be deployed instead (`build.md` section 10, Q5). Steps 9a to 9d are done: `Claims_Base` with Lightning Experience User is deployed (job `0Afg800000PiqVxCAJ`) and checked.
- Plan 3.8 found, with Tooling `ProfileLayout`, that Minimum Access - Salesforce has the Claim Layout for `Claim__c` and the Warranty Layout for `Warranty__c`, and no layout for Asset or Account. Standard User and System Administrator use Asset Layout and Account Layout, with no record type rows (`build.md` section 1).
- The Metadata API Developer Guide, 68.0 (`reference/api_meta.txt`, Profile), searched on 2026-12-11:
  - "We designed Profile metadata deployment to overlay the existing Profile settings in a target org." A file holding only `layoutAssignments` leaves the profile's other settings as they are.
  - `ProfileLayoutAssignments` has `layout` (required) and `recordType` (optional).
  - "If you deploy a profile that doesn't exist in the target org … the resulting profile contains all permissions and settings in the standard Minimum Access - Salesforce profile." A file name that doesn't match the profile's API name creates a new profile instead of changing this one.
  - A retrieve returns a profile's settings only for the components named in the same request, "except user permissions, IP address ranges, and login hours, which are always retrieved". So a later retrieve of this profile into `force-app` would fill the file with the profile's user permissions.
- `.forceignore` doesn't exclude profiles, and `force-app/main/default/profiles/` doesn't exist yet.
- The profile's API name, which the file name must use, isn't known yet. It is read from the org before anything is written (plan 3.9).

## Options considered

1. **Keep 0005: by hand in Setup.** Still possible, and needs no new standard departure beyond 0005's. But the developer who holds step 9e declines it, and the assignment stays out of source, so every other org needs the same step by hand. Not chosen, if the tech lead approves this record. If the tech lead rejects this record, 0005 stands, and someone else in the developer's role makes step 9e by hand.
2. **The same assignments in source, in a profile file holding only `layoutAssignments`, deployed (0005's option 5).** Reviewable in the PR, repeatable in any org that receives WC-2, and rolled forward by a deployment. Against both standards' "Never edit profiles", and it puts the first profile file in source, so 4.8's check changes from "no profile file" to "only this file, with only these elements". The two risks the guide shows are controlled by checks: the API name is read from the org before the file is written, and a validation that reports the profile as created stops the build; the profile is never retrieved into `force-app`. Chosen.
3. **The assignments in source, deployed, then the file removed from source.** Gives the same org result as option 2, but leaves source without a record of what was deployed. Rejected: no gain over option 1.
4. **Put app users on another profile, or an Asset Lightning page with Dynamic Forms.** Rejected in 0005 (options 2 and 3) for the same reasons, which haven't changed.

## Decision

In WC-2, as plan step 9e, built by `/sdd-build` and deployed after authorisation naming the action and `asoc`:

- One file, `force-app/main/default/profiles/<API name>.profile-meta.xml`, where `<API name>` is the Minimum Access - Salesforce profile's name as `sf org list metadata --metadata-type Profile` lists it (plan 3.9).
- It holds four `layoutAssignments` entries and nothing else, one for each object the app opens as a record page: `Account-Account Layout`, `Asset-Asset Layout`, `Claim__c-Claim Layout` and `Warranty__c-Warranty Layout`, each with `layout` only and no `recordType`. Plan 3.8 found Account and Asset missing; `Claim__c` and `Warranty__c` are already assigned in `asoc`, so their entries change nothing there, and are written so that any other org receiving WC-2 gets all four (plan P24, tech lead). The layouts' API names are confirmed in plan 3.9. The element structure follows a sample retrieved to `reference/samples/` (plan 3.9), not `force-app`.
- No other element: no user, object, field, tab, app, class or page permission, no `custom` or `userLicense`, no login hours or IP ranges. No other profile file. Minimum Access - API Only Integrations is left alone: its users have no screens.
- Validated before it is deployed. If the validation reports the profile as created rather than changed, or lists any other component, the build stops: the name is wrong, and nothing is deployed.
- Deployed on its own, with `--source-dir` naming the one file.
- The profile is never retrieved into `force-app`, by this story or later ones, because the platform would add the profile's user permissions to the file. Samples go to `reference/samples/`.
- After the deployment, Tooling `ProfileLayout` shows the profile with a layout for each of Account, Asset, `Warranty__c` and `Claim__c`, and no other profile's assignments changed (plan 3.8, after-check).

## Unverified points

| Unverified point                                                                                                                     | Checked by                                                                                                                         |
| ------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------- |
| The profile's API name, and so the file name                                                                                         | Plan 3.9, `sf org list metadata --metadata-type Profile`, read-only, before the file is written                                    |
| That a file with only `layoutAssignments`, no `custom` element and layouts not in the same deployment is accepted                    | The validation in step 9e. A refusal stops the build and comes back to `/sdd-plan`; no element is added by guesswork               |
| That the deployment changes nothing else on the profile (the guide's overlay statement)                                              | Plan 3.9: the profile's `PermissionsLightningExperienceUser` and its other layout assignments read before and after the deployment |
| That with the layouts assigned, and Lightning Experience from `Claims_Base`, a user on the profile can open the pump and claim pages | Manual checks M1 to M8, as the test users (plan 4.9), as 0005 said                                                                 |

## Consequences

- 0005's Decision no longer applies: the tech lead marked 0005 Superseded on 2026-12-11. 0005's context, options and the tech lead's P19 answer stay as they are, and this record relies on them.
- The plan still departs from design 5.4, so the architect approves the amended plan as well as the tech lead (workflow.md section 3, stage 5). This record must be Approved by the tech lead before the plan is.
- `CLAUDE.md` asks for agreement before changing any profile. `/sdd-build` asks the developer before it writes the file, even with this record and the plan approved, and `build.md` records the answer.
- Plan 4.8 and metadata.md's "no profile files changed" are replaced for WC-2 by: `git diff --stat main` shows one `profiles/` file, this one, and its contents are the four entries above and nothing else.
- Any other org that receives WC-2 gets the assignments with the deployment, with no step by hand. That org's profile must have the same API name, and the four layouts must exist there; the deployment fails otherwise. Other orgs are outside this workflow (workflow.md section 8).
- Later stories: a story that needs a further layout on this profile adds a `layoutAssignments` entry to this file only, never another element, and its plan cites this record. Anything else on a profile, or another profile, needs its own decision record (plan P25, tech lead).
- Rollback: removing the file from source changes nothing in the org, and a standard profile can't be deleted by a destructive deployment. An assignment can only be moved to another layout, in Setup or by deploying the file with another layout. Rolling back means the pump page fails again for these users. The assignment grants no access, so there is no security reason to undo it.
- The architect is asked, when the design is next amended, to record in 5.4 that the profile's layouts are in source, citing this record (plan P20, which cites 0005 today).
- Look at this record again when release management (workflow.md section 8) decides how profiles and setup steps reach other orgs.

## Approval

- Approved by: Tech lead
- Date: 2026-12-11

## Questions and decisions

- Plan P23 (tech lead, 2026-12-11): keep 0005, or supersede it with this record? **Answer: supersede 0005 with this record.** 0005 marked Superseded.
- Plan P24 (tech lead, 2026-12-11): the two missing assignments, or all four objects? **Answer: all four**, against the recommendation of two. Applied to the Decision before approval.
- Plan P25 (tech lead, 2026-12-11): may a later story add a `layoutAssignments` entry to this file under this record? **Answer: yes**, for layout assignments on this profile only.
