Status: Partially approved

Approved: Tech lead, 2026-12-11

Approved: Architect, 2026-12-11 (the plan departs from design 2.2, P1 and decision record 0007)

# WC-3 plan: Ineligible claims rejected automatically with a reason

Built from `projects/WC/WC-3-eligibility/spec.md` (Partially approved: approved by the PO, 2026-12-11, with U1 open, which this plan proposes for spec Q13). Every component and test here traces to that spec, and through it to `projects/WC/design.md` (Approved, Architect, 2026-12-11): sections 2.2, 2.3, 2.4, 4.1, 4.2, 4.3, 5.4, 5.5, 7.1 and 7.3. It departs from the design in one point: design 2.2 says the new Asset field is deployed "never the whole Asset object", and this plan deploys the Asset object file on its own, once, to assign the Asset compact layout (P1). Decision record `projects/WC/decisions/0007-asset-compact-layout-from-object-file.md` (Approved by the tech lead, 2026-12-11) records it, departing from `CLAUDE.md` and `project.md` as well. So the architect approves this plan as well as the tech lead (`docs/workflow.md` sections 3 and 4). Where the plan relies on an unapproved change, it says "spec U1".

Read for this plan: `docs/constitution.md`, `docs/standards/security.md`, `docs/standards/testing.md`, `docs/standards/metadata.md` (fields, validation rules, permission sets, layouts, compact layout), `docs/standards/flow.md` (two record-triggered Flows), and `docs/standards/apex.md` (test classes and the shared test helper only: the story adds no trigger or Apex class). `docs/standards/lwc.md` does not apply: no components (design 1, 7). `project.md` lists no extra standards. Also read: `docs/platform-facts.md`, the Org baseline and test personas in `project.md`, `projects/WC/stories.md` (the WC-3 row), and the existing source and tests the story changes.

Paths below are under `force-app/main/default/`. API version 68.0 throughout. Nothing is built until this plan is Approved or Partially approved, and nothing is deployed until every document it relies on is Approved (`docs/workflow.md` section 4).

## 1. Constitution principles

| Principle                                   | How the plan meets it                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 1. Scope comes from the requirement         | Only the WC-3 row of `stories.md`, the spec's criteria and the design sections above. Each component in 2.1 names its criteria. Two additions not named in the row, the compact layout `Asset_Highlights` and the warranty fields' help text, come from spec criterion 43 and design 2.3 (P1, P4). The pump's name stays editable for claims managers only if the PO accepts spec U1 (P3); otherwise the build stops. Nothing from the spec's section 4 is built.                                            |
| 2. Spec and plan before build               | The spec is Partially approved (U1 open) and this plan is Approved. `/sdd-build` starts only after the PO settles spec U1, because it changes rule 7 and criterion 39 (`docs/workflow.md` section 4, gates). Deployment waits until every document the story relies on is Approved, with no unapproved changes.                                                                                                                                                                                              |
| 3. Simplest design that works               | Declarative only: three fields, four validation rules, a custom permission, a permission set and group, one new before-save Flow, one changed after-save Flow, two layouts and a compact layout. No Apex class or trigger. The shared test helper gains one method.                                                                                                                                                                                                                                          |
| 4. One owner per responsibility             | Eligibility: `Claim_BeforeSave_AutoReject` alone. The claim's warranty: still `Claim_BeforeSave_SetWarranty` alone, which runs first (trigger order 10, then 20). Draft on create: the picklist default, guarded by `Status_New_Claim_Is_Draft`. Who corrects a warranty: the three validation rules with `Correct_Warranty_Details`. Overlaps and the pump change on a warranty with claims: `Warranty_AfterSave_Validate` alone. Who changes the exclusion mark: field-level security in `Claims_Manager`. |
| 5. Least privilege                          | Permission sets and a group only; no profile file changes. `Claims_Manager` grants Edit on Asset and Warranty, Edit on one field, and one custom permission; no Claim access, no Delete, View All or Modify All. The two system-context Flows are narrow: AutoReject reads one pump and one warranty and writes three fields on the claim being saved; Validate reads one claim Id. Their reason is in their descriptions (design 5.5). Agents and the service head gain only Read on the new fields.        |
| 6. Bulk-safe by design                      | Both Flows have no data operation in a loop; Get Records in record-triggered Flows are bulkified by the platform. Bulk tests: 200 claims (criterion 23) and 200 warranty pump changes (criterion 38).                                                                                                                                                                                                                                                                                                        |
| 7. Nothing secret or org-specific in source | No IDs, user names or URLs. Tests resolve roles, profiles, permission sets and groups by name. Checked by a local search (4.8).                                                                                                                                                                                                                                                                                                                                                                              |
| 8. Untrusted input stays data               | Every rule holds on the server for every route: field-level security, object permissions, validation rules and the Flows. Hidden buttons and read-only layout items are usability only.                                                                                                                                                                                                                                                                                                                      |
| 9. Tests prove behaviour                    | Section 4 maps all 47 criteria. Positive, negative, boundary (last day, first day, day after), bulk, no-op and permission cases in user mode. Seven existing test classes change because WC-3 changes the behaviour they assert; 4.3 says why each change keeps its meaning.                                                                                                                                                                                                                                 |
| 10. Explicit target, explicit authorisation | Every org step uses `--target-org asoc` after the identity check. Each org change is an [AUTH] step in section 5, naming its role.                                                                                                                                                                                                                                                                                                                                                                           |
| 11. Synthetic data only                     | Tests create their own synthetic data. Records for the debug runs and manual checks are synthetic and deleted afterwards.                                                                                                                                                                                                                                                                                                                                                                                    |
| 12. Evidence over claims                    | Platform behaviours are proved before the first deployment (section 3). `build.md` keeps local checks, validations and deployment apart; `test.md` keeps the org test runs. Section 6 lists what stays unverified.                                                                                                                                                                                                                                                                                           |

## 2. What is built

### 2.1 Components, in build order

| #   | Component                                    | Type               | Path                                                                                             | New or changed       | Design ref | Criteria         |
| --- | -------------------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------ | -------------------- | ---------- | ---------------- |
| 1   | `Asset.Warranty_Excluded__c`                 | CustomField        | `objects/Asset/fields/Warranty_Excluded__c.field-meta.xml`                                       | New                  | 2.2        | 1–5, 43          |
| 2   | `Claim__c.Rejection_Reason__c`               | CustomField        | `objects/Claim__c/fields/Rejection_Reason__c.field-meta.xml`                                     | New                  | 2.4        | 6–15, 22, 44     |
| 3   | `Claim__c.Auto_Rejected__c`                  | CustomField        | `objects/Claim__c/fields/Auto_Rejected__c.field-meta.xml`                                        | New                  | 2.4, 4.2   | 6–15, 22, 26, 44 |
| 4   | `Warranty__c.Pump__c`                        | CustomField        | `objects/Warranty__c/fields/Pump__c.field-meta.xml`                                              | Changed: help        | 2.3        | 28 (P4)          |
| 5   | `Warranty__c.Start_Date__c`                  | CustomField        | `objects/Warranty__c/fields/Start_Date__c.field-meta.xml`                                        | Changed: help        | 2.3        | 29 (P4)          |
| 6   | `Warranty__c.End_Date__c`                    | CustomField        | `objects/Warranty__c/fields/End_Date__c.field-meta.xml`                                          | Changed: help        | 2.3        | 30 (P4)          |
| 7   | `Correct_Warranty_Details`                   | CustomPermission   | `customPermissions/Correct_Warranty_Details.customPermission-meta.xml`                           | New                  | 5.4        | 28–31, 34        |
| 8   | `Pump_Fixed`                                 | ValidationRule     | `objects/Warranty__c/validationRules/Pump_Fixed.validationRule-meta.xml`                         | New                  | 2.3        | 28, 34           |
| 9   | `Start_Date_Fixed`                           | ValidationRule     | `objects/Warranty__c/validationRules/Start_Date_Fixed.validationRule-meta.xml`                   | New                  | 2.3        | 29, 31           |
| 10  | `End_Date_Changes_Only_By_Extension`         | ValidationRule     | `objects/Warranty__c/validationRules/End_Date_Changes_Only_By_Extension.validationRule-meta.xml` | New                  | 2.3        | 30, 31           |
| 11  | `Status_New_Claim_Is_Draft`                  | ValidationRule     | `objects/Claim__c/validationRules/Status_New_Claim_Is_Draft.validationRule-meta.xml`             | New                  | 4.2        | 24–26            |
| 12  | `Claims_Base`                                | PermissionSet      | `permissionsets/Claims_Base.permissionset-meta.xml`                                              | Changed              | 5.4        | 5, 22, 41, 44    |
| 13  | `Claims_Manager`                             | PermissionSet      | `permissionsets/Claims_Manager.permissionset-meta.xml`                                           | New                  | 5.4        | 1, 2, 31–36, 39  |
| 14  | `Claims_Manager_Group`                       | PermissionSetGroup | `permissionsetgroups/Claims_Manager_Group.permissionsetgroup-meta.xml`                           | New                  | 5.4        | 39               |
| 15  | `Claim_BeforeSave_AutoReject`                | Flow               | `flows/Claim_BeforeSave_AutoReject.flow-meta.xml`                                                | New                  | 4.1, 4.3   | 6–20, 23, 47     |
| 16  | `Warranty_AfterSave_Validate`                | Flow               | `flows/Warranty_AfterSave_Validate.flow-meta.xml`                                                | Changed              | 4.1, 4.3   | 33, 35, 36, 38   |
| 17  | Asset Layout                                 | Layout             | `layouts/Asset-Asset Layout.layout-meta.xml`                                                     | Changed              | 7.1        | 1, 5, 43         |
| 18  | Claim Layout                                 | Layout             | `layouts/Claim__c-Claim Layout.layout-meta.xml`                                                  | Changed              | 7.3        | 15, 44           |
| 19  | `Asset_Highlights`                           | CompactLayout      | `objects/Asset/compactLayouts/Asset_Highlights.compactLayout-meta.xml`                           | New                  | 7.1        | 43 (P1)          |
| 20  | `TestDataFactory`                            | Apex class (test)  | `classes/TestDataFactory.cls`                                                                    | Changed              | 4.5        | Test data        |
| 21  | `PumpExclusionTest`                          | Apex class (test)  | `classes/PumpExclusionTest.cls` and `-meta.xml`                                                  | New                  | -          | 1–5, 39, 41      |
| 22  | `ClaimAutoRejectTest`                        | Apex class (test)  | `classes/ClaimAutoRejectTest.cls` and `-meta.xml`                                                | New                  | -          | 6–26, 42, 47     |
| 23  | `WarrantyCorrectionTest`                     | Apex class (test)  | `classes/WarrantyCorrectionTest.cls` and `-meta.xml`                                             | New                  | -          | 27–38, 40        |
| 24  | `WarrantyTest`                               | Apex class (test)  | `classes/WarrantyTest.cls`                                                                       | Changed              | -          | WC-1; 32         |
| 25  | `WarrantyOverlapTest`                        | Apex class (test)  | `classes/WarrantyOverlapTest.cls`                                                                | Changed              | -          | WC-1; 33         |
| 26  | `WarrantyAccessTest`                         | Apex class (test)  | `classes/WarrantyAccessTest.cls`                                                                 | Changed              | -          | WC-1; 30, 31, 40 |
| 27  | `ClaimTest`                                  | Apex class (test)  | `classes/ClaimTest.cls`                                                                          | Changed              | -          | WC-2             |
| 28  | `ClaimAccessTest`                            | Apex class (test)  | `classes/ClaimAccessTest.cls`                                                                    | Changed              | -          | WC-2; 22, 41, 42 |
| 29  | `ClaimFileRulesTest`                         | Apex class (test)  | `classes/ClaimFileRulesTest.cls`                                                                 | Changed              | -          | WC-2             |
| 30  | `ClaimWarrantyTest`                          | Apex class (test)  | `classes/ClaimWarrantyTest.cls`                                                                  | Changed              | -          | WC-2; 23         |
| 31  | Asset object, `compactLayoutAssignment` only | CustomObject       | `objects/Asset/Asset.object-meta.xml`                                                            | Changed: one element | 7.1; 0007  | 43 (P1)          |

