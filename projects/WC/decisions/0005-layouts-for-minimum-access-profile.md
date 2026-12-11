Status: Superseded

# 0005: The app's page layouts are assigned to the Minimum Access - Salesforce profile, by hand in Setup

- History: superseded on 2026-12-11 (was Approved). See "Superseded" below.
- Date: 2026-12-11
- Scope: story WC-2; written by `/sdd-plan` for `projects/WC/WC-2-claims/plan.md`, sections 2.6, 2.9, 3.8 and 5 (step 9e), from `projects/WC/WC-2-claims/test.md`, section 7, F2
- Departs from: `docs/standards/security.md`, Permissions: "Never edit profiles."; `docs/standards/metadata.md`, Access: "Never edit profiles."; and `projects/WC/design.md` section 5.4: "No profile changes".
- Constitution: no exception, as proposed. Principle 5 says "Access is granted through permission sets, never by editing profiles". A page layout assignment grants no access: it chooses which arrangement of fields a user sees on records they can already open. The tech lead confirms this reading (plan P19). If the tech lead reads it as an exception to principle 5, this record serves as that exception, with the same approver. **Decided by the tech lead, 2026-12-11 (plan P19): an exception to principle 5. This record is that exception.**

## Context

Found by QA on 2026-12-11, `/sdd-test` step 10 (test.md section 4 and section 7, F2), and checked read-only the same day:

