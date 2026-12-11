# Platform facts

Platform behaviours we learnt the hard way: each one cost a story a failed validation, a stopped build or a failed test. One line each, with the story and the date it was found. Org-specific values, such as a project's currency or time zone, go in that project's `project.md` (Org baseline), not here.

`/sdd-spec` and `/sdd-plan` read this page. A plan that relies on a platform behaviour, listed here or not, gives it a test or a read-only check that `/sdd-build` runs before the first deployment. The tech lead owns this page and approves its changes in the PR, like `project.md`; it has no Status. `/sdd-report` proposes what the story learnt, in the story's PR. A line that a later story disproves is corrected in that story's PR, with its story and date.

## Org settings

- A single-currency org has no `DefaultCurrencyIsoCode` on `Organization` and no `CurrencyType` object. Read the currency from a formatted value, such as `FORMAT()` on a currency field, or in Setup, Company Information. (WC-2, 2026-12-10)
- A single-currency org's currency locale can be changed in Setup, Company Information, without Salesforce Support. Existing amounts keep their numbers and are not converted. (WC-2, 2026-12-10)
- Path was off in a new Developer Edition org (`Settings:PathAssistant`, `pathAssistantEnabled` false). A `PathAssistant` needs Path enabled in Setup first, by hand. (WC-2, 2026-12-10)

## Access

- The Minimum Access - Salesforce profile doesn't grant Lightning Experience User. Its users can't open a Lightning app until a permission set grants it, and Apex tests don't need the permission, so they don't show the gap. (WC-2, 2026-12-11)
- A profile with no page layout for an object breaks that object's record page for its users: "One or more profiles have no page layout assigned for the 'Asset' Object." Minimum Access - Salesforce had no Account or Asset layout. (WC-2, 2026-12-11)
- Counting `ProfileLayout` rows doesn't show a profile that is missing a layout, and some rows belong to profiles a `Profile` query doesn't return. Compare object by object and profile by profile. (WC-2, 2026-12-11)
- Deploying a permission set replaces its contents: a permission added by hand in Setup and not in source is removed. (WC-2, 2026-12-11)
- A profile file holding only `layoutAssignments` deploys, and changes only those assignments. (WC-2, 2026-12-11)
- Inside a test, after `Test.calculatePermissionSetGroup`, a permission set group's aggregate permission set shows its members' user permissions. (WC-2, 2026-12-11)
- `AppDefinition` lists only the apps the querying user can open, and `describeTabs` under `System.runAs` didn't show a newly deployed app. Check app access read-only in the org, or by hand, not in Apex. (WC-1, 2026-12-08)
- An administrator with no field permission on a new field gets "No such column" for it, even in a system-mode query. Read it as a user who has access. (WC-1, 2026-12-08)
- User-mode DML on an object the user has no permission for throws `TypeException` ("DML operation DELETE not allowed on …"), not `DmlException`. On a record the user can't edit, the status code is `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`. (WC-1, 2026-12-08)
- User-mode DML that sets a field the user can't edit fails with "Operation failed due to fields being inaccessible on Sobject <object>". (WC-2, 2026-12-11)

## Files

- A user who can only read a record can attach a file to it, and unlink another user's file from it. Only deleting another user's file is refused. (WC-2, 2026-12-11)
- When a `ContentDocumentLink` trigger refuses a link, the upload fails as a whole and leaves no file. Unlinking a file fires before-delete triggers on `ContentDocumentLink`. (WC-2, 2026-12-11)
- A `ContentDocumentLink` trigger runs for files linked to or unlinked from every record in the org, not only the object it was written for. (WC-2, 2026-12-11)

## Flow

- A Flow's Start element takes no `description`: "You can't set name, label or description on FlowStart", though the Metadata API guide implies it can. Also in `docs/standards/flow.md`. (WC-1, 2026-12-08)
- `triggerOrder` belongs on the Flow, not on its Start element. (WC-2, 2026-12-11)

## Metadata

- A role's `description` is at most 80 characters (`UserRole.RollupDescription`); the guide gives no limit. Also in `docs/standards/metadata.md`. (WC-1, 2026-12-08)
- Permission set and validation rule descriptions over 255 characters fail the deployment. (WC-2, 2026-12-11)
- `CompactLayout`, `ListView` and `PathAssistant` have no `description` field at API 68.0. (WC-2, 2026-12-11)
- A related list's sort field must be one of its displayed columns: "The sort field: CreatedDate is not a displayed field in the related list". (WC-2, 2026-12-11)
- Component instances on a Lightning page need an `identifier`. The Metadata API guide's FlexiPage "New Opportunity Page" is a full record-page sample; its related lists use `force:relatedListContainer`. (WC-2, 2026-12-11)
- An auto-number format such as `{00000}` sets the minimum number of digits, not the maximum: in tests the numbers ran past five digits (`WTY-100001`). (WC-1, 2026-12-08)
- The API names of a record page's actions, such as `ViewAssetHierarchy` and `ChangeOwnerOne`, aren't in the guide. The UI API's record actions list them, in page order. (WC-2, 2026-12-10)

## Tools

- `sf project retrieve start` refuses an output directory outside the project. Retrieve check samples into `reference/samples/`, which git ignores. (WC-2, 2026-12-10)