Row 31 changes only `compactLayoutAssignment`, from `SYSTEM` to `Asset_Highlights`, and is deployed as that one file, never the `objects/Asset` folder (decision record 0007). Rows 1 and 19 are deployed as their own files.

### 2.2 Objects and fields

Every new field and rule has a description; help text is exactly as below.

**`Asset.Warranty_Excluded__c`**: Checkbox, `defaultValue` false. Label "Excluded from Warranty". Help text: "Tick if this pump is excluded from warranty cover, for example because it was installed without approval. Claims for it are rejected automatically." (spec 3.7). Description: marks a pump whose claims are rejected automatically (WC-3 rule 1a); only claims managers change it, through `Claims_Manager`; no reason is recorded (OQ-4). Existing pumps read as not ticked (criterion 3). Deployed as the field file only, never the Asset object.

**`Claim__c.Rejection_Reason__c`**: Text Area (255) (`TextArea`). Label "Rejection Reason". Help text: "Why the claim was rejected. Filled in automatically for ineligible claims; the approver enters it when rejecting." Description: set by `Claim_BeforeSave_AutoReject`; from WC-4 also by the approver; read-only to every permission set in WC-3.

**`Claim__c.Auto_Rejected__c`**: Checkbox, `defaultValue` false. Label "Auto Rejected". Help text: "Ticked when the claim was rejected automatically because it wasn't eligible." Description: ticked only by `Claim_BeforeSave_AutoReject`; `Status_New_Claim_Is_Draft` and, from WC-4, `Status_Reject_Only_By_Process` let a claim reach Rejected outside the approval process only when it is ticked (OQ-27). No permission set grants Edit.

**Warranty help text (P4)**, from design 2.3; labels and every other attribute unchanged:

- Pump: "The pump this warranty covers. Fixed once the warranty is created; ask a claims manager to correct a mistake."
- Start Date: "First day of cover. Fixed once the warranty is created; ask a claims manager to correct a mistake."
- End Date: "Last day of cover. A pump that fails after this date is not covered. Changes only when an extension is accepted; ask a claims manager to correct a mistake."

**Validation rules on `Warranty__c`**, each active, message on the field it names (spec 3.7). `ISCHANGED` is false on create, so agents enter all three freely (criterion 27).

| Rule                                 | Condition                                                                  | Error field     | Message                                                                                             |
| ------------------------------------ | -------------------------------------------------------------------------- | --------------- | --------------------------------------------------------------------------------------------------- |
| `Pump_Fixed`                         | `AND(ISCHANGED(Pump__c), NOT($Permission.Correct_Warranty_Details))`       | `Pump__c`       | Only a claims manager can change the pump, to correct a mistake.                                    |
| `Start_Date_Fixed`                   | `AND(ISCHANGED(Start_Date__c), NOT($Permission.Correct_Warranty_Details))` | `Start_Date__c` | Only a claims manager can change the start date, to correct a mistake.                              |
| `End_Date_Changes_Only_By_Extension` | `AND(ISCHANGED(End_Date__c), NOT($Permission.Correct_Warranty_Details))`   | `End_Date__c`   | The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake. |

`End_Date_Changes_Only_By_Extension` has no `Extended_Months__c` condition: WC-8 adds it with the field (stories.md). Its description says so. `End_Date_After_Start_Date` is unchanged and still checks a correction (criterion 32).

**Validation rule on `Claim__c`**: `Status_New_Claim_Is_Draft`, condition `AND(ISNEW(), NOT(ISPICKVAL(Status__c, "Draft")), NOT(AND(ISPICKVAL(Status__c, "Rejected"), Auto_Rejected__c)))`, error field `Status__c`, message "A new claim starts as Draft." It runs after the before-save Flows, so a claim the Flow rejects on create passes (section 3, B5).

### 2.3 Automation

Owners: as section 1, principle 4. No Apex trigger or class. Both Flows are deployed with `<status>Draft</status>`; activation is step 8, [AUTH], after a debug run (flow.md). In the proof validation (step 4, P2) they are Active in the check-only candidate only.

**`Claim_BeforeSave_AutoReject`** (new). Record-triggered on `Claim__c`, before save (`RecordBeforeSave`), `CreateAndUpdate`, `triggerOrder` 20 on the Flow, not the Start element (platform-facts). Run context: system, the default for record-triggered Flows (design 5.5). Entry formula, as design 4.3:

`AND(ISPICKVAL({!$Record.Status__c}, "Draft"), OR(ISNEW(), ISCHANGED({!$Record.Pump__c}), ISCHANGED({!$Record.Warranty__c}), ISCHANGED({!$Record.Failure_Date__c})))`

So it runs on a Draft claim's first save and when its pump or failure date (and so its warranty) changes, and never on a claim already rejected (rule 2, criteria 18, 19, 36; spec Q3).

Elements, in order:

1. Get Records `Get_Pump`: Asset where `Id` = `$Record.Pump__c`; first record only; fields `Id`, `Warranty_Excluded__c`. Pump is required, so it exists.
2. Decision `Pump_Excluded`: `Get_Pump.Warranty_Excluded__c` equals true → Assignment `Reject_Excluded`.
3. Decision `Has_Warranty`: `$Record.Warranty__c` is null → Assignment `Reject_No_Warranty`. The warranty is the one `Claim_BeforeSave_SetWarranty` set at order 10 in the same save (section 3, B4).
4. Get Records `Get_Warranty`: `Warranty__c` where `Id` = `$Record.Warranty__c`; first record only; fields `Id`, `End_Date__c`.
5. Decision `Failed_After_End`: `$Record.Failure_Date__c` greater than `Get_Warranty.End_Date__c` → Assignment `Reject_After_End`. A failure on the end date is covered (rule 3, criterion 11). Otherwise the Flow ends: the claim stays Draft, reason empty, mark not ticked (criterion 6).

Each Reject assignment sets `$Record.Status__c` = `Rejected`, `$Record.Auto_Rejected__c` = true, and `$Record.Rejection_Reason__c` to its text constant: "The pump is excluded from warranty.", "The claim has no warranty." or "The pump failed after its warranty ended." The order of the decisions gives only the first reason (rule 1, criteria 13, 14). No Update Records: a before-save Flow assigns to `$Record`.

Faults: no fault paths. A failed query fails the save, which is right: an ineligible claim must not be saved as Draft. Every element and the Flow have descriptions; Start has none (flow.md).