- WC-2's personas, in the plan (4.2, Q3) and in the access required after delivery (plan section 6), are users on the Minimum Access - Salesforce profile, with all their app access from the WC permission sets. `TestDataFactory` builds every test persona on that profile, as testing.md asks ("a minimal profile plus permission sets").
- As the test agent, the pump page's Details tab showed "Looks like there's a problem." and "One or more profiles have no page layout assigned for the 'Asset' Object." No File Claim or record detail was reachable.
- Tooling `ProfileLayout`: the Asset Layout is assigned to 42 of the org's 44 profiles. Not to Minimum Access - Salesforce, nor to Minimum Access - API Only Integrations. The Claim Layout is assigned to all 44, because WC-2 deployed it with its new object (build.md section 6).
- The gap predates WC-2: the Asset layout and its assignments date from WC-1. WC-1's manual checks ran as the administrator. Whether the Account and Warranty layouts are assigned to the profile was not checked; plan 3.8 checks it before anything changes.
- A layout assignment is held on the profile (Metadata API `Profile.layoutAssignments`; Setup, Page Layout Assignment). It can't be granted by a permission set. So no way of giving these users a working pump page leaves every profile untouched.
- Apex tests can't show the gap: they don't render pages (testing.md: one layer passing doesn't prove the others).

## Options considered

1. **Follow the rule as written: change no profile.** The pump page fails for every user on the profile the design's access model relies on, so criteria 1 to 3, 5, 7, 8, 12, 13 and 38 can't be met on screen. Rejected.
2. **Put app users on another profile that already has the layouts, such as Standard User.** No profile is edited, but Standard User grants broad access of its own, such as Create, Edit and Delete on Accounts, Contacts and Opportunities. Claims_Base then no longer decides what an app user can do, and the Apex tests, built on the minimal profile, no longer test the access real users have. Against principle 5's intent and testing.md. Rejected.
3. **An Asset Lightning record page with Dynamic Forms, so the pump page needs no layout.** Unverified that Asset supports Dynamic Forms in this org, and that the page then works with no layout assigned. File Claim and the Claims list are on the layout today (plan 2.6), so they would move to the page. It departs from design 7 (standard pages and layouts), and making it the org default changes every user's pump page (metadata.md, high impact). Rejected: larger, unverified, and a bigger departure than option 4.
4. **Assign the existing layouts to Minimum Access - Salesforce, by hand in Setup, as an authorised step.** One setting per object on one profile. It grants no access, it leaves source free of profile files (plan 4.8), and it is the manual Setup step the plan template names for layout assignments. It isn't in source, so every other org needs the same step, which the story's report lists. Chosen.
5. **The same assignments in source, as a profile file holding only `layoutAssignments`, deployed.** Reviewable and repeatable, but it puts a profile file in source, against both standards and plan 4.8's check, and a later retrieve of the profile could bring far more into source. Not chosen. It could replace option 4 when release management (workflow.md section 8) decides how setup steps reach other orgs.

## Decision

In WC-2, as plan step 9e, done by the developer by hand in Setup after authorisation naming the action and `asoc`:

- For the Minimum Access - Salesforce profile only, assign the Asset Layout to Asset (no record types exist on Asset).
- For each other object the Warranty Claims app opens as a record page, Account, `Warranty__c` and `Claim__c`, plan 3.8 checks the profile's assignment first. Where one is missing, it is assigned the layout the Standard User and System Administrator profiles use for that object, in the same step. The objects actually assigned are recorded in `build.md`.
- Nothing else on the profile changes: no object, field, tab, app, user or system permission, and no other profile. Minimum Access - API Only Integrations is left alone: its users have no screens.
- No profile file goes into source.
- After the step, Tooling `ProfileLayout` shows the profile with a layout for every one of the four objects (plan 3.8, after-check).

## Unverified points

| Unverified point                                                                                                                         | Checked by                                                                                       |
| ---------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| Whether the profile has layouts for Account and `Warranty__c`                                                                            | Plan 3.8, read-only, before step 9e                                                              |
| That with the layouts assigned, and Lightning Experience from `Claims_Base` (plan, F1), the test agent can open the pump and claim pages | Manual checks M1 to M8, as the test users (plan 4.9)                                             |
| That nothing else stops a Minimum Access user from using the app's pages                                                                 | The same manual checks. A further gap is reported and goes back to `/sdd-plan`, as F1 and F2 did |

## Consequences

- The WC-2 plan departs from design 5.4, so the architect approves the amended plan as well as the tech lead (workflow.md section 3, stage 5). This record must be Approved by the tech lead before the plan is.
- The architect is asked to record in the design, when it is next amended, that app users are on Minimum Access - Salesforce with the WC permission sets (5.7), that the profile needs the app's layouts (5.4, citing this record), and the org fact (12) (plan P20).
- Every org that WC-2 reaches needs step 9e, and every later object with a record page needs its layout assigned to the profile in the same way. Each later story's plan checks `ProfileLayout` for its new objects; a custom object deployed with its layout was assigned to every profile in this org (build.md section 6), so the gap is so far only on standard objects.
- The story's report lists the step under manual setup and deployment order.
- Rollback: a profile can't be left with no layout for an object in Setup, only moved to another one. Rolling back means the pump page fails again for these users. The assignment grants no access, so there is no security reason to undo it.
- If release management later moves setup steps into source, option 5 replaces this record's manual step, and this record is superseded.

## Approval

- Approved by: Tech lead
- Date: 2026-12-11

## Superseded

- Date: 2026-12-11
- Decided by: Tech lead (plan P23)
- Why: the third build round stopped at step 9e. The developer declined to make the layout assignments by hand in Setup and asked for them to be deployed (`projects/WC/WC-2-claims/build.md`, section 10, Q5). The tech lead chose this record's option 5 instead of option 4: the assignments go in source, in a profile file holding only `layoutAssignments`, for all four objects the app opens (plan P24).
- Replaced by: `projects/WC/decisions/0006-layouts-for-minimum-access-profile-in-source.md`, which also carries the exception to constitution principle 5 decided in P19.

## Questions and decisions

- Plan P19 (tech lead, 2026-12-11): is the layout assignment an exception to constitution principle 5? **Answer: yes.** Any edit to a profile falls under principle 5, even one that grants no access. This record, already Approved by the tech lead, serves as the exception, as its Constitution line provided. The decision itself is unchanged.
