# Metadata Standard

For objects, fields, validation rules, record types, list views, permission sets, roles, layouts, Lightning pages, tabs, apps and custom metadata. Read with `docs/standards/security.md` and `docs/standards/testing.md`. Flows are covered in `docs/standards/flow.md`.

## Source format: exact folders and suffixes

Folder names and suffixes are case-sensitive. A wrong case can deploy "successfully" while the file is skipped.

| Metadata               | Path under the package directory                                         |
| ---------------------- | ------------------------------------------------------------------------ |
| Custom object          | `objects/<Object>/<Object>.object-meta.xml`                              |
| Field                  | `objects/<Object>/fields/<Field>.field-meta.xml`                         |
| Validation rule        | `objects/<Object>/validationRules/<Rule>.validationRule-meta.xml`        |
| Record type            | `objects/<Object>/recordTypes/<Name>.recordType-meta.xml`                |
| List view              | `objects/<Object>/listViews/<Name>.listView-meta.xml`                    |
| Permission set         | `permissionsets/<Name>.permissionset-meta.xml`                           |
| Layout                 | `layouts/<Object>-<Layout Name>.layout-meta.xml`                         |
| Lightning page         | `flexipages/<Name>.flexipage-meta.xml`                                   |
| Custom tab             | `tabs/<Object>.tab-meta.xml`                                             |
| Lightning app          | `applications/<Name>.app-meta.xml`                                       |
| Custom metadata record | `customMetadata/<Type>.<Record>.md-meta.xml` (type name without `__mdt`) |
| Apex class             | `classes/<Name>.cls` and `classes/<Name>.cls-meta.xml`                   |

## Generating metadata

- Before creating a type for the first time, retrieve one existing component of that type and follow its structure. Never guess element names: a validation rule's API name goes in `<fullName>`, not `<name>`.
- Never invent metadata types, elements or enum values. When unsure, check a retrieved sample or the Metadata API Developer Guide.
- On macOS, a rename that changes only letter case needs a temporary name in between, because the file system ignores case.
- Ask before changing sfdx-project.json, .forceignore or manifest/package.xml. Type names in package.xml must be exact: one invalid name fails the whole retrieve.

## Objects and fields

- API names describe the value: `Failure_Date__c`, not `Field1__c`. Every object and field has a description.
- Use auto-number name fields where records have no natural name.
- For each relationship, decide and record: lookup or master-detail, required or not, and delete behaviour. Prefer restrict delete on lookups to records that must not disappear.
- Required at field level means required everywhere, including integrations and data loads. Use it only where a record is meaningless without the value; otherwise use a validation rule or the layout.
- Use a local picklist for values on one object, and a global value set when the same values serve several objects.
- In formulas, handle blanks explicitly (`BLANKVALUE`, `ISBLANK`) and keep date-only and date-time arithmetic distinct.

## Validation rules

- One rule per condition, with a message that says what to do, shown on the field to fix.
- Check the effect on data loads, integrations and existing records: a new rule fires on an old record only when it is next edited.
- If an integration needs an exemption, check a custom permission in the formula (`NOT($Permission.<Name>)`) and assign it only to the integration user.

## Access

- Never edit profiles. Grant access with focused permission sets, grouped into permission set groups for personas.
- Every new field is added to the project's base permission set in the same change. A field nobody can see is not done.
- Fields required at field level, including master-detail fields, take no field permissions. Including them fails the deploy.
- A role's `description` is at most 80 characters. The org stores it in `UserRole.RollupDescription`, and a longer one fails the deploy with "Value too long for field: RollupDescription maximum length is:80". The Metadata API guide gives no limit (found at API 68.0, WC-1).
- Read the diff of every permission set change line by line.

## Pages and apps

- Layouts decide fields and related lists; Lightning pages decide components. Set both deliberately.
- Making a Lightning page the org or app default changes every user's experience. Treat it as a high-impact change: show the exact change and get explicit authorisation.

## Custom metadata

- Custom metadata holds configuration that should change without code. It never holds secrets.
- Records are deployable metadata: keep them in source control alongside their type.

## Retrieve and deploy

- Protect local changes before retrieving. Retrieve only what the task needs, never the whole org.
- Deploy with an explicit scope (`--source-dir` or `--manifest`) and an explicit target.
- Read the deploy result, not just its status. Compare the components created and changed with what you expected. A missing component is a failure to investigate, even when the status says Succeeded.
- Verify in the org, as a non-administrator user, that the change is present and behaves as specified.

## Done when

- Every file follows the folder and suffix table and matches the structure of a retrieved sample.
- New fields are in the base permission set, and no profile files changed.
- The deploy result lists every expected component, and the in-org check as a user passed.