**`Warranty_AfterSave_Validate`** (changed). Start, entry formula, overlap path and message unchanged. Added after `Overlap_Found`'s "No Overlap" outcome:

1. Decision `Pump_Changed_On_Update`: `$Record__Prior.Id` is null false AND `$Record.Pump__c` not equal to `$Record__Prior.Pump__c`. False on create, and on a date-only change (criterion 36). This uses `$Record__Prior` rather than `ISCHANGED`, so its meaning on create is not in doubt.
2. Get Records `Get_Claim_On_Warranty`: `Claim__c` where `Warranty__c` = `$Record.Id`; first record only; field `Id`. System context sees every claim, whoever owns it and whatever its status (rule 10, criterion 35).
3. Decision `Claim_Found` → Custom Error `Has_Claims_Error`: not a field error, message "This warranty already has claims, so its pump can't be changed. Record a new warranty for the right pump." (top of the page, spec 3.7).

The Flow's description gains the claims check (WC-3). The overlap check stays first, as design 4.3 orders them. Deployed as a new Draft version; the WC-1 version stays active until step 8.

### 2.4 Lightning Web Components

None: the story has no components (design 1, 7).

### 2.5 Integration

None: the story calls no other system.

### 2.6 Access

No profile files change. Assigning the new group to a persona is `/sdd-project`'s step (4.2, step 10).

| Permission set or group                                 | Change                                                                                                                                                                                                                                                                                                                                                                                              | Criteria        |
| ------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- |
| `Claims_Base`                                           | Add Read, not Edit, on `Asset.Warranty_Excluded__c`, `Claim__c.Rejection_Reason__c` and `Claim__c.Auto_Rejected__c` (metadata.md: every new field in the base set). Description updated to name them.                                                                                                                                                                                               | 5, 22, 41, 44   |
| `Claims_Manager` (new)                                  | Object: Asset Read and Edit; `Warranty__c` Read and Edit; no Create or Delete, no View All or Modify All. Field: Edit on `Asset.Warranty_Excluded__c`. Custom permission `Correct_Warranty_Details`. Nothing on Claim: managers can't file or change claims until WC-4 (criterion 39). Description names what it grants, what WC-4 and WC-7 add, and that it goes only into `Claims_Manager_Group`. | 1, 2, 31–36, 39 |
| `Claims_Manager_Group` (new)                            | `Claims_Base` and `Claims_Manager`. Description: claims manager persona; assign with the Claims Manager role. Managers don't file claims or sell extensions (OQ-25).                                                                                                                                                                                                                                | 39              |
| `Claims_Agent`, `Claims_Agent_Group`, `Claims_Reassign` | Unchanged. Agents keep Edit on Warranty; the validation rules, not permissions, stop them changing pump and dates (design 2.3; criterion 40).                                                                                                                                                                                                                                                       | 40              |

How each criterion's access holds:

- **Exclusion mark (rule 7):** only `Claims_Manager` grants Edit on the field and on Asset. Agents and the service head have Read on Asset, no Edit (criterion 5). Asset sharing is Controlled by Parent and Account is Public Read/Write, so a manager can edit every pump (B7).
- **Other pump details (criterion 39, spec Q2, Q13):** a field the manager can't edit stays read-only only if it is permissionable and no permission set or profile the manager holds grants Edit on it. `Claims_Manager` grants Edit on no other Asset field. Name is required on Asset and takes no field permissions, so any user with Edit on Asset can change it: the PO decides through spec U1 (P3). Section 3 lists every Asset field the platform lets an Asset editor change; any other besides Name stops the build for the PO.
- **Warranties (rule 8, criteria 31–37):** managers get Read/Write on every warranty through the role hierarchy, which passes up the access the sharing rule `Agents_Edit_Warranties` gives the Service Agent role (design 5.4), plus object Edit from `Claims_Manager`. Proved in section 3 (B3). The service head holds `Claims_Base` only: no object Edit (criterion 37).
- **Rejection reason and mark (criterion 22):** read-only in every permission set; only the system-context Flow writes them.
- **Status (rule 5, criterion 21):** no permission set grants Edit on `Status__c` in WC-3, and managers and the service head have no Edit on Claim. Administrators still can (spec section 4).
- **Claim visibility (criterion 42):** sharing is unchanged.

System-context work: the two Flows, as design 5.5 records ("Flow descriptions"); no decision record is needed for them.

### 2.7 Reports and dashboards

None: the story adds no reports.

### 2.8 Data load

None: the story loads no data. Records for the debug run and manual checks are in section 5.

### 2.9 Configuration and manual setup

- **Asset compact layout (P1, 0007).** `Asset_Highlights` (row 19): fields Name, `AccountId`, `SerialNumber`, `Status`, `Warranty_Excluded__c`, in that order, so the mark sits next to the status at the top of the pump's page (criterion 43; design 7.1). Structure from `Claim_Highlights` (no `description` element at 68.0, platform-facts). It is assigned in source: row 31 changes `compactLayoutAssignment` in the Asset object file, which is deployed on its own in step 7 (decision record 0007). Before building, the org's object file is retrieved and compared (section 3, check 8); after deploying, again (step 9). It changes the header of every user's pump page, so step 7's authorisation names it.
- **Flow activation (step 8):** both Flows, after their debug runs. Source stays Draft.
- **Asset Layout field placement:** `Warranty_Excluded__c` right after `Status` in the first column of "Asset Information", behaviour Edit. Field-level security makes it read-only for everyone but managers. No other change to the layout.
- **Claim Layout:** `Rejection_Reason__c` and `Auto_Rejected__c` added, Readonly, to the "Failure" section after `Failure_Description__c` (criterion 44). The record page's detail panel shows the layout, so `Claim_Record_Page` doesn't change.

### 2.10 Overlap with other stories

None open. WC-3b (depends on WC-3) will add `ClaimTrigger` on Claim and a field on Warranty; WC-4 adds to `Claims_Manager`, which this story creates. Neither is started.

## 3. Org facts to check first

Read-only, by `/sdd-build`, before anything is built (step 1). A result that conflicts with this plan stops the build, and the plan is reviewed again.

1. **Identity:** the `CLAUDE.md` query against `project.md` (Developer Edition) and `project.local.md` (the Id).
2. **API version:** `sf org display --target-org asoc` shows 68.0; every element used (Custom Error in after-save Flows, `$Record__Prior`, `triggerOrder`) exists at 68.0 in `reference/api_meta.txt`.
3. **Existing automation** on Asset, `Claim__c` and `Warranty__c`: Tooling `ValidationRule` and `ApexTrigger` by object, and `FlowDefinitionView` for record-triggered Flows on the three objects. Expected: only what is in source; `Claim_BeforeSave_SetWarranty` and `Warranty_AfterSave_Validate` active, at the versions WC-2 and WC-1 deployed. Anything else on Asset is reported before managers are given Edit on it.
4. **Name clashes** (`sf org list metadata`, and Tooling where needed): the three fields, four validation rules, `Correct_Warranty_Details`, `Claims_Manager` (PermissionSet; the role of the same name is another type), `Claims_Manager_Group`, `Claim_BeforeSave_AutoReject`, `Asset_Highlights`, and the three new test classes.
5. **Samples:** every type is in the repository already (`Claim_Highlights`, `Claims_Agent_Group`, `Reassign_Claims`, the Flows, validation rules, layouts). A Checkbox field and a `TextArea` field have no sample in source: their elements come from the Metadata API guide, and `build.md` says so.
6. **Org baseline** (`project.md`), still as recorded: currency INR, time zone Asia/Kolkata, the three personas inactive with their profile, role and access, at most three Salesforce licences free for personas, the Asset Layout assigned to Minimum Access - Salesforce, `Claims_Base` granting Lightning Experience.
7. **Asset field access (criterion 39, spec Q2, Q13):**
   - `EntityParticle` for Asset where `IsPermissionable` = false and `IsUpdatable` = true: the fields anyone with Edit on Asset can change. Expected: Name (spec U1) and OwnerId (B15). Any other field found stops the build, and goes to the PO as a new unapproved change in the spec.
   - `FieldPermissions` on Asset fields for the Minimum Access - Salesforce profile's permission set, `Claims_Base` and `Claims_Agent`: none with `PermissionsEdit` true. One found stops the build: managers could change that detail.
8. **Asset page and object file (0007):** `ProfileLayout` for Asset, profile by profile (platform-facts), shows which profiles use Asset Layout, so the change in row 17 reaches whom it should. The Asset object file is retrieved read-only into `reference/samples/` and compared with `objects/Asset/Asset.object-meta.xml` in source: any difference stops the build (0007). Its `compactLayoutAssignment` is expected to be `SYSTEM`.
9. **Data in the org:** counts of `Claim__c` by status, `Warranty__c` and Asset. The new rules apply to existing records only when they are next saved (metadata.md); `build.md` records the counts.

Platform behaviours this plan relies on. Each gets a test run before the first deployment, in the proof validation (step 4), or a read-only check in step 1. A failure stops the build before anything is deployed.

