Status: Approved

History: criterion 27 amended 2026-12-08 at the user's request after deployment validation (4.4).

# WC-1: Warranties recorded against each pump, with valid dates

Source: `projects/WC/requirements.md` (sections 4 and 10) and `projects/WC/design.md` (approved). This spec covers the WC-1 row of `projects/WC/stories.md` (formerly design section 10) and the design sections that row points to: 2.3, 3, 4.1, 4.3, 5.1 to 5.5, 7 and 12. Where the design assigns a component to a later story, this spec leaves it out (see Out of scope).

Depends on: no other story. Later stories build on it: WC-2, WC-3, WC-3b and WC-8 extend Warranty, and every story extends `Claims_Base`.

## 1. What the story delivers

Service agents can record the warranties that cover each pump. Every warranty has a pump, a start date and an end date. The end date can't be before the start date, and a pump's warranties can't overlap. Everyone using the app can read every warranty. Service agents can create warranties and edit any warranty, whoever created it.

The story also builds the foundation later stories reuse: the role hierarchy, the Warranty Claims app, the base and agent permission sets, and the shared test helper.

### 1.1 Components

| Area            | Component                                                                                                                           | Design ref |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------- | ---------- |
| Object          | `Warranty__c`: label Warranty, auto-number name `WTY-{00000}`, internal sharing Public Read Only, Grant Access Using Hierarchies on | 2.3, 5.1   |
| Fields          | `Pump__c`, `Start_Date__c`, `End_Date__c`, `Is_Active__c`                                                                           | 2.3        |
| Validation rule | `End_Date_After_Start_Date`                                                                                                         | 2.3        |
| Flow            | `Warranty_AfterSave_Validate`, with the overlap check only                                                                          | 4.1, 4.3   |
| Roles           | Service Head; Claims Manager and Finance Controller under it; Service Agent under Claims Manager                                    | 5.2        |
| Sharing rule    | `Agents_Edit_Warranties`                                                                                                            | 5.3        |
| Permission sets | `Claims_Base`, `Claims_Agent`; permission set group `Claims_Agent_Group`                                                            | 5.4        |
| Screens         | Warranty tab. Lightning app Warranty Claims. Warranties related list on the pump (Asset) page                                       | 7, 7.1     |
| Test helper     | `TestDataFactory` (`@IsTest`)                                                                                                       | 4.5        |

### 1.2 Warranty fields

| Label      | API name        | Type                                                                        | Required | Help text (shown to users)                                           |
| ---------- | --------------- | --------------------------------------------------------------------------- | -------- | -------------------------------------------------------------------- |
| Pump       | `Pump__c`       | Lookup(Asset), restrict delete                                              | Yes      | The pump this warranty covers.                                       |
| Start Date | `Start_Date__c` | Date                                                                        | Yes      | First day of cover.                                                  |
| End Date   | `End_Date__c`   | Date                                                                        | Yes      | Last day of cover. A pump that fails after this date is not covered. |
| Active     | `Is_Active__c`  | Formula (Checkbox): `AND(Start_Date__c <= TODAY(), End_Date__c >= TODAY())` | No       | Ticked while today is between the start and end dates.               |

The help text is the design's wording without the sentences about fields being fixed once the warranty is created, because the rules that fix them arrive in WC-3 (decision 3 in 4.1). WC-3 adds those sentences to the Pump, Start Date and End Date help text with the rules.

## 2. Acceptance criteria

Each criterion is checked by an automated test unless it says otherwise. "Agent" means a non-administrator user in the Service Agent role with `Claims_Agent_Group`. "Reader" means a non-administrator user with `Claims_Base` only.

### 2.1 Recording a warranty

1. An agent can create a warranty for a pump with a start date and an end date. It gets a name in the form `WTY-00001`.
2. A warranty can't be saved without a pump, a start date or an end date.
3. A warranty whose end date is before its start date is refused with "End date must be on or after the start date.", shown on End Date. This applies on create and on update.
4. A warranty whose end date equals its start date is accepted (one day of cover).
5. Active is ticked when today is on or between the start and end dates, including when today is the start date or the end date. It is clear when the warranty has ended (end date before today) or not yet started (start date after today).
6. A pump that has warranties can't be deleted.

### 2.2 No overlapping warranties for a pump (OQ-3)

7. A new warranty whose dates overlap another warranty for the same pump is refused with "This warranty's dates overlap another warranty for the same pump."
8. Dates overlap when each warranty starts on or before the other's end date. Because End Date is the last day of cover, a warranty that starts on the day another ends overlaps it. A warranty that starts the day after another ends does not.
9. Warranties for different pumps never conflict, whatever their dates.
10. Changing a warranty's pump, start date or end date so that it overlaps another warranty for its pump is refused with the same message.
11. A warranty is never compared with itself. Editing a warranty without changing its pump or dates does not run the check.
12. The check sees every warranty for the pump, whoever owns it and whatever the saving user can see. Checked by opening the Flow and confirming it runs in system context, not by a test: every user can read every warranty, so a test can't set up a warranty the saving user can't see. It becomes testable in WC-3, where claims are private.
13. Bulk: saving 200 warranties in one operation, spread over pumps with no overlaps and with several warranties sharing a pump, succeeds. A save in which two warranties for the same pump overlap each other is refused, even though neither existed before the save.

### 2.3 Access

