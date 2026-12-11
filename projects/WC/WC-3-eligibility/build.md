Status: Draft

# WC-3 build: Ineligible claims rejected automatically with a reason

Built from `projects/WC/WC-3-eligibility/plan.md` (Approved) for `projects/WC/WC-3-eligibility/spec.md` (Approved). Branch `feature/WC-3-eligibility`, at commit 012c082; no build commits yet. Development org `asoc`. Round 1.

Earlier rounds: None.

**Stopped at plan step 1, 2026-12-11.** Org check 7 found Asset fields that the plan says stop the build (section 1). Nothing has been built, validated or deployed.

## 1. Org checks

Read-only, `sf` CLI, 2026-12-11, against `asoc`, at commit 012c082 (working tree clean). Inputs checked first: requirements, design, story list, spec, plan and decision records 0003, 0004, 0006 and 0007 all Approved; 0001, 0002 and 0005 Superseded; no open unapproved changes in any of them, so no business-rule item blocks the start.

| Check                         | Result                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| ----------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Identity                   | Passed. OrganizationType Developer Edition, IsSandbox false, as `project.md`; the Id matches `project.local.md`.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| 2. API version and elements   | `sf org display`: 68.0; `sourceApiVersion` 68.0. In `reference/api_meta.txt` (68.0): `triggerOrder` (Flow) and `FlowCustomError` / `FlowCustomErrorMessage` (with `isFieldError`) are listed. **`$Record__Prior` is not in the guide**: it is a Flow global variable, not a metadata element, and the guide lists none of them except `$Record` in its examples. No existing Flow in source uses it. Not proved by this check; see section 2.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| 3. Existing automation        | As expected. Validation rules: `Warranty__c` End_Date_After_Start_Date; `Claim__c` Claim_Amount_Positive, Failure_Date_Not_In_Future, Owner_Fixed, Warranty_Matches_Pump; all active, all in source; none on Asset. No Apex trigger on Asset, `Claim__c` or `Warranty__c`. Record-triggered Flows on the three objects: `Claim_BeforeSave_SetWarranty` (before save, trigger order 10) and `Warranty_AfterSave_Validate` (after save), both active, active version = latest version. Nothing else on Asset.                                                                                                                                                                                                                                                                                                                                                                                                                  |
| 4. Name clashes               | None. No `Asset.Warranty_Excluded__c`, `Claim__c.Rejection_Reason__c` or `Claim__c.Auto_Rejected__c`; none of the four validation rules; no `Correct_Warranty_Details` custom permission; no `Claims_Manager` or `Claims_Manager_Group` permission set or group; no `Claim_BeforeSave_AutoReject` Flow; no compact layout on Asset; none of the three new test classes.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| 5. Samples                    | Not yet used: building has not started. Every type except the Checkbox and `TextArea` fields has a sample in source, as the plan says.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| 6. Org baseline               | As recorded in `project.md`. Currency INR (`₹25,000.00` from `FORMAT(UnitPrice)`); org time zone Asia/Kolkata. Agent, Other agent and Manager: inactive, Minimum Access - Salesforce, roles Service Agent, Service Agent and Claims Manager, Asia/Kolkata, en_IN; Agent and Other agent hold `Claims_Agent_Group`, Manager holds `Claims_Base`. Salesforce licences 4 total, 1 used: three free. Lightning Experience User true on `Claims_Base` only (false on `Claims_Agent`, `Claims_Reassign`); PreventClassicExperience false on all three. Asset Layout assigned to Minimum Access - Salesforce.                                                                                                                                                                                                                                                                                                                       |
| 7. Asset field access         | **Conflicts with the plan; build stopped.** (a) `EntityParticle`, Asset, not permissionable and updatable: Name and OwnerId, as expected, **and also** `ParentId` (the parent asset) and the address fields Street, City, State, PostalCode, Country, StateCode, CountryCode, Latitude, Longitude and GeocodeAccuracy. A claims manager with Edit on Asset could change them. None is on Asset Layout. (b) `FieldPermissions` with Edit true: none on `Claims_Base` or `Claims_Agent` (and `Claims_Agent` has no Asset object permission); **eight on the Minimum Access - Salesforce profile**: CurrentAmount, CurrentLifecycleEndDate, CurrentMrr, CurrentQuantity, HasLifecycleManagement, LifecycleEndDate, LifecycleStartDate, TotalLifecycleAmount. All eight are `IsUpdatable` false in `EntityParticle`, so no user can change them. App users have API Enabled false on the profile and on every WC permission set. |
| 8. Asset page and object file | `ProfileLayout`, Asset, profile by profile: every profile returned uses Asset Layout, Minimum Access - Salesforce included; no record-type rows. Asset object file retrieved to `reference/samples/WC-3-checks/` and compared with source: identical; `compactLayoutAssignment` is `SYSTEM`.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| 9. Data in the org            | `Claim__c`: 0. `Warranty__c`: 0. Asset: 1.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Platform behaviours B1 to B15 | Not run. They run in the proof validation (step 4), after building; the build stopped at step 1. B8's read-only part is check 7 above: Name is listed as not permissionable, as expected.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    |

## 2. Departures from the plan

None yet: nothing is built. Raised from section 1 with the developer's agreement, 2026-12-11:

- Check 7 (a), `ParentId` and the address fields: `spec.md` U3, for the PO, and `plan.md` U1 (first bullet). It changes rule 7 and criterion 39, so building waits for the PO's decision (`docs/workflow.md` section 4, gates).
- Check 7 (b), the profile's Edit on eight Asset fields no user can update: `plan.md` U1 (second bullet), for the tech lead.
- Check 2, `$Record__Prior` not in the guide: `plan.md` U2, for the tech lead.

## 3. Before the change

Not applicable: WC-3 is a feature story.

## 4. Local checks

Not run: nothing is built.

## 5. Deployment validation

Not run: nothing is built.

## 6. Deployment

None: the build stopped before building.

## 7. Org changes

None. Every check in section 1 was read-only. The retrieve in check 8 wrote only to `reference/samples/`, which git ignores.

## 9. Ready for test

- Version in the org: none from WC-3.
- Active and assigned: none.
- Not done: plan steps 2 to 15, because check 7 stopped the build at step 1.

## 10. Questions and decisions

None.

## 11. Unapproved changes

None.