| #   | Behaviour                                                                                                                                                            | In `docs/platform-facts.md`                  | Test or read-only check                                                                                                                                                         | Result needed                                                         |
| --- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| B1  | The Status default, Draft, is applied before before-save Flow entry conditions on create (spec Q6; design 12)                                                        | Not yet                                      | `ClaimAutoRejectTest.eligibleClaimStaysDraft` and `ClaimWarrantyTest.picksLatestStartOnOrBeforeFailure`: inserts that leave Status out get a warranty and a check               | The claim is checked and saved Draft with its warranty                |
| B2  | A Custom Error in an after-save record-triggered Flow stops the save, at 68.0, with its message (spec Q7; design 12)                                                 | Not yet                                      | `WarrantyOverlapTest` (overlap path) and `WarrantyCorrectionTest.pumpChangeRefusedWhenWarrantyHasClaims` (new path)                                                             | `DmlException` with the spec's message; nothing saved                 |
| B3  | A manager's role inherits the Read/Write the sharing rule gives Service Agent on a warranty owned by someone outside the team (spec Q14)                             | Not yet                                      | `WarrantyCorrectionTest.managerCorrectsWarrantyOwnedOutsideTeam`: owner is the test's administrator; manager in Claims Manager role with `Claims_Manager_Group`; user mode      | The date change is saved                                              |
| B4  | A before-save Flow at trigger order 20 sees the field a Flow at order 10 assigned in the same save                                                                   | Not yet                                      | `ClaimAutoRejectTest.failedAfterEndShowsWarrantyAndReason` (criterion 10) and `noWarrantyBeforeFirstStart` (criterion 9)                                                        | Reason 3 with the 2021 warranty; reason 2 with no warranty            |
| B5  | Validation rules run after before-save Flows, so `Status_New_Claim_Is_Draft` sees Rejected with Auto Rejected ticked on an automatically rejected new claim          | Not yet                                      | `ClaimAutoRejectTest.excludedPumpRejected` and `noWarrantyRejected` (criteria 7, 8)                                                                                             | Saved as Rejected; no validation error                                |
| B6  | `$Permission` in a validation rule reflects a custom permission granted through a permission set group, for a `System.runAs` user in a test                          | Not yet                                      | `WarrantyCorrectionTest.managerChangesDates` and `agentRefused*` tests                                                                                                          | Manager's change saved; agent's refused by the rule                   |
| B7  | Asset is Controlled by Parent: a user with Edit on Asset edits a pump whose Account is Public Read/Write                                                             | Not yet                                      | `PumpExclusionTest.managerMarksAndClearsExclusion`, user mode                                                                                                                   | Mark saved and cleared                                                |
| B8  | A field required at field level (Asset Name) takes no field permissions, so object Edit lets a user change it                                                        | Similar line for custom fields (metadata.md) | Read-only check 7 (`EntityParticle`), and `PumpExclusionTest.managerChangesOnlyExclusionAndName`                                                                                | Name listed as not permissionable; the test asserts what spec U1 says |
| B9  | Record access is checked before validation rules, so a user without edit access to a warranty gets an access error, not a rule message                               | Not yet                                      | `WarrantyAccessTest.otherRoleCannotEditOthersWarranty`, unchanged, now with a date change the new rules would also refuse                                                       | `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`                       |
| B10 | User-mode DML that sets a field the user can't edit fails with "fields being inaccessible"                                                                           | Yes (WC-2, 2026-12-11)                       | `ClaimAutoRejectTest.noOneChangesReasonMarkOrStatus` (criteria 21, 22)                                                                                                          | Refused; nothing changed                                              |
| B11 | User-mode DML on an object the user has no permission for throws `TypeException`                                                                                     | Yes (WC-1, 2026-12-08)                       | `PumpExclusionTest.agentAndServiceHeadCannotChangeExclusion`; `WarrantyCorrectionTest.serviceHeadCannotChangeWarranty`                                                          | `TypeException`, "DML operation UPDATE not allowed on …"              |
| B12 | An administrator has no access to a new field until a permission grants it; read new fields as a user who has access                                                 | Yes (WC-1, 2026-12-08)                       | Every new test reads the new fields as a `Claims_Base` user or in system-mode SOQL from a user with access                                                                      | Tests pass as written                                                 |
| B13 | Flows that are Active in a check-only validation run during its Apex tests, and nothing persists (P2)                                                                | Not yet                                      | Step 4's tests that need the new Flow versions pass, and afterwards `FlowDefinitionView` still shows the WC-1 and WC-2 versions active and no AutoReject Flow                   | Tests pass; org unchanged                                             |
| B14 | Deploying a standard object's file on its own changes only the top-level settings it holds, and a compact layout in the same deployment can be assigned by it (0007) | Not yet                                      | Step 6: the validation's component list shows Asset as Changed, `Asset_Highlights` and the new field Created, and no other Asset component; step 9 repeats it on the deployment | Exactly those components                                              |
| B15 | A user with Edit on Asset who doesn't own the pump, isn't above its owner in the role hierarchy and has no Transfer Record permission can't change the pump's owner  | Not yet                                      | Read-only check 7 (`EntityParticle`), and `PumpExclusionTest.managerChangesOnlyExclusionAndName`                                                                                | Owner change refused; owner unchanged                                 |

If B13 fails, B1, B4 and B5 can't be proved before deployment: the build stops and the tech lead decides (P2).

## 4. Tests and checks

### 4.1 Criteria map

| Criterion | Test or check                                                                                                     | Kind                |
| --------- | ----------------------------------------------------------------------------------------------------------------- | ------------------- |
| 1, 2      | `PumpExclusionTest.managerMarksAndClearsExclusion`; M1                                                            | Apex, manual        |
| 3         | `PumpExclusionTest.newPumpIsNotExcluded`                                                                          | Apex                |
| 4         | Local check: Asset gains one field and the layout one item (4.8); M1                                              | Local check, manual |
| 5         | `PumpExclusionTest.agentAndServiceHeadCannotChangeExclusion`; M2                                                  | Apex, manual        |
| 6         | `ClaimAutoRejectTest.eligibleClaimStaysDraft`; M3                                                                 | Apex, manual        |
| 7         | `ClaimAutoRejectTest.excludedPumpRejected`; M3                                                                    | Apex, manual        |
| 8         | `ClaimAutoRejectTest.noWarrantyRejected`; M3                                                                      | Apex, manual        |
| 9         | `ClaimAutoRejectTest.noWarrantyBeforeFirstStart`                                                                  | Apex                |
| 10        | `ClaimAutoRejectTest.failedAfterEndShowsWarrantyAndReason`; M3                                                    | Apex, manual        |
| 11        | `ClaimAutoRejectTest.lastDayCovered`; M3                                                                          | Apex, manual        |
| 12        | `ClaimAutoRejectTest.dayAfterEndRejected`                                                                         | Apex                |
| 13        | `ClaimAutoRejectTest.exclusionIsFirstReason` (pumps B and E)                                                      | Apex                |
| 14        | `ClaimAutoRejectTest.noWarrantyNeverGetsEndedReason`                                                              | Apex                |
| 15        | `ClaimAutoRejectTest.excludedPumpRejected` (fields); M3 (page)                                                    | Apex, manual        |
| 16        | `ClaimAutoRejectTest.failureDateChangeRechecks`; M4                                                               | Apex, manual        |
| 17        | `ClaimAutoRejectTest.pumpChangeRechecks`; M4                                                                      | Apex, manual        |
| 18        | `ClaimAutoRejectTest.otherChangesDoNotRecheck`; M4                                                                | Apex, manual        |
| 19        | `ClaimAutoRejectTest.exclusionAfterFilingWaitsForChange`; M5                                                      | Apex, manual        |
| 20        | `ClaimAutoRejectTest.clearingExclusionKeepsRejectedClaims`; M5                                                    | Apex, manual        |
| 21        | `ClaimAutoRejectTest.noOneChangesReasonMarkOrStatus`; M8                                                          | Apex, manual        |
| 22        | `ClaimAutoRejectTest.noOneChangesReasonMarkOrStatus`; `ClaimAccessTest.basePermissionsOnClaim`; M8                | Apex, manual        |
| 23        | `ClaimAutoRejectTest.bulkOf200AcrossPumps`                                                                        | Apex                |
| 24        | `ClaimAutoRejectTest.agentCannotSetStatusOnCreate`; M3                                                            | Apex, manual        |
| 25        | `ClaimAutoRejectTest.newClaimInOtherStatusRefused`                                                                | Apex                |
| 26        | `ClaimAutoRejectTest.newClaimAsRejectedRefused` (eligible and ineligible pump)                                    | Apex                |
| 27        | `WarrantyCorrectionTest.agentCreatesWarranty`; `WarrantyAccessTest.agentCreatesWarranty`; M6                      | Apex, manual        |
| 28        | `WarrantyCorrectionTest.agentRefusedPumpChange`; M6                                                               | Apex, manual        |
| 29        | `WarrantyCorrectionTest.agentRefusedStartDateChange`; M6                                                          | Apex, manual        |
| 30        | `WarrantyCorrectionTest.agentRefusedEndDateChange`; `WarrantyAccessTest.agentEditsWarrantyOwnedByAnotherUser`; M6 | Apex, manual        |
| 31        | `WarrantyCorrectionTest.managerChangesDates`; `managerCorrectsWarrantyOwnedOutsideTeam`; M7                       | Apex, manual        |
| 32        | `WarrantyCorrectionTest.managerEndBeforeStartRefused`; `WarrantyTest.refusesEndBeforeStartOnUpdate`; M7           | Apex, manual        |
| 33        | `WarrantyCorrectionTest.managerOverlapRefused`; `WarrantyOverlapTest` update tests; M7                            | Apex, manual        |
| 34        | `WarrantyCorrectionTest.managerMovesWarrantyWithoutClaims`; M7                                                    | Apex, manual        |
| 35        | `WarrantyCorrectionTest.pumpChangeRefusedWhenWarrantyHasClaims` (Draft, and Rejected claim of another agent); M7  | Apex, manual        |
| 36        | `WarrantyCorrectionTest.datesChangeKeepsClaims`; M7                                                               | Apex, manual        |
| 37        | `WarrantyCorrectionTest.serviceHeadCannotChangeWarranty`; M8                                                      | Apex, manual        |
| 38        | `WarrantyCorrectionTest.bulkPumpChangeOf200WithClaimsRefused`                                                     | Apex                |
| 39        | `PumpExclusionTest.managerChangesOnlyExclusionAndName` (spec U1); `managerCannotFileOrChangeClaims`; check 3.7    | Apex, read-only     |
| 40        | `WarrantyCorrectionTest.agentRefused*`; existing `ClaimAccessTest` agent tests passing                            | Apex                |
| 41        | `PumpExclusionTest.readersReadButCannotChange` (service head and no-role reader); M2, M8                          | Apex, manual        |
| 42        | Existing `ClaimAccessTest` sharing tests passing unchanged; `PumpExclusionTest.managerCannotFileOrChangeClaims`   | Apex                |
| 43        | Local check of row 17 and 19 (4.8); M1                                                                            | Local check, manual |
| 44        | Local check of row 18 (4.8); M3                                                                                   | Local check, manual |
| 45        | M1, M6                                                                                                            | Manual              |
| 46        | Local check: no change for the Small form factor or mobile (4.8). Manual checks on desktop only                   | Local check         |
| 47        | `ClaimAutoRejectTest.firstDayOfSecondWarrantyCovered`                                                             | Apex                |