14. Warranty's internal sharing default is Public Read Only, with Grant Access Using Hierarchies on. External sharing stays Private.
15. The role hierarchy exists as in design 5.2: Service Head at the top, Claims Manager and Finance Controller under it, Service Agent under Claims Manager.
16. Sharing rule `Agents_Edit_Warranties` gives the Service Agent role Read/Write on warranties owned by All Internal Users.
17. An agent can create a warranty, and can edit a warranty created by another user.
18. A reader can open and read warranties, including Active, but can't create or edit them.
19. `Claims_Base` grants: the Warranty Claims app, the Warranty tab, Read on Warranty, Read on `Is_Active__c`, and Read on Account and Asset.
20. `Claims_Agent` grants Create and Edit on Warranty. No permission set grants Delete on Warranty, View All or Modify All.
21. `Claims_Agent_Group` contains `Claims_Base` and `Claims_Agent`.
22. Pump, Start Date and End Date have no field permissions in any permission set, because they are required at field level. No profile changes.

### 2.4 Screens

23. The Warranty Claims Lightning app exists, for navigation only, with the tabs that exist after this story: Accounts, Assets, Warranties, Reports and Dashboards. Later stories add the Claims and Warranty Extensions tabs.
24. Warranties has its own tab.
25. The pump (Asset) page shows a Warranties related list with warranty name, Start Date, End Date and Active. (Manual check in the org; the Approved total column in the design's wireframe arrives with WC-3b.)
26. No Lightning page is made an org or app default.

### 2.5 Quality and delivery

27. The object and every field, the validation rule, the Flow and its elements have descriptions, except the Flow's Start element, which Salesforce doesn't allow to have one (4.4).
28. `TestDataFactory` is a small `@IsTest` helper that creates synthetic accounts, pumps and warranties for this and later stories. Tests use no existing org data.
29. Tests follow testing.md: positive, negative, boundary (equal dates, adjacent and touching warranties), bulk of 200, and permission cases for the agent and the reader.
30. Test users have the profile "Minimum Access - Salesforce", looked up by name, so all their access comes from the permission sets under test. A read-only query on 2026-12-07 confirmed the profile exists in `asoc`. If it is ever missing, tests use "Standard User" instead and rely on no profile to deny any access.
31. The Flow is deployed as Draft. Activating it is a separate step that needs authorisation naming the Flow and `asoc`. The delivery order is in 4.3.
32. Nothing in source contains record IDs, user names or org URLs.

## 3. Out of scope

From the design, built by later stories:

- `Total_Approved_Amount__c` and its Apex (WC-3b). `Extended_Months__c` (WC-8).
- Validation rules `Pump_Fixed`, `Start_Date_Fixed` and `End_Date_Changes_Only_By_Extension`, and custom permission `Correct_Warranty_Details` (WC-3).
- The claims check in `Warranty_AfterSave_Validate`: refusing a pump change on a warranty with claims (WC-3).
- `Claims_Manager`, `Claims_Manager_Group`, and Edit on Warranty for managers (WC-3). The finance and service-head groups (WC-4).
- Claim, Claim Part, Return Request and Warranty Extension, their tabs, and their entries in `Claims_Base` (WC-2 onwards).
- `Asset.Warranty_Excluded__c` (WC-3).
- Quote Extension and other actions on the warranty page (WC-8).
- The help text sentences saying Pump, Start Date and End Date are fixed once the warranty is created (WC-3, with the rules).

Not part of this build at all, or a separate authorised step:

- Assigning users to roles, permission sets or groups. Deploying a definition is not assigning it.
- Activating the Flow.
- Making any Lightning page an org or app default.
- Loading warranties or other data, including migrating Excel data (requirements section 9).
- Changes to Account or Asset other than adding the Warranties related list to the pump page. No new Asset fields, and the Asset object is never deployed as a whole.
- Relabelling Asset as Pump (OQ-23).

## 4. Points for review

### 4.1 Decisions (review of 2026-12-07)

1. **Overlap is inclusive of both ends** (criterion 8). Confirmed: End Date is the last day of cover, so the next warranty for a pump starts the day after the previous one ends.
2. **App tabs** (criterion 23). Agreed: WC-1 adds only the tabs that exist after it. Each later story adds the tab for the object it builds.
3. **Gap until WC-3.** Accepted: after this story, agents can still change a warranty's pump, start date and end date after creating it. The end-date and overlap checks still apply. The help text leaves out the sentences saying those fields are fixed once the warranty is created (1.2). WC-3 adds them with the rules.
4. **`Claims_Base` access** (criterion 19). Agreed: in WC-1 it grants Read on Warranty only among the custom objects, and each later story adds its own object. It always grants Read on Account and Asset, so access doesn't depend on profiles. This drops the design's "where profiles don't already grant it" (5.4), and the plan does not check profiles.

### 4.2 Org facts the plan must check (design section 12)

- The Custom Error element works in an after-save record-triggered Flow at this project's API version (68.0). The overlap check depends on it.
- Existing automation on Asset in the org (Flows, triggers, validation rules) that could affect tests creating pumps.
- Whether roles with these names already exist in the org.
- Which Asset page layout and Lightning record page are in use, so the related list goes on the right one.

### 4.3 Delivery order for the Flow (agreed 2026-12-07)

The overlap tests (criteria 7 to 13) exercise a record-triggered Flow, which runs only when active. With the Flow deployed as Draft, those tests can't pass in the org until it is activated. So the order is:

1. Deploy without running tests, after deployment is authorised.
2. Debug run of the Draft Flow.
3. Activation, once the user authorises it for the Flow and `asoc`.
4. Run the tests in the org.

A deployment validation that runs the overlap tests would fail while the Flow is inactive, so it is not used as a gate for this story.

### 4.4 Change after deployment validation (2026-12-08)

Criterion 27 no longer asks for a description on the Flow's Start element. Salesforce doesn't allow one: the deployment validation of 2026-12-08 rejected the Flow with "You can't set name, label or description on FlowStart". The Metadata API guide lists `description` among the fields Start inherits, so the limit was found only by validation. The entry condition is readable in the Start element's formula. Changed at the user's request; plan section 10 has the detail.
