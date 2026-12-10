Status: Approved

Approved: PO, 2026-12-10

# Warranty Claims: stories

Which story builds what. Moved unchanged on 2026-12-10 from section 10 of `projects/WC/design.md`. The business outcome of each story is in `projects/WC/requirements.md` section 10.

Each story still needs its own approved spec and plan before build (constitution principle 2).

History: 2026-12-10, section headings 1 to 4 and 6 added to match `templates/sdd-stories.md`. Structure only: no story, dependency or Status changed. How the columns map to the template is in `project.md`.

History: 2026-12-10, WC-2 row amended to add the Claims related list on the pump page (decision D1 below). Back to Draft for the PO's approval.

## 1. Stories

| Story | Builds                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          | Depends on       |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------- |
| WC-1  | Warranty object with Public Read Only sharing, its fields except the total, and `End_Date_After_Start_Date`. Role hierarchy. Sharing rule `Agents_Edit_Warranties`. Flow `Warranty_AfterSave_Validate`, with the overlap check. Warranties related list on the pump page. Warranty tab. The Warranty Claims app. `Claims_Base`, and `Claims_Agent` with its group, granting Warranty access. `TestDataFactory`.                                                                                                                                                                                                                 | None             |
| WC-2  | Claim object, Private sharing. Fields Pump, Warranty, Status, Failure Date, What Happened and Claim Amount. Its three validation rules. Quick action File Claim. `Claim_BeforeSave_SetWarranty`. Claim page with Files and path. Claims related list on the pump page. Claim access in `Claims_Agent`.                                                                                                                                                                                                                                                                                                                          | WC-1             |
| WC-3  | `Asset.Warranty_Excluded__c`. `Claims_Manager` and its group, created here with Edit on Asset and the exclusion flag. Claim fields Rejection Reason and Auto Rejected. `Claim_BeforeSave_AutoReject`. Validation rule `Status_New_Claim_Is_Draft`. Custom permission `Correct_Warranty_Details` and Edit on Warranty in `Claims_Manager`. Warranty validation rules `Pump_Fixed`, `Start_Date_Fixed` and `End_Date_Changes_Only_By_Extension`, the last without the extension condition. The claims check in `Warranty_AfterSave_Validate`.                                                                                     | WC-2             |
| WC-3b | `Warranty__c.Total_Approved_Amount__c`. `ClaimTrigger` with its after events, `ClaimTriggerHandler`, `WarrantyTotals`. Decision record for system mode.                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | WC-3             |
| WC-4  | `Claims_Setting__mdt` with limit, hours and business-hours name. Claims Business Hours (setup). Fields Submitted On, Decision Due, Decided On and Needs Finance Approval. `ClaimStatusRules` and `ClaimsSettings`, plus the before-update event. Approval process `Claim_Approval`, with Claim Amount in its entry criteria. Status validation rules for submit, approve, reject and recall. Queue `Finance_Controllers`. Sharing rule `Finance_High_Value_Claims`. `Claims_Manager` gains Edit on Claim, Status and Rejection Reason. Validation rule `Claim_Amount_Locked_After_Submit`. The finance and service-head groups. | WC-3b            |
| WC-5  | Claim Part object with part, quantity and stock fields, and validation rules `Part_Only_On_Approved_Claim` and `Quantity_At_Least_One`. Add Part and Check Stock Again actions. Named Credential and External Credential `Supplier`, with credentials entered manually. `Supplier_Calls_Per_Run__c` on `Claims_Setting__mdt`, with its validation rule. `SupplierClient` for availability. `ClaimPartTrigger` and its handler. `StockCheckJob`. `SupplierCalloutMock`. Decision record for job writes.                                                                                                                          | WC-2, WC-4       |
| WC-6  | Fields Missed Deadline, Late Notified On and Age (Days). Custom notification type `Claim_Late`. `Claim_Scheduled_FlagLate`. Report types, reports and the Service Head dashboard, without the return-request component.                                                                                                                                                                                                                                                                                                                                                                                                         | WC-4             |
| WC-7  | Fields `Claim_Part__c.Replaced__c` and `Claim__c.Closed_On__c`, with the → Closed rule in `ClaimStatusRules`. Custom permission `Close_Claims`. Close Claim quick action. Validation rules `Status_Close_Only_Approved` and `Status_Close_Needs_Permission`. Return Request object, with Resolved Manually and its validation rules. `Claim_AfterSave_CreateReturnRequests`. `SupplierClient` for returns. `ReturnRequestTrigger`, `ReturnRequestJob`, follow-up Tasks. Return-request report and dashboard component.                                                                                                          | WC-4, WC-5, WC-6 |
| WC-8  | Warranty Extension object, fields and validation rules. `Extension_Price_Band__mdt` and its records. Discount fields on `Claims_Setting__mdt`. `Warranty_Extension_BeforeSave_Price`. Quote Extension, Customer Accepted and Customer Declined actions. `Warranty_Extension_Discount_Approval`. `Warranty_Extension_AfterSave_ExtendWarranty`. `Warranty__c.Extended_Months__c`, set by that Flow, and the `Extended_Months__c` condition in `End_Date_Changes_Only_By_Extension`.                                                                                                                                              | WC-1, WC-4       |

Each story also adds every new field to `Claims_Base` in the same change, along with its tests per testing.md. Tests include negative, bulk (200 records), permission and repeated-run cases where they apply. Every callout is mocked.

## 2. Foundation stories

None: written before this template.

## 3. Coverage

None: written before this template.

## 4. Sizing notes

None: written before this template.

## 6. Questions and decisions

- D1, 2026-12-10, PO: the Claims related list on the pump page, shown in `projects/WC/design.md` 7.1, was in no story. It is added to WC-2, whose spec shows a pump's claims on its page (`projects/WC/WC-2-claims/spec.md`, criterion 38). No other story, dependency or key changes.