### 4.2 Test data and users

- **Apex.** `TestDataFactory` gains one method, `createPumpWithWarranty(Date startDate, Date endDate)`: one account, one pump, one warranty; returns the pump. It is used by the WC-2 tests whose claims must stay Draft (4.3). New tests build the spec's pumps A to E (section 3 sample data) themselves with the existing helpers, and set `Warranty_Excluded__c` on B and E at insert. Users come from `TestDataFactory.createUser` (Minimum Access - Salesforce profile) by role and group name: agent (Service Agent, `Claims_Agent_Group`), manager (Claims Manager, `Claims_Manager_Group`), service head (Service Head, `Claims_Base`), reader (no role, `Claims_Base`). Synthetic dates as in the spec; every failure date is on or before 2026-12-02, so `Failure_Date_Not_In_Future` passes.
- **Manual checks** use the personas in `project.md`, by name: **Agent**, **Manager** and **Service head**. Other agent stays inactive. Before the checks, `/sdd-project WC` (tech lead, [AUTH], step 10):
  1. gives Manager `Claims_Manager_Group` in place of `Claims_Base` (a change to its base access; spec Q8);
  2. creates Service head: Minimum Access - Salesforce, Service Head role, `Claims_Base`, Asia/Kolkata, en_IN, `@example.com`, left inactive.
     It runs after step 7, because the group exists only once deployed.
- **Turning personas on and off** is this plan's step 11 and 15, [AUTH], QA: Agent, Manager and Service head on, which is the most the licences allow (three); all three off afterwards.
- **Records for the manual checks** (step 12, [AUTH], QA, as the administrator): one Account; pumps A to E with the spec's warranties and exclusion marks. Claims are filed by Agent in the checks. Pumps can only be created by an administrator: no persona has Create on Asset.

### 4.3 Apex tests

All new classes: `@IsTest`, `private with sharing`, API 68.0, `SeeAllData` false, one assertion message per assertion, data before `Test.startTest()`. Permission cases use user-mode DML and SOQL inside `System.runAs` (security.md). Negative tests assert the status code and the spec's message (testing.md), and the field for field errors.

**`PumpExclusionTest`** (new; criteria 1–5, 39, 41, 42)

- `managerMarksAndClearsExclusion`: manager ticks and clears the mark in user mode; stored value follows (1, 2; B7).
- `newPumpIsNotExcluded`: a new pump reads false (3).
- `agentAndServiceHeadCannotChangeExclusion`: each user-mode update of the mark throws `TypeException` (no Edit on Asset); value unchanged (5; B11).
- `readersReadButCannotChange`: service head and no-role reader read the mark on a pump, a warranty, and the reason and mark on a claim they can see, in user mode; their updates of each are refused (41).
- `managerChangesOnlyExclusionAndName`: manager's user-mode updates of `SerialNumber`, `InstallDate`, `Status` and `OwnerId` are refused, nothing changed (B15 for the owner); a change of Name is saved, as spec U1 says (39; B8). If the PO rejects U1, the build stops before this test is written (P3).
- `managerCannotFileOrChangeClaims`: manager's user-mode insert and update of a claim throw `TypeException` (39, 42).

**`ClaimAutoRejectTest`** (new; criteria 6–26, 47). `@TestSetup` builds pumps A to E. Claims inserted as an agent unless the criterion names an administrator. Each asserts Status, Warranty, `Rejection_Reason__c` and `Auto_Rejected__c`.

- `eligibleClaimStaysDraft` (6; B1), `excludedPumpRejected` (7, 15; B5), `noWarrantyRejected` (8; B5), `noWarrantyBeforeFirstStart` (9; B4), `failedAfterEndShowsWarrantyAndReason` (10; B4), `lastDayCovered` (11), `dayAfterEndRejected` (12), `exclusionIsFirstReason` (13: B with 15/03/2024, E with 01/06/2024), `noWarrantyNeverGetsEndedReason` (14), `firstDayOfSecondWarrantyCovered` (47).
- `failureDateChangeRechecks` (16), `pumpChangeRechecks` (17), `otherChangesDoNotRecheck` (18: What Happened and Claim Amount; Status, reason, mark and warranty unchanged).
- `exclusionAfterFilingWaitsForChange` (19): Draft claim for A; A marked excluded; claim still Draft; failure date changed; Rejected with reason 1.
- `clearingExclusionKeepsRejectedClaims` (20): B's mark cleared; the earlier claim stays Rejected with its reason; a new claim for B with 02/12/2026 is Draft.
- `noOneChangesReasonMarkOrStatus` (21, 22): on a rejected claim, the filing agent's user-mode updates of Status, reason and mark are refused (B10); manager and service head are refused by object permission; the agent's user-mode insert with the reason or mark set is refused. Nothing changed.
- `agentCannotSetStatusOnCreate` (24): the agent's user-mode insert with Status Submitted is refused; a normal insert is Draft or Rejected only.
- `newClaimInOtherStatusRefused` (25): as the administrator, inserts for pump A with Status Submitted, Approved and Closed each fail with `FIELD_CUSTOM_VALIDATION_EXCEPTION`, "A new claim starts as Draft." on `Status__c`.
- `newClaimAsRejectedRefused` (26): the same with Rejected, for pump A and pump D.
- `bulkOf200AcrossPumps` (23): 200 claims for A to D with the failure dates of criteria 6 to 14 and 47 mixed, in one insert; each gets its own expected result; no claim is left unchecked.

**`WarrantyCorrectionTest`** (new; criteria 27–38, 40)

- `agentCreatesWarranty` (27): agent inserts a warranty with all three fields in user mode.
- `agentRefusedPumpChange`, `agentRefusedStartDateChange`, `agentRefusedEndDateChange` (28–30, 40; B6): each user-mode update by an agent fails with the rule's message on its field; nothing changed.
- `managerChangesDates` (31; B6), `managerCorrectsWarrantyOwnedOutsideTeam` (31; B3).
- `managerEndBeforeStartRefused` (32), `managerOverlapRefused` (33).
- `managerMovesWarrantyWithoutClaims` (34): saved; the warranty is on the new pump.
- `pumpChangeRefusedWhenWarrantyHasClaims` (35; B2): once with a Draft claim, once with a Rejected claim filed by another agent the manager's team owns; the spec's message; pump unchanged.
- `datesChangeKeepsClaims` (36): dates corrected on a warranty with a Draft and a Rejected claim; both keep their warranty and status.
- `serviceHeadCannotChangeWarranty` (37; B11).
- `bulkPumpChangeOf200WithClaimsRefused` (38): 200 warranties on 50 pumps (four adjacent years each, as `WarrantyOverlapTest`), each with one claim; the manager moves them to 50 empty pumps with `Database.update(list, false, AccessLevel.USER_MODE)`; every result failed with the message; no pump changed.

**Changed tests.** Each keeps its meaning; the reason is given.

