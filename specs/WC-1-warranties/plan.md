Status: Approved

# WC-1 plan: Warranties recorded against each pump, with valid dates

Built from `specs/WC-1-warranties/spec.md` (Approved). Every component and test here traces to that spec, and through it to `docs/design/solution-design.md`. Nothing is built, retrieved or deployed until this plan is approved.

Read for this plan: `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, `docs/standards/metadata.md`, `docs/standards/flow.md` and `docs/standards/apex.md` (for the test classes). `docs/standards/lwc.md` does not apply: WC-1 has no components.

## 1. Constitution principles this plan touches

| Principle                                   | How the plan meets it                                                                                                                                                                                                   |
| ------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Scope comes from the requirement         | Only the components in spec 1.1. The Asset layout gets the related list and nothing else. Section 8 lists the points where the spec is silent, as questions rather than additions.                                      |
| 2. Spec and plan before build               | The spec is approved; this plan waits for review. No metadata exists yet.                                                                                                                                               |
| 3. Simplest design that works               | Declarative only: object, fields, validation rule, one Flow. The only Apex is `@IsTest`.                                                                                                                                |
| 4. One owner per responsibility             | End date after start date: the validation rule. Overlap: the Flow. No Apex shares either.                                                                                                                               |
| 5. Least privilege                          | Permission sets and a group only, no profile files. No Delete, View All or Modify All. The Flow is the only system-context work: one filtered Get Records and a Custom Error, no writes, its reason in its description. |
| 6. Bulk-safe by design                      | No data element inside a loop. Bulk tests of 200 records.                                                                                                                                                               |
| 7. Nothing secret or org-specific in source | No record IDs, user names or URLs. Roles, profile and permission sets resolved by name in tests. Checked by a local search before deploy (criterion 32).                                                                |
| 8. Untrusted input stays data               | Both rules are enforced on the server (validation rule and after-save Flow), so they hold for every entry route.                                                                                                        |
| 9. Tests prove behaviour                    | Section 4 maps each criterion to a test or a named check, including negative, boundary, bulk and permission cases.                                                                                                      |
| 10. Explicit target, explicit authorisation | Every org step uses `--target-org asoc` after the identity check. Each step that changes the org is marked **[AUTH]** in section 5.                                                                                     |
| 11. Synthetic data only                     | Tests create their own synthetic records. The few records for the debug run and the manual check are synthetic and removed afterwards.                                                                                  |
| 12. Evidence over claims                    | The report keeps local checks, org test runs, validation and deployment apart, and lists what stayed unverified.                                                                                                        |

## 2. Org facts to check first (spec 4.2), read-only

These run after you approve the plan, before any metadata is written. None changes the org. No Salesforce DX MCP server is configured in this project, so they use the `sf` CLI. If any result conflicts with the plan, I stop and report before building.

### 2.0 Identity and version

1. Org identity, as CLAUDE.md requires: `sf data query --query "SELECT Id, OrganizationType, IsSandbox FROM Organization" --target-org asoc`. Expect an Id starting `00Dg800000OqfR3` and `Developer Edition`; otherwise stop all org work.
2. Org API version: `sf org display --target-org asoc`, to confirm the org serves 68.0 or later.

### 2.1 Custom Error in an after-save Flow at 68.0

- Read the Flow entry in the Metadata API Developer Guide for 68.0 and confirm that `customErrors` is a valid element in a record-triggered after-save Flow, and how its message is placed (on a field or on the record).
- `sf org list metadata --metadata-type Flow --target-org asoc` to look for a Flow in the org to use as a structural sample (2.5).
- What this does not prove: that the element blocks the save at run time. That is proved by the debug run (5, step 4) and then by the overlap tests after activation (5, step 7). If either shows that Custom Error does not stop an after-save save, I stop: the fallback would be a design change, not a build choice.

### 2.2 Existing automation that could affect tests creating pumps

`TestDataFactory` creates Accounts as well as Assets, so I check both objects. The spec names Asset only; adding Account to the check is read-only and changes no scope.

- Apex triggers: `sf data query --use-tooling-api --query "SELECT Name, TableEnumOrId, Status FROM ApexTrigger WHERE TableEnumOrId IN ('Asset','Account')" --target-org asoc`
- Validation rules: `sf data query --use-tooling-api --query "SELECT ValidationName, Active, EntityDefinition.QualifiedApiName FROM ValidationRule WHERE EntityDefinition.QualifiedApiName IN ('Asset','Account')" --target-org asoc`
- Workflow rules: `sf data query --use-tooling-api --query "SELECT Name, TableEnumOrId FROM WorkflowRule WHERE TableEnumOrId IN ('Asset','Account')" --target-org asoc`
- Flows and processes: first `sf sobject describe --sobject FlowDefinitionView --target-org asoc` to confirm field names, then a query on `FlowDefinitionView` for active record-triggered Flows and processes on Asset or Account (`ApiName`, `ProcessType`, `TriggerType`, `IsActive` and the trigger-object field the describe shows).
- Duplicate rules: `sf data query --query "SELECT DeveloperName, SobjectType, IsActive FROM DuplicateRule WHERE SobjectType IN ('Account','Asset')" --target-org asoc`
- Required fields: `sf sobject describe --sobject Asset --target-org asoc` and the same for Account, for fields that are not nillable and have no default.

Anything found shapes only what `TestDataFactory` fills in. It is not changed.

### 2.3 Roles, and other names WC-1 creates

- `sf data query --query "SELECT Name, DeveloperName, ParentRoleId FROM UserRole ORDER BY Name" --target-org asoc`. A Developer Edition has sample roles; I check that none has the developer name `Service_Head`, `Claims_Manager`, `Finance_Controller` or `Service_Agent`, or the same label. A clash stops the build: deploying would change an existing role.
- The same clash check, with `sf org list metadata --metadata-type <Type> --target-org asoc`, for `CustomObject` (`Warranty__c`), `PermissionSet` (`Claims_Base`, `Claims_Agent`), `PermissionSetGroup` (`Claims_Agent_Group`), `CustomApplication` (`Warranty_Claims`), `Flow` and `ApexClass` (`TestDataFactory` and the three test classes).
- The group the sharing rule shares from: `sf data query --query "SELECT DeveloperName, Type FROM Group WHERE Type = 'Organization'" --target-org asoc`.
- The test profile (criterion 30): `sf data query --query "SELECT Name FROM Profile WHERE Name IN ('Minimum Access - Salesforce','Standard User')" --target-org asoc`.

### 2.4 Which Asset layout and Lightning record page are in use

- Layouts: `sf org list metadata --metadata-type Layout --target-org asoc`, filtered to `Asset-`.
- Which profiles use which layout, and record types: `sf data query --use-tooling-api --query "SELECT Layout.Name, Profile.Name, RecordTypeId FROM ProfileLayout WHERE TableEnumOrId = 'Asset'" --target-org asoc` and `sf data query --query "SELECT DeveloperName FROM RecordType WHERE SobjectType = 'Asset'" --target-org asoc`.
- Lightning record pages for Asset: `sf data query --use-tooling-api --query "SELECT DeveloperName, MasterLabel, Type FROM FlexiPage WHERE EntityDefinitionId = 'Asset'" --target-org asoc`.
- Org default page: the `Asset.object-meta.xml` already in source has `View` overrides of type `Default` only, so as retrieved there is no custom org default page. That copy may be stale. If the FlexiPage query finds an Asset record page, I ask you to look in Setup, Object Manager, Asset, Lightning Record Pages, at where it is activated (org, app or profile), since that is not readable with a simple query.

Expected outcome and what follows:

- One layout in use for every profile, no custom record page: the related list goes on that layout only.
- Several layouts in use: I list them and ask which get the related list before building.
- A custom record page that uses the standard Related Lists component: the layout change is enough. One that uses single related-list components instead: I report it and ask, because changing that page is a further component.

### 2.5 Samples for metadata types new to this repository

metadata.md requires a retrieved sample before creating a type for the first time. For each new type, I list what the org has (as in 2.3) and retrieve one component into a temporary folder outside the repository (`sf project retrieve start --metadata <Type>:<Name> --output-dir <temporary folder> --target-org asoc`), so `force-app` is not touched. Types: CustomObject (a custom one, if any exists), Flow, Role, SharingRules, PermissionSet, PermissionSetGroup, CustomTab, CustomApplication, ApexClass. Where the org has no component of a type, I use the Metadata API Developer Guide for 68.0 and say so in the report.

The in-use Asset layout is the exception: it is retrieved into `force-app` (`sf project retrieve start --metadata "Layout:<name from 2.4>" --target-org asoc`) because it is the file to change. The working tree is clean apart from this plan, so the retrieve diff shows only the new layout file. I also keep an unedited copy outside the repository, for rollback.

## 3. Metadata to create, in order

API version 68.0 throughout. Paths are under `force-app/main/default/`. Every object, field, validation rule, the Flow and each Flow element has a description (criterion 27).

| #   | Component                                                                      | Path                                                                                                                                                    | Content                                                                                                                                                                                                                                                                                                                                                                                                                    | Criteria    |
| --- | ------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| 1   | Object `Warranty__c`                                                           | `objects/Warranty__c/Warranty__c.object-meta.xml`                                                                                                       | Label Warranty / Warranties. Name field: auto number `WTY-{00000}`, label Warranty Name, starting at 1. `sharingModel` Read, `externalSharingModel` Private. Grant Access Using Hierarchies on: I confirm the element against the sample and the guide; if the platform does not take it on CustomObject, I report before building. Other object settings follow the sample's defaults and are listed for you in the diff. | 1, 14, 27   |
| 2   | Field `Pump__c`                                                                | `objects/Warranty__c/fields/Pump__c.field-meta.xml`                                                                                                     | Lookup(Asset), required, `deleteConstraint` Restrict, relationship name and label Warranties. Help text from spec 1.2.                                                                                                                                                                                                                                                                                                     | 2, 6        |
| 3   | Fields `Start_Date__c`, `End_Date__c`                                          | `objects/Warranty__c/fields/…`                                                                                                                          | Date, required. Help text from spec 1.2.                                                                                                                                                                                                                                                                                                                                                                                   | 2           |
| 4   | Field `Is_Active__c`                                                           | `objects/Warranty__c/fields/Is_Active__c.field-meta.xml`                                                                                                | Formula (Checkbox) exactly as spec 1.2. Both dates are required at field level, so the formula never sees a blank.                                                                                                                                                                                                                                                                                                         | 5           |
| 5   | Validation rule `End_Date_After_Start_Date`                                    | `objects/Warranty__c/validationRules/End_Date_After_Start_Date.validationRule-meta.xml`                                                                 | `End_Date__c < Start_Date__c`; message "End date must be on or after the start date."; shown on End Date.                                                                                                                                                                                                                                                                                                                  | 3, 4        |
| 6   | Roles                                                                          | `roles/Service_Head.role-meta.xml`, `roles/Claims_Manager.role-meta.xml`, `roles/Finance_Controller.role-meta.xml`, `roles/Service_Agent.role-meta.xml` | Service Head with no parent; Claims Manager and Finance Controller under it; Service Agent under Claims Manager. The access levels a role carries for accounts, contacts, opportunities and cases are set to the lowest values the org's sharing defaults allow, shown in the diff.                                                                                                                                        | 15          |
| 7   | Sharing rule `Agents_Edit_Warranties`                                          | `sharingRules/Warranty__c.sharingRules-meta.xml`                                                                                                        | Owner-based: owned by All Internal Users, shared with Role Service Agent, access Edit (Read/Write).                                                                                                                                                                                                                                                                                                                        | 16, 17      |
| 8   | Flow `Warranty_AfterSave_Validate`                                             | `flows/Warranty_AfterSave_Validate.flow-meta.xml`                                                                                                       | See 3.1. Status Draft.                                                                                                                                                                                                                                                                                                                                                                                                     | 7 to 13, 31 |
| 9   | Tab `Warranty__c`                                                              | `tabs/Warranty__c.tab-meta.xml`                                                                                                                         | Custom object tab, a standard icon.                                                                                                                                                                                                                                                                                                                                                                                        | 24          |
| 10  | Asset layout (the one or ones found in 2.4)                                    | `layouts/Asset-<name>.layout-meta.xml`, retrieved first                                                                                                 | Add one related list, Warranties (`Warranty__c.Pump__c`), with columns Warranty Name, Start Date, End Date, Active. Nothing else in the file changes; I check the diff line by line. The Asset object file is not changed or deployed.                                                                                                                                                                                     | 25          |
| 11  | Lightning app `Warranty_Claims`                                                | `applications/Warranty_Claims.app-meta.xml`                                                                                                             | Label Warranty Claims, Lightning, standard navigation, tabs `standard-Account`, `standard-Asset`, `Warranty__c`, `standard-report`, `standard-Dashboard` (names confirmed against the sample). No utility bar, no action or profile action overrides, so no page becomes an app default.                                                                                                                                   | 23, 26      |
| 12  | Permission set `Claims_Base`                                                   | `permissionsets/Claims_Base.permissionset-meta.xml`                                                                                                     | App visible; Warranty tab visible; Read on Account, Asset and `Warranty__c`; Read (not Edit) on `Is_Active__c`. No user licence, so any user can hold it.                                                                                                                                                                                                                                                                  | 19, 22      |
| 13  | Permission set `Claims_Agent`                                                  | `permissionsets/Claims_Agent.permissionset-meta.xml`                                                                                                    | Create and Edit on `Warranty__c`. The platform requires Read whenever Edit is granted, so Read is set too. Delete, View All and Modify All off. No field permissions.                                                                                                                                                                                                                                                      | 20, 22      |
| 14  | Permission set group `Claims_Agent_Group`                                      | `permissionsetgroups/Claims_Agent_Group.permissionsetgroup-meta.xml`                                                                                    | `Claims_Base` and `Claims_Agent`.                                                                                                                                                                                                                                                                                                                                                                                          | 21          |
| 15  | `TestDataFactory`, `WarrantyTest`, `WarrantyOverlapTest`, `WarrantyAccessTest` | `classes/<Name>.cls` and `.cls-meta.xml`, generated with `sf template generate apex class`                                                              | See section 4.                                                                                                                                                                                                                                                                                                                                                                                                             | 1 to 30     |

`Claims_Base` takes Read on every new field it can: only `Is_Active__c`. Pump, Start Date and End Date are required at field level and take no field permissions (criterion 22, metadata.md). No profile file is created or changed.

metadata.md's folder table has no rows for Role, SharingRules or PermissionSetGroup. For those I follow the retrieved sample, or the Metadata API guide where there is none, and the report says which.

### 3.1 The Flow

- Record-triggered, after save, on create and update.
- Entry condition, a formula: the record is new, or Pump, Start Date or End Date changed (`ISNEW()` and `ISCHANGED()`; I confirm both are allowed in entry formulas at 68.0 before writing it). An edit that changes none of the three does not start the Flow (criterion 11).
- `Get_Overlapping_Warranty` (Get Records on `Warranty__c`): `Pump__c` equals the record's pump, `Id` not equal to the record's Id, `Start_Date__c` on or before the record's End Date, `End_Date__c` on or after the record's Start Date. First record only, Id only. This is criterion 8's inclusive overlap and criterion 11's exclusion of the record itself. Because it runs after save, it also sees warranties saved in the same operation (criterion 13).
- `Overlap_Found` (Decision): the Get Records result is not null.
- `Overlap_Error` (Custom Error): "This warranty's dates overlap another warranty for the same pump." shown on the record, since the spec names no field for it.
- Run context: system context without sharing, so the query sees every warranty for the pump (criterion 12). If the guide shows that `runInMode` applies to record-triggered Flows at 68.0, I set `SystemModeWithoutSharing`; if not, I leave it out, because that is how record-triggered Flows run anyway. Either way, the Flow description states the system context and why (design 5.5).
- No fault path: if Get Records fails, the save fails with the platform's error, which is the safe outcome for a check.
- No Assignment, Update or Create elements. The Flow only reads and refuses.

## 4. Tests and the criteria each proves

All test classes are `@IsTest`, `SeeAllData=false`, API 68.0. Data is created before `Test.startTest()`. Every assertion has a message. Negative tests use the `Assert.fail` pattern from testing.md.

### 4.1 `TestDataFactory` (criterion 28)

A small helper, no framework:

- `createAccounts(Integer n)` and `createPumps(List<Account> accounts, Integer perAccount)`, with synthetic, deterministic names and whatever else 2.2 shows Account and Asset need.
- `newWarranty(Id pumpId, Date startDate, Date endDate)` returns an unsaved record; `createWarranties(List<Warranty__c>)` inserts.
- `createUser(String roleDeveloperName, String permissionSetGroupName, List<String> permissionSetNames)`: profile "Minimum Access - Salesforce" looked up by name, falling back to "Standard User" only if it is missing (criterion 30). Role by developer name. A synthetic username built at run time on a reserved example domain. Inserts the user and its assignments inside `System.runAs` of the running user, to separate setup and data DML. Calls `Test.calculatePermissionSetGroup` before assigning a group, so the group is ready in the test.

Profile names are labels and can be translated. The org is English, so this works here; the risk is noted in 6.

Test personas: **agent** (Service Agent role, `Claims_Agent_Group`), **reader** (no role, `Claims_Base` only). Two further personas, used only to prove the sharing rule and the hierarchy: **other-role agent** (Finance Controller role with `Claims_Agent_Group`) and **manager** (Claims Manager role with `Claims_Agent_Group`). They are test fixtures only and give no persona any access in the org.

Permission tests use user-mode DML and SOQL (`AccessLevel.USER_MODE`, `WITH USER_MODE`) inside `System.runAs`, because `runAs` alone does not enforce object or field permissions (testing.md).

Assigning a permission set inside a test is test data and is rolled back. It is not an assignment in the org.

### 4.2 `WarrantyTest`: record rules (no dependency on the Flow)

| Test                              | What it does                                                                                                                                                                     | Criteria |
| --------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| `insertGivesAutoNumberName`       | Insert one warranty; Name matches `WTY-\d{5}`. Auto numbers carry on from the org's sequence in tests, so it checks the pattern, not `WTY-00001`.                                | 1        |
| `refusesMissingPumpStartOrEnd`    | Three records, each missing one field, partial-success insert. Each fails with `REQUIRED_FIELD_MISSING` naming that field; nothing is saved.                                     | 2        |
| `refusesEndBeforeStartOnCreate`   | End a day before start. `FIELD_CUSTOM_VALIDATION_EXCEPTION`, the spec's message, error field End Date.                                                                           | 3        |
| `refusesEndBeforeStartOnUpdate`   | Valid warranty, then end moved before start. Same error; stored dates unchanged.                                                                                                 | 3        |
| `acceptsEndEqualToStart`          | Start equals end; saved.                                                                                                                                                         | 4        |
| `activeFollowsToday`              | Five warranties on five pumps, dates relative to `Date.today()`: starts today, ends today, spans today, ended yesterday, starts tomorrow. Expect true, true, true, false, false. | 5        |
| `pumpWithWarrantyCannotBeDeleted` | Delete a pump with a warranty: fails with `DELETE_FAILED`, pump still there. Control: a pump without one deletes.                                                                | 6        |

### 4.3 `WarrantyOverlapTest`: the Flow (passes only once the Flow is active)

The Flow's Custom Error reaches Apex as a `DmlException`. The status code it carries is not documented in what I have read, so the tests assert the failure and the spec's message, and I record the observed status code after the first run rather than guess it.

| Test                                        | What it does                                                                                                                   | Criteria |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ | -------- |
| `refusesNewWarrantyInsideExisting`          | Existing 1 Jan to 31 Dec; new 1 Jun to 30 Jun on the same pump is refused with the message; one warranty stored.               | 7        |
| `refusesStartOnExistingEndDate`             | New starts on the existing end date: refused (touching).                                                                       | 8        |
| `refusesEndOnExistingStartDate`             | New ends on the existing start date: refused (touching, other side).                                                           | 8        |
| `acceptsStartDayAfterExistingEnds`          | New starts the day after the existing end: saved (adjacent).                                                                   | 8        |
| `allowsSameDatesOnDifferentPumps`           | Identical dates on two pumps: both saved.                                                                                      | 9        |
| `refusesDateChangeIntoOverlap`              | Two adjacent warranties; extend the first's end into the second. Refused; stored dates unchanged.                              | 10       |
| `refusesPumpChangeIntoOverlap`              | Move a warranty to a pump that has an overlapping one. Refused; pump unchanged.                                                | 10       |
| `allowsDateChangeWithoutSelfConflict`       | The only warranty on a pump has its end date extended: saved.                                                                  | 11       |
| `allowsUpdateWithoutPumpOrDateChange`       | Update a warranty with no field changes: saved, values unchanged.                                                              | 11       |
| `bulkInsertOf200WithoutOverlapsSucceeds`    | 50 pumps with 4 adjacent warranties each, one insert of 200: all saved.                                                        | 13       |
| `bulkInsertWithOverlapInsideBatchIsRefused` | 200 new warranties in one insert, two of which overlap each other on the same pump: the insert fails and no warranty is saved. | 13       |

Criterion 11's second sentence (the check does not run on an unrelated edit) can't be observed by a test without asserting an exact query count, which testing.md advises against. The test above proves no false refusal; that the Flow does not start is confirmed by its entry condition in the manual check for criterion 12 (section 5, step 8). Agreed in review (section 8, decision 2).

Criterion 12 is a manual check, as the spec says.

### 4.4 `WarrantyAccessTest`: sharing, permissions, app

| Test                                   | What it does                                                                                                                                                                                     | Criteria |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------- |
| `sharingDefaults`                      | `EntityDefinition` for `Warranty__c`: internal sharing Read, external Private.                                                                                                                   | 14       |
| `managerEditsThroughHierarchy`         | Manager (above Service Agent) edits a warranty owned by another user, user mode: saved. Without Grant Access Using Hierarchies this would fail, because the rule shares with Service Agent only. | 14, 16   |
| `roleHierarchyMatchesDesign`           | `UserRole` by developer name: parents as in design 5.2.                                                                                                                                          | 15       |
| `agentCreatesWarranty`                 | Agent inserts in user mode: saved, with a `WTY-` name.                                                                                                                                           | 1, 17    |
| `agentEditsWarrantyOwnedByAnotherUser` | Agent updates another user's warranty in user mode: saved.                                                                                                                                       | 16, 17   |
| `otherRoleCannotEditOthersWarranty`    | Other-role agent, same permission sets, updates another user's warranty: refused (insufficient access). Proves the rule is for the Service Agent role.                                           | 16       |
| `agentCannotDeleteWarranty`            | Agent deletes in user mode: refused.                                                                                                                                                             | 20       |
| `readerReadsWarrantiesIncludingActive` | Reader queries with `WITH USER_MODE`: gets another user's warranty with `Is_Active__c`. Also reads Account and Asset.                                                                            | 18, 19   |
| `readerCannotCreateOrEdit`             | Reader inserts and updates in user mode: both refused, nothing changed.                                                                                                                          | 18       |
| `baseGrantsAppTabAndRead`              | `ObjectPermissions`, `FieldPermissions`, `PermissionSetTabSetting` and `SetupEntityAccess` rows for `Claims_Base` match criterion 19 and nothing more on Warranty.                               | 19       |
| `noDeleteViewAllOrModifyAllOnWarranty` | `Claims_Agent` has Create and Edit. No permission set that is not owned by a profile has Delete, View All or Modify All on Warranty.                                                             | 20       |
| `groupContainsBaseAndAgent`            | `PermissionSetGroupComponent` for `Claims_Agent_Group`: exactly `Claims_Base` and `Claims_Agent`.                                                                                                | 21       |
| `requiredFieldsHaveNoFieldPermissions` | No `FieldPermissions` rows for Pump, Start Date or End Date.                                                                                                                                     | 22       |
| `appAndTabVisibleToReader`             | As reader, `Schema.describeTabs()` includes the Warranty Claims app with the Warranties tab. See the note below.                                                                                 | 23, 24   |
| `testUsersHaveMinimumAccessProfile`    | The personas' profile is "Minimum Access - Salesforce".                                                                                                                                          | 30       |

Before writing `baseGrantsAppTabAndRead` and `appAndTabVisibleToReader`, I confirm the field names of `PermissionSetTabSetting` and `SetupEntityAccess` with `sf sobject describe` (read-only), and how `describeTabs` behaves. If `describeTabs` lists only the tabs a user can see, the full tab list of criterion 23 is checked against the deployed app instead (retrieved read-only after deploy), and the report says so.

### 4.5 Criteria checked outside Apex tests

The spec says each criterion is checked by an automated test unless it says otherwise. These are checked another way, as agreed in review (section 8, decision 1).

| Criterion                | Check                                                                                                                                                                     |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 12                       | Manual, as the spec says (section 5, step 8).                                                                                                                             |
| 22, "no profile changes" | `git diff --stat main` shows no `profiles/` file.                                                                                                                         |
| 25                       | Manual, as the spec says (section 5, step 9).                                                                                                                             |
| 26                       | No FlexiPage in the change, and the app file has no action or profile action overrides. Checked in the diff.                                                              |
| 27                       | A local search that every object, field, validation rule, Flow and Flow element file in the change has a non-empty `<description>`.                                       |
| 29                       | This section's coverage of the cases testing.md names.                                                                                                                    |
| 31                       | The Flow file has `<status>Draft</status>`, and after deploy `FlowDefinitionView` shows it inactive.                                                                      |
| 32                       | A local search of the changed files for 15- and 18-character Salesforce ID patterns, `@` addresses other than the reserved example domain in the factory, and `https://`. |