- `TestDataFactory`: adds `createPumpWithWarranty`; nothing else changes.
- `WarrantyTest.refusesEndBeforeStartOnUpdate`: the update runs as a manager, because the new end-date rule would otherwise refuse it first. It still proves `End_Date_After_Start_Date` on update (WC-1 criterion 3, WC-3 criterion 32).
- `WarrantyOverlapTest`: `refusesDateChangeIntoOverlap`, `refusesPumpChangeIntoOverlap` and `allowsDateChangeWithoutSelfConflict` run their update as a manager, for the same reason. They still prove the overlap check on update (WC-1 criteria 10, 11; WC-3 criterion 33). Insert tests unchanged.
- `WarrantyAccessTest.agentEditsWarrantyOwnedByAnotherUser`: WC-3 rule 8 replaces WC-1's "agents edit any warranty's dates". The test now asserts the agent's change to another user's warranty is refused by `End_Date_Changes_Only_By_Extension`, not by record access, which still proves the sharing rule gives agents edit access (WC-1 criteria 16, 17) and adds criterion 30.
- `WarrantyAccessTest.managerEditsThroughHierarchy`: the manager gets `Claims_Manager_Group` instead of the agent group, so the custom permission lets the date change through. It still proves Grant Access Using Hierarchies (WC-1 criteria 14, 16).
- `WarrantyAccessTest.otherRoleCannotEditOthersWarranty`: unchanged; it becomes B9's proof.
- `ClaimTest`, `ClaimAccessTest`, `ClaimFileRulesTest`: their pumps get a warranty 01/04/2024 to 31/03/2027 through `createPumpWithWarranty`, so their claims (failure date 02/12/2026) stay Draft as WC-2 expects. Without it, WC-3 rejects them for having no warranty (rule 1), and the Draft assertions and Draft-only edits would test the wrong thing.
- `ClaimAccessTest.basePermissionsOnClaim`: `Claims_Base`'s expected Claim fields gain `Rejection_Reason__c` and `Auto_Rejected__c`, read-only (criterion 22).
- `ClaimAccessTest.everyPersonaGetsLightningExperience`: the manager persona uses `Claims_Manager_Group`, and the permission sets checked include `Claims_Manager`, which must not grant Lightning Experience (only `Claims_Base` does).
- `ClaimWarrantyTest`: the warranty assertions are unchanged, except in `newWarrantyDoesNotChangeExistingClaims` (SetWarranty still owns the warranty). The Status assertions for claims with no warranty change from Draft to Rejected (rule 1): `beforeAnyWarrantyLeavesBlank`, `pumpWithoutWarrantiesLeavesBlank` and the bulk check, which now expects each claim's status from WC-3's rules. `newWarrantyDoesNotChangeExistingClaims` uses a claim that stays Draft: pump P3, failure 10/01/2023, with the P3-2022 warranty. The added warranty (01/01/2026 to 31/12/2026) is on P3, and the two assertions that the warranty is still blank, after the new warranty and after the What Happened edit, now assert it is still P3-2022. P2's claim is now rejected on insert and would never be re-checked. It still proves a new warranty doesn't change existing claims.

### 4.4 Lightning Web Component tests

None: no components.

### 4.5 Callout tests

None: no callouts.

### 4.6 Flow tests

Record-triggered behaviour is tested by Apex DML tests (testing.md), in `ClaimAutoRejectTest` and `WarrantyCorrectionTest`: entry on create and on Pump, Warranty or Failure Date change; exclusion on other edits (18) and on non-Draft claims (21); each decision branch (6–14, 47); empty data (pump with no warranties, 8); bulk of 200 (23, 38); re-entry (16, 17, 19). Plus the debug runs in step 8 before activation. Native Flow tests are not used: the repository has none.

### 4.7 Data checks

None: no data load.

### 4.8 Technical checks from the standards

Local, before validation; `build.md` records each.

- No profile files changed (`git diff --name-only` shows none under `profiles/`).
- Every new field, validation rule, custom permission, permission set, group, Flow and Flow element except Start has a non-empty description; none over 255 characters for permission sets and validation rules (platform-facts). The compact layout has none (no such element).
- Every new field is in `Claims_Base` (read-only); `Claims_Manager` and `Claims_Manager_Group` grant exactly 2.6, read line by line (metadata.md).
- No record IDs of data or users, org IDs, URLs or secrets in the change.
- Criteria in files: the Asset layout gains only `Warranty_Excluded__c`, after `Status` (4, 43); `Asset_Highlights` has the five fields with the mark after Status (43); the Claim layout gains the two fields, Readonly (44); both Flows `<status>Draft</status>` in the committed source; `triggerOrder` 20 on AutoReject; nothing added for the Small form factor (46); the three warranty help texts and all messages match spec 3.7 and 2.2 exactly.
- Formatting and lint: `npm run prettier:verify` and `npm run lint` (package.json). Static analysis: Salesforce Code Analyzer on the changed Apex test classes and Flows, command confirmed for the installed version, as `CLAUDE.md` lists.

### 4.9 Manual checks

Run by QA with `/sdd-test`, step 13, on desktop Chrome, after steps 10 to 12. Records are synthetic (4.2). Each check states what must be seen.

| Check | Criteria                | Persona and setup                            | Action and expected result                                                                                                                                                                                                                                                                                                                                                                                                                          |
| ----- | ----------------------- | -------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| M1    | 1, 2, 4, 43, 45         | Manager; pump A not excluded                 | Pump A's page shows Excluded from Warranty next to Status at the top, not ticked, with its help text. Using the keyboard only: Edit, tick, Save; ticked. Clear and save; not ticked. No reason is asked. With VoiceOver on, the field's label is announced. Leave A not excluded.                                                                                                                                                                   |
| M2    | 5, 41                   | Agent, then Service head                     | Pump B's page shows the mark ticked. Neither can tick or clear it: no Edit on the pump, and no inline edit.                                                                                                                                                                                                                                                                                                                                         |
| M3    | 6–8, 10, 11, 15, 24, 44 | Agent                                        | With File Claim: A 02/12/2026 → Draft, 2024 warranty, reason empty, mark not ticked; B 02/12/2026 → Rejected, "The pump is excluded from warranty.", mark ticked; D → Rejected, "The claim has no warranty."; C 01/06/2024 → Rejected, 2021 warranty shown, "The pump failed after its warranty ended."; C 31/03/2024 → Draft. On each claim's page the reason and mark show in the details with their help text, and the status shows on the path. |
| M4    | 16–18                   | Agent; two Draft claims for A from M3 or new | Change one claim's failure date to 15/03/2022 → Rejected, "The claim has no warranty.". On the other, change only What Happened and Claim Amount → still Draft; then change its pump to B → Rejected, reason 1.                                                                                                                                                                                                                                     |
| M5    | 19, 20                  | Agent and Manager; a new Draft claim for A   | Manager marks A excluded; the claim is still Draft. Agent changes its failure date to 01/12/2026 → Rejected, reason 1. Manager clears A, then clears B; B's rejected claims keep their reason; Agent files a new claim for B, 02/12/2026 → Draft. Manager marks B excluded again.                                                                                                                                                                   |
| M6    | 27–30, 45               | Agent                                        | Agent creates a warranty for pump D (01/04/2025 to 31/03/2026) → saved. On it, change the pump, then the start date, then the end date, each alone → not saved, each spec message on its field. Using the keyboard only; with VoiceOver, each error message is announced.                                                                                                                                                                           |
| M7    | 31–36                   | Manager                                      | On D's warranty from M6: end date before start → message 32; start and end changed → saved; end date into an overlap with a second D warranty created by Manager → message 33; pump changed to F, which has no warranties (step 12) → saved, shows on F's page. On C's warranty (has the rejected claim from M3): pump changed → message 35 at the top of the page; dates changed → saved, the claim keeps its warranty and status.                 |
| M8    | 21, 22, 37, 41          | Agent, then Service head                     | On B's rejected claim: Agent can't change Status, reason or mark (fields read-only, path doesn't move it). Service head opens the claim and C's warranty: reads them, no Edit.                                                                                                                                                                                                                                                                      |

Clean-up is step 15.

### 4.10 Test that fails before the fix

Not applicable: WC-3 is a feature story.

### 4.11 Proof that nothing changed for users

Not applicable: WC-3 is a feature story. What WC-1 and WC-2 behaviour it does change on purpose is listed in 4.3 (changed tests).

## 5. Delivery steps

[AUTH] steps each need authorisation naming the action and `asoc`. Deployments use `--test-level NoTestRun`, allowed in a Developer Edition: the full test run is step 14, against the active Flows. A failed validation or deployment is reported with its output and never retried automatically; a fix asks for authorisation again before any further deployment. Before every deployment `/sdd-build` checks the gate: spec, plan and design Approved, with no unapproved changes (spec U1 settled).

Paths for steps 4 to 7 are rows 1 to 31 of 2.1, each passed with `--source-dir`; row 31 is the Asset object file itself, never its folder (0007). "All ten classes" means `ClaimAutoRejectTest`, `PumpExclusionTest`, `WarrantyCorrectionTest`, `WarrantyTest`, `WarrantyOverlapTest`, `WarrantyAccessTest`, `ClaimTest`, `ClaimAccessTest`, `ClaimFileRulesTest`, `ClaimWarrantyTest`.

| Step | What                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               | Who                             | [AUTH]                                                                                                                                                                                     | Agreed                |
| ---- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------- |
| 1    | Org checks 1 to 9 in section 3, read-only. B8's check here. `/sdd-build` does not start until the PO has settled spec U1 (`docs/workflow.md` section 4, gates)                                                                                                                                                                                                                                                                                                                                                                                                                                                     | /sdd-build                      |                                                                                                                                                                                            |                       |
| 2    | Build rows 1 to 31 locally; local checks in 4.8, and `git diff` on row 31 shows only `compactLayoutAssignment` (0007)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              | /sdd-build                      |                                                                                                                                                                                            |                       |
| 3    | Proof copy (P2): in the working tree only, set both Flows to `<status>Active</status>`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             | /sdd-build                      |                                                                                                                                                                                            |                       |
| 4    | Proof validation, check-only: `sf project deploy validate --source-dir <rows 1–31> --target-org asoc --test-level RunSpecifiedTests --tests <all ten classes>`. Proves B1 to B13 and B15 before anything is deployed; B14 is proved by the component lists in steps 6 and 9. Then the `FlowDefinitionView` check for B13. Persists nothing                                                                                                                                                                                                                                                                         | /sdd-build                      |                                                                                                                                                                                            |                       |
| 5    | Restore both Flows to `<status>Draft</status>`; `git diff` shows no `Active`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       | /sdd-build                      |                                                                                                                                                                                            |                       |
| 6    | Validation of the exact candidate: the same command with the Flows Draft and `--tests` limited to the seven classes that don't need the new Flow versions: `PumpExclusionTest`, `WarrantyTest`, `WarrantyOverlapTest`, `WarrantyAccessTest`, `ClaimTest`, `ClaimAccessTest`, `ClaimFileRulesTest`. Persists nothing                                                                                                                                                                                                                                                                                                | /sdd-build                      |                                                                                                                                                                                            |                       |
| 7    | Deploy rows 1 to 31: `sf project deploy start --source-dir <rows 1–31> --target-org asoc --test-level NoTestRun`. Row 31 is the Asset object file itself (0007). Read the result: every expected component, nothing else. After-checks: both Flows' active versions unchanged and AutoReject inactive; `Claims_Manager_Group` status Updated                                                                                                                                                                                                                                                                       | /sdd-build                      | [AUTH] deploy WC-3 to `asoc`, including the Asset Layout and Claim Layout changes, and the Asset object file on its own, which assigns `Asset_Highlights` to every user's pump page (0007) | Developer, 2026-12-11 |
| 8    | Debug runs in Flow Builder on six synthetic records (one Account; pumps A and C; A's 2024 warranty, 01/04/2024 to 31/03/2027; C's 2021 warranty, 01/04/2021 to 31/03/2024; one Draft claim for A with failure date 02/12/2026), then activation. AutoReject: as an update of the claim to failure date 15/03/2022 → reason 2; pump C and 01/06/2024 → reason 3. Validate: as an update of A's 2024 warranty's pump to C → the claims error. Activate both; a read-only `FlowDefinitionView` check confirms the active versions are the ones deployed. Source stays Draft. The debug records are deleted in step 15 | Developer, by hand; /sdd-build  | [AUTH] create 6 records, activate `Claim_BeforeSave_AutoReject` and the new `Warranty_AfterSave_Validate` version in `asoc`                                                                | Developer, 2026-12-11 |
| 9    | After-check for 0007, read-only: retrieve the Asset object file into `reference/samples/` and compare with source; only `compactLayoutAssignment` differs from the copy taken in step 1, and it is `Asset_Highlights`                                                                                                                                                                                                                                                                                                                                                                                              | /sdd-build                      |                                                                                                                                                                                            |                       |
| 10   | `/sdd-project WC`: Manager gets `Claims_Manager_Group` in place of `Claims_Base`; Service head is created, inactive (4.2). `project.md`'s personas table updated                                                                                                                                                                                                                                                                                                                                                                                                                                                   | Tech lead, with `/sdd-project`  | [AUTH] change Manager's permission set assignments; create user Service head in `asoc`                                                                                                     | Tech lead, 2026-12-11 |
| 11   | Persona check, because step 7 changes access: read-only checks first (each persona's assignments, group status, licences: three free), then turn on Agent, Manager and Service head, and log in as each to open a pump page and a warranty page (the debug records). The debug claim is owned by the administrator and Claim sharing is Private, so the claim page is checked in M3 (Agent) and M8 (Service head) instead                                                                                                                                                                                          | /sdd-build; QA logs in          | [AUTH] activate users Agent, Manager and Service head in `asoc`                                                                                                                            | QA, 2026-12-11        |
| 12   | Records for the manual checks: one Account; pumps A to F (F with no warranty, for M7); the spec's warranties for A to E; B and E marked excluded                                                                                                                                                                                                                                                                                                                                                                                                                                                                   | /sdd-test, as the administrator | [AUTH] create 1 Account, 6 pumps and 5 warranties in `asoc`                                                                                                                                | QA, 2026-12-11        |
| 13   | Manual checks M1 to M8 (4.9). They create claims and warranties and change pumps and warranties                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    | /sdd-test; QA as each persona   | [AUTH] create and change claims, warranties and pumps in `asoc`                                                                                                                            | QA, 2026-12-11        |
| 14   | All tests in the org: `sf apex run test --class-names <each of the ten> --code-coverage --result-format human --wait 10 --target-org asoc`, followed to a final result                                                                                                                                                                                                                                                                                                                                                                                                                                             | /sdd-test                       |                                                                                                                                                                                            |                       |
| 15   | Clean-up, in the order restrict delete needs: claims (as the administrator), warranties, pumps, the Accounts, from steps 8, 12 and 13. Agent, Manager and Service head turned off. Manager's new access and Service head stay: they are the project's personas                                                                                                                                                                                                                                                                                                                                                     | /sdd-test                       | [AUTH] delete records, deactivate users Agent, Manager and Service head in `asoc`                                                                                                          | QA, 2026-12-11        |

Step 14 may run before step 11; it needs only the active Flows.

## 6. After delivery, rollback and risks

- **Required after delivery:** none beyond the plan's own steps. `Claims_Manager_Group` is assigned only to the Manager persona; giving it to real claims managers, with the Claims Manager role, is an org change outside this story.
- **Deployment order:** one deployment (step 7), which also assigns the compact layout (0007), then activation (step 8), then the after-check of the Asset object (step 9). Fields, custom permission and permission sets go in the same deployment as the rules and Flows that use them.
- **Rollback:**
  - Flows: deactivate `Claim_BeforeSave_AutoReject`; reactivate the WC-1 version of `Warranty_AfterSave_Validate` in Setup. Claims already rejected stay Rejected, with their reason and mark: turning them back to Draft is a data change, [AUTH], and the PO decides.
  - Validation rules: deactivate the four rules (deploy with `<active>false</active>`, [AUTH]).
  - Compact layout: deploy the Asset object file again on its own with `compactLayoutAssignment` `SYSTEM`, [AUTH], as 0007 says, and revert row 31.
  - Layouts: deploy the previous versions from git.
  - Permission sets: remove the Manager persona's group assignment first, then delete `Claims_Manager_Group`, `Claims_Manager` and `Correct_Warranty_Details`; revert `Claims_Base`.
  - Fields: remove from layouts, compact layout and permission sets, then delete in Setup, [AUTH]. Deleting loses the exclusion marks and rejection reasons.
- **Risks and what stays unverified:**
  - Administrators can still move a rejected claim to any status, and system-mode code run by an administrator could insert a Rejected claim with Auto Rejected ticked, past `Status_New_Claim_Is_Draft` (spec rule 5 and section 4; WC-4, WC-7).
  - Claims managers can change a pump's name (spec U1, if the PO accepts it).
  - Draft claims are not re-checked when a pump is marked or a warranty's dates are corrected (spec Q1), and a rejected claim's details stay editable by its agent (spec Q3, for WC-4).
  - A claim saved at the same moment a manager changes its warranty's pump could pass the Flow's claims check, which sees only committed claims; `Warranty_Matches_Pump` would then flag the claim on its next edit. Unlikely at course volume; not tested.
  - The proof validation (step 4) runs the Flows as Active in a candidate that differs from the deployed one only in their status (P2). Step 14 runs all tests against the deployed, active versions.
  - Keyboard and screen-reader checks (criterion 45) cover the standard pages with VoiceOver only.
  - Mobile is not checked (criterion 46).

## 7. What this plan does not do

- Nothing in the spec's section 4: no warranty totals (WC-3b), no approval, submission, recall or manual rejection (WC-4), no Edit on Claim, Status or Rejection Reason for managers (WC-4), no extensions or `Extended_Months__c` (WC-8), no Claims list on the warranty page (design A2), no exclusion reason, no reopening, no notifications, no mobile.
- No Apex trigger or class; no change to `Claim_BeforeSave_SetWarranty`, the claim record page, path, compact layout `Claim_Highlights` or File Claim.
- No profile file, `sfdx-project.json`, `.forceignore`, `manifest/package.xml` or `.claude/` change. The Asset object file is deployed only as 0007 allows, and the Account object never.
- No permission set group assigned except Manager's, by `/sdd-project`; no real users assigned.
- No re-check of existing Draft claims, and no data changed except the synthetic records of steps 8, 12 and 13.
- No commit or push unless asked.

## 8. Questions and decisions

### The spec's open questions

- **Q6 (Status default before Flows).** Proved before deployment by B1, in the proof validation (step 4).
- **Q7 (Custom Error in after-save Flow).** Proved by B2: `WarrantyOverlapTest` against the active WC-1 version, and the new claims path in the proof validation.
- **Q8 (test users).** Planned as 4.2 and steps 10, 11 and 15: Manager gets `Claims_Manager_Group` and Service head is created, both through `/sdd-project WC` after deployment; Agent, Manager and Service head active for the checks, three licences. Criteria 5, 37 and 41 are tested in Apex for the service head and a no-role reader, and on screen for Service head (M2, M8). This departs from the spec's recommendation of a base-only user by hand, because Service head is a base-only user, and no other base-only persona would exist once Manager changes. Needs the tech lead's agreement (P5).
- **Q9 (200 records).** Criteria 23 and 38 are Apex tests only.
- **Q13 (pump name).** Asset Name is required, so it takes no field permissions, and claims managers, who need Edit on Asset, can change it. Keeping it fixed would need a validation rule on Asset, outside WC-3's row in `stories.md` and design 2.2. Proposed as spec U1 for the PO (P3). Section 3 check 7 confirms it, and lists any other such field, before building.
- **Q14 (hierarchy access to warranties).** Proved before deployment by B3.

### Questions this plan raises

- **P1 (tech lead).** Criterion 43 puts the mark next to the pump's status at the top of the page, which needs an Asset compact layout; assigning it is a setting on the Asset object. Options: (a) assign by hand in Setup and record it in source; (b) deploy only `Asset.object-meta.xml`, after a fresh retrieve and diff, with a decision record; (c) no compact layout. **Answer (tech lead, 2026-12-11): (b).** Applied: decision record 0007 (Approved by the tech lead, 2026-12-11), rows 31, 2.9, check 8, B14, steps 7 and 9, rollback, section 7. It departs from design 2.2's "never the whole Asset object", so the architect approves this plan too.
- **P2 (tech lead).** Flows are deployed Draft and activated after a debug run, so B1, B4 and B5 can't be proved by tests before deployment in the usual way. Recommended: a proof validation with both Flows Active in the check-only candidate (steps 3 to 5), then a validation of the exact Draft candidate; if B13 fails, the build stops for the tech lead. **Answer (tech lead, 2026-12-11): accepted.**
- **P3 (PO; spec U1).** See Q13. Recommended: accept that claims managers can also change a pump's name; claims and warranties refer to the pump record, not its name, and claims managers are trusted to correct mistakes. Open, for the PO, before building.
- **P4 (tech lead; PO for the wording).** Design 2.3 gives new help text for the warranty's Pump, Start Date and End Date. Spec 3.7 doesn't list it, but it is the design's wording, like the messages the PO accepted in spec Q5. Recommended: include it (rows 4 to 6). **Answer (tech lead, 2026-12-11): include it.** The PO may still object in review; rows 4 to 6 would then be dropped.
- **P5 (tech lead, QA).** The persona plan in Q8 (4.2, steps 10, 11 and 15). **Answer (tech lead and QA, 2026-12-11): accepted.** Agreements to the steps are in section 5: tech lead for step 10, QA for steps 11 to 15. The developer agreed to steps 7 and 8 on 2026-12-11.

### Decision records

- `projects/WC/decisions/0007-asset-compact-layout-from-object-file.md` (Approved by the tech lead, 2026-12-11): the Asset object file is deployed on its own to assign the compact layout (P1).

The two system-context Flows need no record: their descriptions carry the reason, as design 5.5 says. Records 0001 to 0006 are unchanged.

### Raised by `/sdd-review`, 2026-12-11

- **P6 (tech lead).** Section 1, principle 2 says "The spec is Approved; this plan is Draft." Both are no longer true: the spec is Partially approved (U1) and the plan is Approved. Recommended: reword the row. **Answer (tech lead, 2026-12-11): accepted.** Applied: section 1.
- **P7 (tech lead; PO).** Spec U1 changes rule 7 and criterion 39, so `/sdd-build` can't start at all until the PO settles it (`docs/workflow.md` section 4, gates), not only step 2. Check 7, meant to inform the PO's decision, runs only inside the build. Recommended: step 1 says `/sdd-build` doesn't start until spec U1 is settled; the PO decides U1 now on the plan's reasoning; any further field check 7 finds stops the build and goes to the PO as a new spec item. **Answer (tech lead, 2026-12-11): accepted.** Applied: step 1, with check 7 (P8). The PO's decision on spec U1 is still open.
- **P8 (tech lead).** Check 7 expects "Name, and fields the app doesn't use" but also sends every field found to the PO; Asset `OwnerId` is very likely to be listed as not permissionable and updatable. Recommended: expect Name and OwnerId; add behaviour B15 (a manager who neither owns the pump nor is above its owner can't change its owner), asserted in `managerChangesOnlyExclusionAndName`; any other field stops the build for the PO. **Answer (tech lead, 2026-12-11): accepted.** Applied: check 7, B15, 4.3.
- **P9 (tech lead; QA).** Step 11 opens "a claim page (the debug records)", but the debug claim is owned by the administrator and Claim sharing is Private, so the personas probably can't see it. Recommended: step 11 opens the pump and warranty pages only; the claim page is covered by M3 and M8. **Answer (tech lead, 2026-12-11): accepted.** Applied: step 11, agreed by QA, 2026-12-11.
- **P10 (for the PO; tech lead).** Spec rule 6 says a new claim starts as Draft "whoever creates it and however", but section 6 of this plan accepts that an administrator's system-mode code could insert a claim as Rejected with Auto Rejected ticked; spec section 4 lists only moving a rejected claim. Recommended: the PO accepts it as a known limit, in spec section 4. **Answer (tech lead, 2026-12-11): accepted.** Spec U2, for the PO.
- **P11 (tech lead).** Section 4.3 says `ClaimWarrantyTest`'s warranty assertions are unchanged, but moving `newWarrantyDoesNotChangeExistingClaims` to P3 with 10/01/2023 gives the claim the P3-2022 warranty, so its two blank-warranty assertions and the added warranty's pump must change. Recommended: say so in 4.3. **Answer (tech lead, 2026-12-11): accepted.** Applied: 4.3.
- **P12 (tech lead).** Step 8 authorises "6 records" but lists "pumps A and C, their warranties", which is six only if A gets just its 2024 warranty. Recommended: list the six records. **Answer (tech lead, 2026-12-11): accepted.** Applied: step 8, agreed by the developer, 2026-12-11.
- **P13 (tech lead).** The plan has two approval lines; `templates/checklists/sdd-common.md` item 1 and `docs/workflow.md` section 4 say one, the latest, though a plan that departs from the design needs both approvals. Recommended: keep both, change nothing here; clarify the rule in a separate `workflow/` PR. **Answer (tech lead, 2026-12-11): accepted.** No change.

## 9. Unapproved changes

### U1: Check 7 expects the parent asset and address fields, and counts only fields a user can update

- **Kind:** change
- **Where:** section 3, check 7, both bullets
- **Wording:** First bullet, "Expected: Name (spec U1) and OwnerId (B15)." becomes "Expected: Name, OwnerId (B15), ParentId, and the address fields Street, City, State, PostalCode, Country, StateCode, CountryCode, Latitude, Longitude and GeocodeAccuracy (spec U3)." The rest of the bullet is unchanged. Second bullet becomes: "`FieldPermissions` on Asset fields for the Minimum Access - Salesforce profile's permission set, `Claims_Base` and `Claims_Agent`: none with `PermissionsEdit` true on a field that `EntityParticle` shows as `IsUpdatable` = true. One found stops the build: managers could change that detail. Edit on a field that no user can update (`IsUpdatable` = false) is recorded in `build.md` and doesn't stop the build."
- **Proposed by:** Developer, 2026-12-11
- **Why:** `/sdd-build` round 1 (`build.md` section 1, check 7). (a) The platform lists ParentId and the ten address fields as updatable and not permissionable on Asset; the PO decides through spec U3 whether claims managers may change them. (b) The profile grants Edit on eight Asset lifecycle fields (CurrentAmount, CurrentLifecycleEndDate, CurrentMrr, CurrentQuantity, HasLifecycleManagement, LifecycleEndDate, LifecycleStartDate, TotalLifecycleAmount), but all eight are `IsUpdatable` false, so no user can change them and criterion 39 holds. No profile change is needed.
- **Relied on by:** `build.md` sections 1 and 2. The first bullet relies on spec U3.

### U2: `$Record__Prior` is proved by the proof validation, not by the guide

- **Kind:** change
- **Where:** section 3, check 2
- **Wording:** "every element used (Custom Error in after-save Flows, `$Record__Prior`, `triggerOrder`) exists at 68.0 in `reference/api_meta.txt`." becomes "every element used (Custom Error in after-save Flows, `triggerOrder`) exists at 68.0 in `reference/api_meta.txt`. `$Record__Prior` is a Flow global variable, which the guide doesn't list; the proof validation (step 4) proves it: the new `Warranty_AfterSave_Validate` version must deploy in the check-only candidate, and its update path (B2, `WarrantyCorrectionTest.pumpChangeRefusedWhenWarrantyHasClaims`, `managerMovesWarrantyWithoutClaims`, `datesChangeKeepsClaims`) and create path (the `WarrantyOverlapTest` insert tests) must pass. If either fails, the build stops before anything is deployed."
- **Proposed by:** Developer, 2026-12-11
- **Why:** `/sdd-build` round 1 (`build.md` section 1, check 2): `$Record__Prior` is not in the 68.0 guide, which shows Flow global variables only as `$Record` in its examples, and no Flow in source uses it yet. The plan already runs those tests before deployment, so no new step is needed. The alternative, a formula with `ISNEW()` and `ISCHANGED` in the decision, would change the Flow's design (section 2.3).
- **Relied on by:** `build.md` sections 1 and 2.