## 5. Delivery steps

In the order of spec 4.3, with the local work before it and the manual checks after. **[AUTH]** marks a step that needs your authorisation naming the action and `asoc`. I will ask for each when we reach it; a clear yes is enough.

| Step | What                                                                                                                                                                                                                                                                                                                                                                                                                                                                            | Org effect                           | Authorisation                                               |
| ---- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------ | ----------------------------------------------------------- |
| 1    | Org checks in section 2, and the sample and layout retrieves.                                                                                                                                                                                                                                                                                                                                                                                                                   | Read-only                            | Plan approval                                               |
| 2    | Build section 3 locally. Local checks: `npm run prettier:verify`; `npm run lint` (no JavaScript in this story, so it should find nothing); `sf code-analyzer run --target <changed Apex and Flow files> --view table`; the searches for criteria 27 and 32; the diff reviews for 22 and 26.                                                                                                                                                                                     | None                                 | Plan approval                                               |
| 3    | Recommended: deployment validation of the whole change, running only the tests that don't need the Flow: `sf project deploy validate --source-dir <every path in section 3> --target-org asoc --test-level RunSpecifiedTests --tests WarrantyTest --tests WarrantyAccessTest`. Spec 4.3 rules out a validation that runs the overlap tests; this one doesn't. It persists nothing, and it catches metadata errors before anything is deployed.                                  | None persisted                       | **[AUTH]** validation in `asoc`                             |
| 4    | Spec 4.3 step 1, deploy without tests: `sf project deploy start --source-dir <every path in section 3> --target-org asoc --test-level NoTestRun`. Each path listed explicitly; never `force-app` or the Asset object. Then read the result: every expected component created or changed, nothing else. Read-only after-checks: `FlowDefinitionView` shows the Flow inactive; `PermissionSetGroup` status is Updated. If the deploy fails, I report and ask; no automatic retry. | Creates the components in section 3  | **[AUTH]** deploy to `asoc`                                 |
| 5    | Synthetic records for the debug run and the manual check: one Account; Pump 1 with warranties A (1 Jan to 31 Dec 2026) and B (1 Jun 2026 to 31 May 2027), which overlap, possible only while the Flow is inactive; Pump 2 with warranty C. Created with `sf data create record ... --target-org asoc`. IDs stay out of source and the report.                                                                                                                                   | Creates 6 records                    | **[AUTH]** data change in `asoc`                            |
| 6    | Spec 4.3 step 2, debug run of the Draft Flow, by you in Flow Builder (I can't drive Flow Builder from here). Debug as if B were created: expect the Get Records to find A, the Decision to go to Overlap Found, and the Custom Error to show the spec's message. Debug as if C were created: expect the Flow to end without the error. Debug runs of record-triggered Flows roll back. Then delete B.                                                                           | Debug: none. Deleting B: data change | **[AUTH]** deleting B in `asoc` (I can do it, or you)       |
| 7    | Spec 4.3 step 3, activation of `Warranty_AfterSave_Validate`, in Flow Builder. Then I confirm with a read-only `FlowDefinitionView` query that the version deployed in step 4 is the active one. The source stays Draft, as flow.md requires.                                                                                                                                                                                                                                   | Activates the Flow                   | **[AUTH]** activate `Warranty_AfterSave_Validate` in `asoc` |
| 8    | Spec 4.3 step 4, tests in the org: `sf apex run test --class-names WarrantyTest --class-names WarrantyOverlapTest --class-names WarrantyAccessTest --code-coverage --result-format human --wait 10 --target-org asoc`, followed to a final result. They exercise the deployed code and the active Flow. Then the manual check for criterion 12 (below).                                                                                                                         | Test data only, rolled back          | Not on CLAUDE.md's list; I will tell you before running     |
| 9    | Manual check for criterion 25 (below), using Pump 1 and Pump 2.                                                                                                                                                                                                                                                                                                                                                                                                                 | None                                 | None                                                        |
| 10   | Clean-up: delete warranties A and C, then the two pumps, then the Account (restrict delete needs that order).                                                                                                                                                                                                                                                                                                                                                                   | Deletes 5 records                    | **[AUTH]** data change in `asoc`                            |

If a test fails in step 8, I report it with its output, fix the cause locally, and ask again before any further deploy. Tests are never weakened to pass.

### 5.1 Manual check for criterion 12: the Flow sees every warranty

- Setup: step 7 done.
- Who: you, as the administrator, in Flow Builder; and me, read-only.
- Action, you: open `Warranty_AfterSave_Validate` (the active version). In Settings, Show Advanced, look at How to Run the Flow. Open the Start element and the Get Records element.
- Expected: the Flow runs in system context without sharing (or, if Flow Builder offers no such setting for record-triggered Flows, it shows none, which means system context). The Start element's condition is the formula on new or changed Pump, Start Date or End Date. Get Records filters on pump, dates and "Id not equal to the record", and nothing ties it to the running user.
- Action, me: retrieve the active Flow into a temporary folder outside the repository and compare it with the source, apart from its status; confirm the run mode and entry formula there.
- Clean-up: none.

### 5.2 Manual check for criterion 25: the Warranties related list

- Setup: steps 4 and 5 done, with warranty A on Pump 1 and C on Pump 2.
- Who: you, as the administrator, whose profile uses the layout changed in step 4 (2.4 tells us which). Checking as a non-administrator would need a user assigned `Claims_Base`, which is an authorised assignment and not part of this plan.
- Action: open Pump 1 from the Assets tab.
- Expected: a Warranties related list with one row for A, showing Warranty Name (`WTY-` followed by five digits), Start Date, End Date and Active, with Active ticked (A spans today, 8 December 2026). Clicking the name opens the warranty. On Pump 2, C appears the same way.
- If the related list is missing, I check whether a custom record page found in 2.4 is in use, and report.
- Clean-up: step 10.

## 6. Permissions, setup, rollback and what stays unverified

Required after delivery, not done by this plan, each an authorised org change: assign the Service Agent role and `Claims_Agent_Group` to agents; assign `Claims_Base` to everyone else who uses the app; assign the other roles as needed. The app is visible only through `Claims_Base`, so until assignments are made no one sees it in the App Launcher.

Deployment order: one deployment; the platform orders dependencies within it. If it refuses, I split it in the order of section 3 and ask before deploying again.

Rollback limits:

- New components can only be removed by a destructive deployment, itself an authorised step. A deleted custom object stays in the recycle bin for 15 days, and its API name is unavailable until it is purged. A role with users assigned can't be deleted.
- The Asset layout is restored by deploying the unedited copy kept in step 1.
- Deactivating the Flow stops the overlap check at once; it changes no data.

Known risks:

- Custom Error in after-save Flows is checked against documentation only until steps 6 and 8.
- The Flow's Get Records in a 200-record save relies on Flow combining the interviews' queries. The bulk test proves it or shows it doesn't; if it doesn't, the design needs to change, and I stop.
- Profile names are labels; the test profile lookup assumes an English org.
- `TODAY()` in the formula and `Date.today()` in tests follow the running user's time zone; a test run straddling midnight could fail once.
- `Claims_Base` makes only the Warranty tab visible (criterion 19). A user whose profile hides the Accounts, Assets, Reports and Dashboards tabs sees only Warranties in the app. Accepted in review; noted for when users are assigned.

## 7. What this plan does not do

Nothing from spec section 3. No assignments, no page activations, no data loads, no Asset fields, no deploy of the Asset object, no change to `sfdx-project.json`, `.forceignore`, `manifest/package.xml` or `.claude/`. No commit or push unless you ask.

## 8. Review decisions (2026-12-08)

1. **Criteria checked outside Apex tests.** Agreed: criteria 22 (the profile part), 26, 27, 31 and 32 are checked as section 4.5 describes, and the report shows each result next to the Apex test results.
2. **Criterion 11, second sentence.** Agreed: checked by inspecting the Flow's entry condition in the manual check for criterion 12 (5.1). No query-count assertion.
3. **Extra test personas.** Agreed: `managerEditsThroughHierarchy` and `otherRoleCannotEditOthersWarranty` stay, with `Claims_Agent_Group` given to a Claims Manager and a Finance Controller user inside the tests only.
4. **No Warranty page layout in the spec.** Agreed: nothing extra is built. After deploy, a read-only check confirms the platform created a Warranty layout; if it didn't, I stop and ask.
5. **Standard tabs for readers.** Agreed: no change. Recorded as a known limit in section 6.
