Status: Approved

Approved: Architect, 2026-12-11

# Warranty Claims: solution design

This document describes how the Warranty Claims app is built in Salesforce: the data model, automation, security, supplier integration, screens, reporting and settings for all eight stories in `projects/WC/requirements.md`. Each story's spec and plan in `projects/WC/<KEY>-<name>/` takes its components from here and adds the build detail: object and field descriptions, exact metadata, and tests.

It was written against `docs/constitution.md` and the standards in `docs/standards/` (apex, flow, lwc, metadata, security, testing).

How to read it:

- **OQ-n** points to a question the requirements left open. Section 11 lists all 27, with the answers given on 2026-12-06.
- The design itself was written without checking the `asoc` org. Section 12 lists the org facts it depends on, and which of them the WC-2 build has since checked.

Decisions taken in review, 2026-12-06:

- **Warranty sharing:** Public Read Only. Service agents maintain warranties, with edit access through `Claims_Agent` and a sharing rule. There is no separate warranty permission set.
- **Claim status:** Status stays editable. Validation rules guard every move: submit, approve, reject, recall and close. Closing also needs the custom permission `Close_Claims`. The screen Flow for closing is dropped.
- **Supplier calls:** at most 10 calls per job run, held as an admin setting in custom metadata.
- **Open questions:** all 27 answered on 2026-12-06. The answers are in section 11 and applied throughout.

History: 2026-12-10, sections 5.7 and 14 added, and section 11's heading renamed from "Questions and answers", to match `templates/sdd-design.md`. Structure only: no design content, numbering or Status changed. How the rest maps to the template is in `project.md`.

History: 2026-12-10, amended for WC-2, from `projects/WC/WC-2-claims/spec.md` (Approved) and decision record `projects/WC/decisions/0003-claim-owner-fixed-except-reassign.md` (Approved), with two answers recorded only in `projects/WC/WC-2-claims/plan.md` (Draft), P3 and P6. Sections 2.4, 3, 4.1, 5.1, 5.4, 7, 7.1 to 7.3, 11, 12 and 13 changed; section 11 lists each change and two new questions. Back to Draft for the architect's approval, and approved again by the architect the same day.

History: 2026-12-11, amended from the findings of `projects/WC/WC-2-claims/build.md` (Draft; stopped at validation). Validation disproved section 2.4's assumption that the platform stops managers adding or removing a claim's photos (build.md section 5). The PO kept the rule (build.md Q3), and the architect chose Apex on file links to enforce it, in decision record `projects/WC/decisions/0004-claim-photos-only-by-editors.md` (Draft). Sections 1, 2.4, 4.1, 4.5, 11, 12 and 13 changed; section 11 lists each change and one new question. Back to Draft for the architect's approval. It can't be approved before 0004 is.

## Contents

1. [Design summary](#1-design-summary)
2. [Objects and fields](#2-objects-and-fields)
3. [Relationships](#3-relationships)
4. [Automation: Flow or Apex](#4-automation-flow-or-apex)
5. [Security model](#5-security-model)
6. [Supplier integration](#6-supplier-integration)
7. [Screens](#7-screens)
8. [Reporting](#8-reporting)
9. [Settings an admin can change](#9-settings-an-admin-can-change)
10. [Which story builds what](#10-which-story-builds-what)
11. [Questions and decisions](#11-questions-and-decisions)
12. [Org facts to verify](#12-org-facts-to-verify)
13. [Constitution check](#13-constitution-check)
14. [Volumes and limits](#14-volumes-and-limits)

## 1. Design summary

- Customers and pumps are the standard Account and Asset objects. Five custom objects hold the rest: Warranty, Claim, Claim Part, Return Request and Warranty Extension.
- Declarative first. The design uses quick actions, before-save and after-save Flows, one scheduled Flow, two approval processes, validation rules, and standard reports and a dashboard.
- Apex is used only where Flow cannot do the job well:
  - business-hours arithmetic for the 48-hour deadline;
  - warranty totals that must count claims the user cannot see;
  - the check that an approver's rejection carries a reason, because approval-process field updates skip validation rules (OQ-8);
  - supplier callouts that must never block a save;
  - stopping users who can only read a claim from adding or removing its photos, which the platform allows (0004).
- No custom Lightning Web Components. Agents use standard record pages and quick actions.
- Claims are private to the agent who files them and visible up the role hierarchy.
- Limits, hours and prices live in custom metadata and Business Hours. The supplier's address and key live in a Named Credential and an External Credential.

## 2. Objects and fields

"Required" means required at field level, which applies everywhere, including integrations. The design uses field-level required only where the record means nothing without the value (metadata.md). Other rules are validation rules or Apex checks.

Every object and field also gets a description when it is built. The help text below is what users see.

### 2.1 Account (Customer), standard

No new fields. The design uses Name.

### 2.2 Asset (Pump), standard

The design uses these standard fields: Name, SerialNumber, AccountId (the customer), InstallDate and Status. It adds one field.

| Label                  | API name               | Type                    | Help text                                                                                                                                           | Story |
| ---------------------- | ---------------------- | ----------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- | ----- |
| Excluded from Warranty | `Warranty_Excluded__c` | Checkbox, default false | Tick if this pump is excluded from warranty cover, for example because it was installed without approval. Claims for it are rejected automatically. | WC-3  |

Following CLAUDE.md, only the field file is deployed, never the whole Asset object. Claims managers set the flag; agents can only read it (OQ-1). There is no field for the reason (OQ-4).

### 2.3 Warranty (`Warranty__c`)

The period a pump is covered for. A pump can have several warranties over its life.

Record name: auto number `WTY-{00000}`. Story WC-1, except the total (WC-3b) and Months Added by Extensions (WC-8).

| Label                      | API name                   | Type                                                                        | Required | Help text                                                                                                                                                   | Set by                                                                                                              |
| -------------------------- | -------------------------- | --------------------------------------------------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Pump                       | `Pump__c`                  | Lookup(Asset)                                                               | Yes      | The pump this warranty covers. Fixed once the warranty is created; ask a claims manager to correct a mistake.                                               | Service agent, on create. Claims manager, to correct a mistake.                                                     |
| Start Date                 | `Start_Date__c`            | Date                                                                        | Yes      | First day of cover. Fixed once the warranty is created; ask a claims manager to correct a mistake.                                                          | Service agent, on create. Claims manager, to correct a mistake.                                                     |
| End Date                   | `End_Date__c`              | Date                                                                        | Yes      | Last day of cover. A pump that fails after this date is not covered. Changes only when an extension is accepted; ask a claims manager to correct a mistake. | Service agent, on create. Flow `Warranty_Extension_AfterSave_ExtendWarranty`. Claims manager, to correct a mistake. |
| Active                     | `Is_Active__c`             | Formula (Checkbox): `AND(Start_Date__c <= TODAY(), End_Date__c >= TODAY())` | No       | Ticked while today is between the start and end dates.                                                                                                      | Formula                                                                                                             |
| Months Added by Extensions | `Extended_Months__c`       | Number(4,0), default 0                                                      | No       | Total months that accepted extensions have added to the End Date. Set automatically.                                                                        | Flow `Warranty_Extension_AfterSave_ExtendWarranty`                                                                  |
| Approved Claims Total      | `Total_Approved_Amount__c` | Currency(16,2)                                                              | No       | Total amount of this warranty's approved and closed claims, whoever owns them. Calculated automatically.                                                    | Apex `WarrantyTotals`                                                                                               |

Validation rules:

| Rule                                 | Condition                                                                                                    | Message, shown on the field it names                                                                | Story                                              |
| ------------------------------------ | ------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------- | -------------------------------------------------- |
| `End_Date_After_Start_Date`          | `End_Date__c < Start_Date__c`                                                                                | End date must be on or after the start date.                                                        | WC-1                                               |
| `Pump_Fixed`                         | `AND(ISCHANGED(Pump__c), NOT($Permission.Correct_Warranty_Details))`                                         | Only a claims manager can change the pump, to correct a mistake.                                    | WC-3                                               |
| `Start_Date_Fixed`                   | `AND(ISCHANGED(Start_Date__c), NOT($Permission.Correct_Warranty_Details))`                                   | Only a claims manager can change the start date, to correct a mistake.                              | WC-3                                               |
| `End_Date_Changes_Only_By_Extension` | `AND(ISCHANGED(End_Date__c), NOT(ISCHANGED(Extended_Months__c)), NOT($Permission.Correct_Warranty_Details))` | The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake. | WC-3; WC-8 adds the `Extended_Months__c` condition |

Warranties for the same pump must not overlap (OQ-3), and a warranty's pump can't change once it has claims. A validation rule can't see other records, so the after-save Flow `Warranty_AfterSave_Validate` checks both and blocks the save instead (4.3).

Once a warranty is created, its pump and start date are fixed, and its end date changes only when an extension is accepted. A claims manager can correct any of the three when it was entered by mistake (OQ-20, OQ-22). `ISCHANGED` is false on create, so agents enter all three freely when they create the warranty. Afterwards the three rules above apply:

- Field-level security can't do this. Pump, Start Date and End Date are all required at field level, so they take no field permissions, and agents must enter them on create.
- Claims managers hold the custom permission `Correct_Warranty_Details`, which all three rules accept.
- Validation rules also run on Flow updates, and `$Permission` there belongs to the agent who accepted the extension. So `Warranty_Extension_AfterSave_ExtendWarranty` adds the extension's months to `Extended_Months__c` in the same update as the End Date, and the End Date rule lets a change through when that field changes too. No permission set grants Edit on `Extended_Months__c`, so only the Flow can take this path.
- A manager's correction is still checked by `End_Date_After_Start_Date`, and by `Warranty_AfterSave_Validate` for overlaps.
- A manager can correct the pump only while the warranty has no claims. Once a claim exists, `Warranty_AfterSave_Validate` refuses the change, so claims never end up pointing at a warranty for another pump. A warranty recorded against the wrong pump after claims were filed stays as it is; record a new warranty for the right pump.

### 2.4 Claim (`Claim__c`)

One request to repair one pump under warranty.

Record name: auto number `CLM-{00000}`.

| Label                  | API name                    | Type                                                                         | Required | Help text                                                                                                                                                       | Set by                                                                           | Story |
| ---------------------- | --------------------------- | ---------------------------------------------------------------------------- | -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- | ----- |
| Pump                   | `Pump__c`                   | Lookup(Asset)                                                                | Yes      | The pump that broke.                                                                                                                                            | Quick action on the pump page; the agent, on a Draft claim, to correct a mistake | WC-2  |
| Warranty               | `Warranty__c`               | Lookup(Warranty)                                                             | No       | The pump's warranty for this failure. Filled in automatically when you save.                                                                                    | Flow `Claim_BeforeSave_SetWarranty`                                              | WC-2  |
| Status                 | `Status__c`                 | Picklist, restricted: Draft (default), Submitted, Approved, Closed, Rejected | No       | Where the claim is in the process. Use Submit for Approval and Recall to move it. Approvers approve or reject it, and a claims manager closes it once approved. | Approval process, auto-reject Flow, or claims manager (4.2)                      | WC-2  |
| Failure Date           | `Failure_Date__c`           | Date                                                                         | Yes      | The date the pump failed. Used to check warranty cover. The warranty is filled in when you save.                                                                | Agent                                                                            | WC-2  |
| What Happened          | `Failure_Description__c`    | Long Text Area(5000)                                                         | No       | What the customer reported and what you found.                                                                                                                  | Agent                                                                            | WC-2  |
| Claim Amount           | `Claim_Amount__c`           | Currency(16,2)                                                               | No       | Expected cost of the repair. Needed before you submit, and can't change after that. Claims above the approval limit also need the finance controller.           | Agent (OQ-5)                                                                     | WC-2  |
| Rejection Reason       | `Rejection_Reason__c`       | Text Area(255)                                                               | No       | Why the claim was rejected. Filled in automatically for ineligible claims; the approver enters it when rejecting.                                               | Flow, or approver (OQ-8)                                                         | WC-3  |
| Auto Rejected          | `Auto_Rejected__c`          | Checkbox, default false                                                      | No       | Ticked when the claim was rejected automatically because it wasn't eligible.                                                                                    | Flow `Claim_BeforeSave_AutoReject`                                               | WC-3  |
| Submitted On           | `Submitted_On__c`           | Date/Time                                                                    | No       | When the claim was submitted. The 48-hour clock starts here.                                                                                                    | Apex                                                                             | WC-4  |
| Decision Due           | `Decision_Due__c`           | Date/Time                                                                    | No       | Deadline for the approval decision, counted in business hours from submission.                                                                                  | Apex                                                                             | WC-4  |
| Decided On             | `Decided_On__c`             | Date/Time                                                                    | No       | When the claim was finally approved or rejected.                                                                                                                | Apex                                                                             | WC-4  |
| Needs Finance Approval | `Needs_Finance_Approval__c` | Checkbox, default false                                                      | No       | Ticked at submission when the claim amount is above the approval limit.                                                                                         | Apex                                                                             | WC-4  |
| Missed Deadline        | `Missed_Deadline__c`        | Formula (Checkbox), see below                                                | No       | Ticked when the decision came after the deadline, or is still pending after it.                                                                                 | Formula                                                                          | WC-6  |
| Late Notified On       | `Late_Notified_On__c`       | Date/Time                                                                    | No       | When the owner and their manager were told the claim is late. They are told once.                                                                               | Flow `Claim_Scheduled_FlagLate`                                                  | WC-6  |
| Age (Days)             | `Age_Days__c`               | Formula (Number, 0 decimals): `TODAY() - DATEVALUE(CreatedDate)`             | No       | Days since the claim was filed.                                                                                                                                 | Formula                                                                          | WC-6  |
| Closed On              | `Closed_On__c`              | Date/Time                                                                    | No       | When the claim was closed.                                                                                                                                      | Apex                                                                             | WC-7  |

`Missed_Deadline__c` formula, with blanks handled explicitly:

```text
AND(
  NOT(ISBLANK(Decision_Due__c)),
  OR(
    AND(ISBLANK(Decided_On__c), ISPICKVAL(Status__c, "Submitted"), NOW() > Decision_Due__c),
    AND(NOT(ISBLANK(Decided_On__c)), Decided_On__c > Decision_Due__c)
  )
)
```

Photos are standard Files attached to the claim, so there is no photo field. They are optional, and any file type is accepted (OQ-6). They are added on the claim's page once the claim is saved. Only users who can edit the claim add or remove its photos, and whoever uploaded a photo can remove it. Everyone else who can see the claim, such as claims managers, the service head and read-only users, can view its photos but can't add or remove them (WC-2 spec rule 8, as the PO confirmed in WC-2 build Q3). The platform alone doesn't do this: the WC-2 build showed that a manager who can only read a claim can attach a file to it and unlink another user's file from it (section 12). So Apex on `ContentDocumentLink` refuses any link added to or removed from a claim by a user without edit access to it (4.1, 4.5, 0004). Because managers get Edit on Claim from WC-4 (5.4), they can add and remove photos on their team's claims from then on.

The Status values are in the order the path shows them, with Rejected last, because a path can't show a branch (WC-2 spec criterion 29).

Validation rules:

| Rule                               | Condition                                                                         | Message, shown on the field                                                                                    | Story |
| ---------------------------------- | --------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- | ----- |
| `Failure_Date_Not_In_Future`       | `Failure_Date__c > TODAY()`                                                       | The failure date can't be in the future.                                                                       | WC-2  |
| `Claim_Amount_Positive`            | `AND(NOT(ISBLANK(Claim_Amount__c)), Claim_Amount__c <= 0)`                        | Enter a claim amount greater than zero.                                                                        | WC-2  |
| `Warranty_Matches_Pump`            | `AND(NOT(ISBLANK(Warranty__c)), Warranty__r.Pump__c <> Pump__c)`                  | The warranty must belong to the claim's pump.                                                                  | WC-2  |
| `Claim_Amount_Locked_After_Submit` | `AND(ISCHANGED(Claim_Amount__c), NOT(ISPICKVAL(PRIORVALUE(Status__c), "Draft")))` | The claim amount can't change after the claim is submitted.                                                    | WC-4  |
| `Owner_Fixed`                      | `AND(ISCHANGED(OwnerId), NOT($Permission.Reassign_Claims))`                       | A claim stays with the agent who filed it. Shown at the top of the page: the owner is not a field on the form. | WC-2  |

`Owner_Fixed` keeps each claim with the agent who filed it (WC-2 spec rule 9). `ISCHANGED` is false on create, so the filing agent becomes the owner as usual. Without it, the owner and the managers above the owner could hand the claim to someone else. Only holders of the custom permission `Reassign_Claims` (5.4), who are administrators, can move a claim to another owner, for example when an agent leaves. The new owner should be a service agent; the system doesn't check it. Decision record `projects/WC/decisions/0003-claim-owner-fixed-except-reassign.md` records the choice; it departs from this design as approved on 2026-12-06.

The validation rules that guard status moves are in 4.2.

### 2.5 Claim Part (`Claim_Part__c`)

A part the repair needs. One claim can need several parts.

Record name: auto number `CP-{00000}`.

| Label             | API name               | Type                                                                | Required | Help text                                                                                                   | Set by                   | Story |
| ----------------- | ---------------------- | ------------------------------------------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------- | ------------------------ | ----- |
| Claim             | `Claim__c`             | Master-Detail(Claim)                                                | Yes      | The claim this part is for.                                                                                 | Agent                    | WC-5  |
| Part Number       | `Part_Number__c`       | Text(40)                                                            | Yes      | The supplier's part number. Stock is checked with the supplier after you save.                              | Agent                    | WC-5  |
| Quantity          | `Quantity__c`          | Number(3,0), default 1                                              | Yes      | Units of this part the repair needs. The part is in stock when the supplier has at least this many.         | Agent                    | WC-5  |
| Check Stock Again | `Recheck_Stock__c`     | Checkbox, default false                                             | No       | Set by the Check Stock Again action to run the stock check again. Cleared automatically.                    | Check Stock Again action | WC-5  |
| Stock Status      | `Stock_Status__c`      | Picklist, restricted: Pending, In Stock, Out of Stock, Check Failed | No       | Result of the supplier stock check. Pending means the check is still running.                               | Apex                     | WC-5  |
| Units Available   | `Units_Available__c`   | Number(9,0)                                                         | No       | Units the supplier reported in stock at the last check.                                                     | Apex                     | WC-5  |
| Stock Checked On  | `Stock_Checked_On__c`  | Date/Time                                                           | No       | When the supplier last answered the stock check.                                                            | Apex                     | WC-5  |
| Stock Check Error | `Stock_Check_Error__c` | Text(255)                                                           | No       | Why the last stock check failed.                                                                            | Apex                     | WC-5  |
| Replaced          | `Replaced__c`          | Checkbox, default false                                             | No       | Tick when this part was actually replaced. Closing the claim sends a return request for each replaced part. | Agent                    | WC-7  |

"In stock" means the supplier has at least Quantity units available (OQ-14).

Validation rules:

| Rule                          | Condition                                                      | Message                                       | Story |
| ----------------------------- | -------------------------------------------------------------- | --------------------------------------------- | ----- |
| `Part_Only_On_Approved_Claim` | `AND(ISNEW(), NOT(ISPICKVAL(Claim__r.Status__c, "Approved")))` | Parts can be added only to an approved claim. | WC-5  |
| `Quantity_At_Least_One`       | `Quantity__c < 1`                                              | Enter a quantity of at least 1.               | WC-5  |

### 2.6 Return Request (`Return_Request__c`)

A request to send one replaced, faulty part back to its supplier.

Record name: auto number `RR-{00000}`. Story WC-7.

| Label            | API name              | Type                                                                                            | Required | Help text                                                                                                                                                                                                                                   | Set by                                 |
| ---------------- | --------------------- | ----------------------------------------------------------------------------------------------- | -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------- |
| Claim Part       | `Claim_Part__c`       | Master-Detail(Claim Part)                                                                       | Yes      | The replaced part being returned.                                                                                                                                                                                                           | Flow                                   |
| Status           | `Status__c`           | Picklist, restricted: Pending (default), Accepted, Supplier Rejected, Failed, Resolved Manually | No       | Pending: not yet answered. Accepted: the supplier gave a return reference. Supplier Rejected or Failed: the claim owner has a follow-up task. Resolved Manually: the claim owner sorted it out with the supplier and entered the reference. | Apex; the agent sets Resolved Manually |
| Return Reference | `Return_Reference__c` | Text(80)                                                                                        | No       | The supplier's reference for this return. Enter it by hand when you resolve a failed request.                                                                                                                                               | Apex, or the agent                     |
| Sent On          | `Sent_On__c`          | Date/Time                                                                                       | No       | When the request was sent to the supplier, whatever the answer.                                                                                                                                                                             | Apex                                   |
| Last Error       | `Last_Error__c`       | Text(255)                                                                                       | No       | Why the supplier rejected the request, or why it could not be sent.                                                                                                                                                                         | Apex                                   |

After a failure, the claim owner follows up with the supplier, then sets the request to Resolved Manually and enters the supplier's reference (OQ-16).

Validation rules:

| Rule                            | Condition                                                                                                                                                                                                                                                             | Message                                                                                         |
| ------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| `Return_Status_Moves`           | `AND(ISCHANGED(Status__c), NOT(AND(ISPICKVAL(PRIORVALUE(Status__c), "Pending"), ISCHANGED(Sent_On__c))), NOT(AND(OR(ISPICKVAL(PRIORVALUE(Status__c), "Failed"), ISPICKVAL(PRIORVALUE(Status__c), "Supplier Rejected")), ISPICKVAL(Status__c, "Resolved Manually"))))` | Only a failed or rejected return request can be changed by hand, and only to Resolved Manually. |
| `Resolved_Needs_Reference`      | `AND(ISPICKVAL(Status__c, "Resolved Manually"), ISBLANK(Return_Reference__c))`                                                                                                                                                                                        | Enter the supplier's return reference.                                                          |
| `Reference_Changes_With_Status` | `AND(ISCHANGED(Return_Reference__c), NOT(ISCHANGED(Status__c)))`                                                                                                                                                                                                      | The return reference can only be entered when the status changes.                               |

The first rule lets the job's own moves through: only the job sets Sent On, and users can't edit that field.

### 2.7 Warranty Extension (`Warranty_Extension__c`)

Extra cover sold for a pump before its warranty ends.

Record name: auto number `EXT-{00000}`. Story WC-8.

| Label                 | API name                   | Type                                                                                                                                 | Required | Help text                                                                                                                                                    | Set by                                                |
| --------------------- | -------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ | -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------- |
| Warranty              | `Warranty__c`              | Lookup(Warranty)                                                                                                                     | Yes      | The active warranty being extended.                                                                                                                          | Quick action on the warranty page                     |
| Months                | `Months__c`                | Picklist, restricted: 12, 24                                                                                                         | Yes      | Length of the extension.                                                                                                                                     | Agent                                                 |
| Pump Age (Years)      | `Pump_Age_Years__c`        | Number(2,0)                                                                                                                          | No       | The pump's age in whole years when the extension was quoted. Sets the monthly price.                                                                         | Flow `Warranty_Extension_BeforeSave_Price`            |
| Monthly Price         | `Monthly_Price__c`         | Currency(16,2)                                                                                                                       | No       | Price per month for this pump's age, from the current price list.                                                                                            | Flow                                                  |
| Price Before Discount | `Price_Before_Discount__c` | Formula (Currency): `Monthly_Price__c * VALUE(TEXT(Months__c))`                                                                      | No       | Monthly price times the number of months.                                                                                                                    | Formula                                               |
| Discount (%)          | `Discount_Percent__c`      | Percent(3,1), default 0                                                                                                              | No       | Discount on the price. Above the agent limit your manager must approve, and there is a maximum.                                                              | Agent                                                 |
| Price                 | `Price__c`                 | Formula (Currency): `Price_Before_Discount__c * (1 - BLANKVALUE(Discount_Percent__c, 0))`                                            | No       | Price after discount.                                                                                                                                        | Formula                                               |
| Needs Approval        | `Needs_Approval__c`        | Formula (Checkbox): `BLANKVALUE(Discount_Percent__c, 0) > $CustomMetadata.Claims_Setting__mdt.Default.Max_Agent_Discount_Percent__c` | No       | Ticked when the discount is above the limit an agent can give alone.                                                                                         | Formula                                               |
| Status                | `Status__c`                | Picklist, restricted: Quoted (default), Pending Approval, Approved, Rejected, Accepted, Declined                                     | No       | Quoted to Rejected follow the approval process. Once the price is final, record the customer's answer, Accepted or Declined. Accepting extends the warranty. | Approval process; the agent sets Accepted or Declined |

Validation rules:

| Rule                               | Condition                                                                                                                                                                     | Message                                                                    |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| `Discount_Not_Negative`            | `Discount_Percent__c < 0`                                                                                                                                                     | The discount can't be negative.                                            |
| `Discount_Within_Maximum`          | `Discount_Percent__c > $CustomMetadata.Claims_Setting__mdt.Default.Max_Discount_Percent__c`                                                                                   | The discount is above the maximum allowed.                                 |
| `Warranty_Must_Be_Active`          | `AND(ISNEW(), NOT(Warranty__r.Is_Active__c))`                                                                                                                                 | Extensions can only be sold while the warranty is active.                  |
| `Pump_Install_Date_Required`       | `ISBLANK(Warranty__r.Pump__r.InstallDate)`                                                                                                                                    | Add the pump's install date before quoting an extension.                   |
| `Price_Available`                  | `AND(NOT(ISBLANK(Warranty__r.Pump__r.InstallDate)), ISBLANK(Monthly_Price__c))`                                                                                               | Extensions aren't offered for a pump of this age.                          |
| `Ext_New_Is_Quoted`                | `AND(ISNEW(), NOT(ISPICKVAL(Status__c, "Quoted")))`                                                                                                                           | A new extension starts as Quoted.                                          |
| `Ext_Approval_Moves_By_Process`    | `AND(ISCHANGED(Status__c), OR(ISPICKVAL(Status__c, "Quoted"), ISPICKVAL(Status__c, "Pending Approval"), ISPICKVAL(Status__c, "Approved"), ISPICKVAL(Status__c, "Rejected")))` | Use Submit for Approval. Only the approval process sets this status.       |
| `Ext_Accept_Only_When_Approved`    | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Accepted"), NOT(ISPICKVAL(PRIORVALUE(Status__c), "Approved")))`                                                              | An extension can be accepted only once its price is final.                 |
| `Ext_Accept_Needs_Active_Warranty` | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Accepted"), NOT(Warranty__r.Is_Active__c))`                                                                                  | The warranty has ended, so this extension can't be sold. Mark it Declined. |
| `Ext_Decline_Only_Open`            | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Declined"), NOT(OR(ISPICKVAL(PRIORVALUE(Status__c), "Quoted"), ISPICKVAL(PRIORVALUE(Status__c), "Approved"))))`              | Only a quoted or approved extension can be declined.                       |
| `Ext_Terms_Fixed_After_Quote`      | `AND(NOT(ISNEW()), OR(ISCHANGED(Months__c), ISCHANGED(Discount_Percent__c)), NOT(ISPICKVAL(PRIORVALUE(Status__c), "Quoted")))`                                                | The months and discount can't change once the quote is submitted.          |

Approval-process moves skip these rules, as on Claim (4.2). The price is final once the extension is Approved, which also covers a discount within the agent limit, because the approval process approves those at once. Accepted and Declined are final.

Pump age is measured in whole years from the pump's Install Date to the quote date, and a missing install date blocks the quote (OQ-21). The warranty must be active when the extension is quoted and again when it is accepted (OQ-22). Quotes don't expire. Accepting an extension moves the warranty's End Date out by its months, and several accepted extensions stack (OQ-20, 4.3).

## 3. Relationships

```text
Account (Customer)
 └─< Asset (Pump)                         standard Asset.AccountId
      ├─< Warranty__c                     lookup, required, restrict delete
      │    ├─< Claim__c.Warranty__c       lookup, optional, restrict delete
      │    └─< Warranty_Extension__c      lookup, required, restrict delete
      └─< Claim__c.Pump__c                lookup, required, restrict delete
           └─< Claim_Part__c              master-detail
                └─< Return_Request__c     master-detail
```

| Child field                         | Parent     | Type          | Required | Delete behaviour   | Why                                                                                                                                                                                                                                                                                                                                                                             |
| ----------------------------------- | ---------- | ------------- | -------- | ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Warranty__c.Pump__c`               | Asset      | Lookup        | Yes      | Restrict           | A warranty is meaningless without its pump, so the field is required. A master-detail would delete the pump's warranties with it, and claims would lose their warranty. Restrict delete keeps that history. The warranty total is calculated in Apex (4.5), so no roll-up summary is needed.                                                                                    |
| `Claim__c.Pump__c`                  | Asset      | Lookup        | Yes      | Restrict           | Each claim has one owner and is private to that owner. A detail record has no owner and shares its master's access, which would show every claim to everyone who can see the pump. Restrict delete stops a pump with claims from being deleted.                                                                                                                                 |
| `Claim__c.Warranty__c`              | Warranty   | Lookup        | No       | Restrict           | A pump can have no warranty, which is itself a rejection reason, so the field is optional. It is a lookup rather than master-detail because claims have their own owners. For the same reason there is no roll-up summary: the approved total is calculated in Apex.                                                                                                            |
| `Claim_Part__c.Claim__c`            | Claim      | Master-detail | Yes      | Cascade (platform) | A part exists only within its claim and should be visible to exactly the people who can see the claim. Reparenting is off. No persona can delete claims (5.4), so cascade delete is not reachable by them. Administrators can delete claims through their profile, an accepted exception (WC-2 spec rule 11), and deleting a claim deletes its parts and their return requests. |
| `Return_Request__c.Claim_Part__c`   | Claim Part | Master-detail | Yes      | Cascade (platform) | One return request per replaced part, with access following the claim. Reports go from claim through part to return request. Reparenting is off.                                                                                                                                                                                                                                |
| `Warranty_Extension__c.Warranty__c` | Warranty   | Lookup        | Yes      | Restrict           | An extension needs its own owner, the agent who sells it, for private sharing (OQ-19) and for routing approval to that agent's manager. Restrict delete keeps the sales history.                                                                                                                                                                                                |

## 4. Automation: Flow or Apex

### 4.1 Who owns what

Each responsibility has one owner (constitution principle 4).

| Responsibility                                                                                | Owner                                                                                  | Why this mechanism                                                                                                                                                                                                                              | Story            |
| --------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------- |
| Keep a pump's warranties from overlapping, and refuse a pump change on a warranty with claims | After-save Flow `Warranty_AfterSave_Validate`                                          | A validation rule can't see other records. Running after save, the Flow also sees warranties saved in the same transaction, so a bulk load can't slip an overlap through.                                                                       | WC-1, WC-3       |
| Fill the pump on a new claim                                                                  | Quick action `Asset.File_Claim`, with Pump set from the page                           | Standard. No automation needed.                                                                                                                                                                                                                 | WC-2             |
| Fill the claim's warranty                                                                     | Before-save Flow `Claim_BeforeSave_SetWarranty`                                        | Sets a field on the record being saved after one lookup query. This is the simplest kind of Flow.                                                                                                                                               | WC-2             |
| Keep each claim with the agent who filed it                                                   | Validation rule `Owner_Fixed`, with custom permission `Reassign_Claims` (2.4, 0003)    | Declarative, and holds for every route that saves the record. Leaving Change Owner off the claim page is usability only.                                                                                                                        | WC-2             |
| Only users who can edit a claim add or remove its photos                                      | Apex: `ContentDocumentLinkTrigger`, `ClaimFileRules` (2.4, 0004)                       | The platform lets a user who can only read a record attach and unlink files. A validation rule can't run on file links, and a Flow is not known to read the user's edit access (0004, options). Holds for every route, not only the claim page. | WC-2             |
| Reject ineligible claims with a reason                                                        | Before-save Flow `Claim_BeforeSave_AutoReject`                                         | Field comparisons on the record being saved.                                                                                                                                                                                                    | WC-3             |
| Keep each warranty's approved total                                                           | Apex: `ClaimTrigger` and `WarrantyTotals`                                              | The total must count claims the running user cannot see. It must also react to delete, undelete and a claim moving to another warranty, and record-triggered Flows do not run on undelete. Same pattern as apex.md.                             | WC-3b            |
| Route claim approvals, lock the claim, allow recall, keep history                             | Approval process `Claim_Approval`                                                      | Standard. Records who approved, which is a goal in the requirements.                                                                                                                                                                            | WC-4             |
| Claim timestamps, decision deadline and finance flag                                          | Apex: `ClaimTrigger`, `ClaimStatusRules`                                               | Adding business hours needs `BusinessHours.add`, which Flow and formulas lack. The logic must also run on approval-process field updates.                                                                                                       | WC-4, WC-7       |
| Guard status moves: submit, approve, reject, recall and close                                 | Validation rules (4.2) and custom permission `Close_Claims`                            | Declarative. The rules block a move made by editing Status. Approval-process moves don't run validation rules, so they pass.                                                                                                                    | WC-3, WC-4, WC-7 |
| Claim Amount present before submitting                                                        | Entry criteria of `Claim_Approval`                                                     | Validation rules can't see an approval submission.                                                                                                                                                                                              | WC-4             |
| Reason present when an approver rejects                                                       | Apex: `ClaimStatusRules` (OQ-8)                                                        | Validation rules can't see an approval rejection.                                                                                                                                                                                               | WC-4             |
| Flag late claims and notify, once                                                             | Scheduled Flow `Claim_Scheduled_FlagLate`                                              | Time-based work with a simple filter and small volume.                                                                                                                                                                                          | WC-6             |
| Check part stock with the supplier                                                            | Apex: `ClaimPartTrigger`, `StockCheckJob`, `SupplierClient`                            | A callout must run after the save commits and must never make the agent wait.                                                                                                                                                                   | WC-5             |
| Close an approved claim                                                                       | Claims manager sets Status to Closed, through the Close Claim quick action or the path | A standard edit, guarded by validation rules and `Close_Claims`.                                                                                                                                                                                | WC-7             |
| Create one return request per replaced part                                                   | After-save Flow `Claim_AfterSave_CreateReturnRequests`                                 | Creates related records in bulk, the pattern flow.md describes.                                                                                                                                                                                 | WC-7             |
| Send return requests and create follow-up tasks                                               | Apex: `ReturnRequestTrigger`, `ReturnRequestJob`, `SupplierClient`                     | Callout after commit.                                                                                                                                                                                                                           | WC-7             |
| Price an extension                                                                            | Before-save Flow `Warranty_Extension_BeforeSave_Price`                                 | Reads a price band from custom metadata and sets fields on the record being saved.                                                                                                                                                              | WC-8             |
| Approve extension discounts above the agent limit                                             | Approval process `Warranty_Extension_Discount_Approval`                                | Standard.                                                                                                                                                                                                                                       | WC-8             |
| Extend the warranty when the customer accepts                                                 | After-save Flow `Warranty_Extension_AfterSave_ExtendWarranty`                          | Updates one related record on a status move.                                                                                                                                                                                                    | WC-8             |
| Data rules on single records                                                                  | Validation rules (section 2)                                                           | Declarative.                                                                                                                                                                                                                                    | per object       |

### 4.2 Claim status moves

Status is editable for claims managers, who need it to close claims (5.4). Agents can only read it, because every move an agent makes goes through the approval buttons. Validation rules guard every move, whoever makes it.

One platform behaviour shapes these rules: approval-process field updates don't run validation rules. So a move made through the approval process (submit, approve, reject or recall) passes the rules, and the same move made by editing Status is blocked. The rules depend on this behaviour, so section 12 lists it to prove first in WC-4.

| Move                 | Who                                                     | Mechanism                                                 | Guard                                                                                                        |
| -------------------- | ------------------------------------------------------- | --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| (new) → Draft        | Agent files the claim                                   | Quick action. Draft is the default value.                 | `Status_New_Claim_Is_Draft`                                                                                  |
| Draft → Rejected     | System                                                  | `Claim_BeforeSave_AutoReject`, which also sets the reason | `Status_Reject_Only_By_Process` lets it through because the Flow also ticks Auto Rejected                    |
| Draft → Submitted    | Agent                                                   | Submit for Approval                                       | `Status_Submit_Only_By_Process` blocks the move by hand. The approval entry criteria require a Claim Amount. |
| Submitted → Draft    | Agent                                                   | Recall                                                    | `Status_Recall_Only_By_Process` blocks the move by hand                                                      |
| Submitted → Approved | Claims manager, plus finance controller above the limit | Approve                                                   | `Status_Approve_Only_By_Process` blocks the move by hand                                                     |
| Submitted → Rejected | Claims manager or finance controller                    | Reject                                                    | `Status_Reject_Only_By_Process` blocks the move by hand. Apex requires a reason (OQ-8).                      |
| Approved → Closed    | Claims manager                                          | Close Claim quick action, or the path on the claim page   | `Status_Close_Only_Approved` and `Status_Close_Needs_Permission`                                             |

Validation rules on Claim. Each message shows on the Status field.

| Rule                             | Move      | Condition                                                                                                                            | Message                                                | Story |
| -------------------------------- | --------- | ------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------ | ----- |
| `Status_New_Claim_Is_Draft`      | New claim | `AND(ISNEW(), NOT(ISPICKVAL(Status__c, "Draft")), NOT(AND(ISPICKVAL(Status__c, "Rejected"), Auto_Rejected__c)))`                     | A new claim starts as Draft.                           | WC-3  |
| `Status_Submit_Only_By_Process`  | Submit    | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Submitted"))`                                                                       | Use Submit for Approval to submit a claim.             | WC-4  |
| `Status_Approve_Only_By_Process` | Approve   | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Approved"))`                                                                        | Claims are approved through the approval process.      | WC-4  |
| `Status_Reject_Only_By_Process`  | Reject    | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Rejected"), NOT(AND(ISPICKVAL(PRIORVALUE(Status__c), "Draft"), Auto_Rejected__c)))` | Reject a submitted claim through the approval process. | WC-4  |
| `Status_Recall_Only_By_Process`  | Recall    | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Draft"))`                                                                           | Use Recall to take a submitted claim back to Draft.    | WC-4  |
| `Status_Close_Only_Approved`     | Close     | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Closed"), NOT(ISPICKVAL(PRIORVALUE(Status__c), "Approved")))`                       | Only an approved claim can be closed.                  | WC-7  |
| `Status_Close_Needs_Permission`  | Close     | `AND(ISCHANGED(Status__c), ISPICKVAL(Status__c, "Closed"), NOT($Permission.Close_Claims))`                                           | Only a claims manager can close a claim.               | WC-7  |

Validation rules run after before-save Flows, so they see the automatic rejection as part of the user's own save. The Flow therefore also ticks Auto Rejected, a field no user can edit, and the rules let a claim reach Rejected outside the approval process only when it is ticked (OQ-27).

Notes on the rules:

- Rejected and Closed are final. No rule lets a claim leave either status by hand, and no approval action does. To try again, the agent files a new claim (OQ-10).
- A validation rule can't require a reason when an approver rejects, because the approval process skips the rules. `ClaimStatusRules` checks it instead (OQ-8).

When Apex sees a transition in a before-update trigger, it sets these fields:

| Transition                       | Fields set                                                                                                                                                                                                                                                             |
| -------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| → Submitted                      | `Submitted_On__c` = now. `Decision_Due__c` = `BusinessHours.add(<Claims Business Hours>, now, 48 h)`. `Needs_Finance_Approval__c` = amount above the approval limit. `Late_Notified_On__c` is cleared, so a resubmitted claim that runs late is notified again (OQ-9). |
| Submitted → Draft (recall)       | `Submitted_On__c` and `Decision_Due__c` are cleared, so the clock restarts on resubmission (OQ-9).                                                                                                                                                                     |
| Submitted → Approved or Rejected | `Decided_On__c` = now.                                                                                                                                                                                                                                                 |
| → Closed                         | `Closed_On__c` = now.                                                                                                                                                                                                                                                  |

The approval limit is recorded at submission rather than as a formula for two reasons. A changed limit then affects only new submissions, and the finance sharing rule (5.3) can filter on the field, which criteria-based sharing rules cannot do with formula fields.

### 4.3 Flows

All Flows follow flow.md:

- names follow `<Object>_<BeforeSave|AfterSave|Scheduled|Screen>_<Purpose>`;
- no data operations inside loops;
- entry conditions filter on transitions;
- each Flow is deployed as Draft, and activation is a separate, authorised step.

| Flow                                          | Type and trigger                                                    | Entry conditions                                                                  | What it does                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              | Run context                                    | Story                            |
| --------------------------------------------- | ------------------------------------------------------------------- | --------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------- | -------------------------------- |
| `Warranty_AfterSave_Validate`                 | Record-triggered, after save, create and update                     | The record is new, or Pump, Start Date or End Date changed.                       | Two checks, each stopping the save with a Custom Error element. (1) Overlap: gets the pump's other warranties whose dates overlap this one, and if there are any, fails with "This warranty's dates overlap another warranty for the same pump." Running after save means it also sees warranties saved in the same transaction. (2) Claims, only when Pump changed on an existing warranty: gets one claim on this warranty, and if there is one, fails with "This warranty already has claims, so its pump can't be changed. Record a new warranty for the right pump." | System, so it sees every claim whoever owns it | WC-1; WC-3 adds the claims check |
| `Claim_BeforeSave_SetWarranty`                | Record-triggered, before save, create and update. Trigger order 10. | Status is Draft, and the record is new or Pump or Failure Date changed.           | Gets the pump's warranty with the latest Start Date on or before the Failure Date: the claim's "current warranty" (OQ-2). Assigns it to `$Record.Warranty__c`, or blank if none.                                                                                                                                                                                                                                                                                                                                                                                          | System (default for record-triggered)          | WC-2                             |
| `Claim_BeforeSave_AutoReject`                 | Record-triggered, before save, create and update. Trigger order 20. | Status is Draft, and the record is new or Pump, Warranty or Failure Date changed. | Gets the pump and the warranty, then checks in this order: (1) pump excluded: "The pump is excluded from warranty."; (2) no warranty: "The claim has no warranty."; (3) Failure Date after End Date: "The pump failed after its warranty ended." The first match sets Status to Rejected, fills Rejection Reason and ticks Auto Rejected.                                                                                                                                                                                                                                 | System                                         | WC-3                             |
| `Claim_Scheduled_FlagLate`                    | Schedule-triggered, daily at 01:00 India time (OQ-17)               | Status is Submitted, Missed Deadline is true and Late Notified On is blank.       | Gets the owner's manager. Sends custom notification `Claim_Late` to the owner and the manager. Sets Late Notified On, which makes the notification a one-time event.                                                                                                                                                                                                                                                                                                                                                                                                      | System                                         | WC-6                             |
| `Claim_AfterSave_CreateReturnRequests`        | Record-triggered, after save, update                                | Only when Status is updated to Closed.                                            | Gets the claim's parts with Replaced ticked. Loops to build Return Request records with Status Pending. Then one Create Records for the whole collection. Closed is final, so the transition fires once and no duplicates arise.                                                                                                                                                                                                                                                                                                                                          | System                                         | WC-7                             |
| `Warranty_Extension_BeforeSave_Price`         | Record-triggered, before save, create                               | Always on create                                                                  | Gets the warranty's pump install date. Calculates whole years of age today. Gets the `Extension_Price_Band__mdt` record whose range contains that age. Sets Pump Age and Monthly Price, or leaves the price blank so `Price_Available` blocks the save.                                                                                                                                                                                                                                                                                                                   | System                                         | WC-8                             |
| `Warranty_Extension_AfterSave_ExtendWarranty` | Record-triggered, after save, update                                | Only when Status is updated to Accepted.                                          | Sets the warranty's End Date to `ADDMONTHS(End_Date__c, Months)` and adds Months to `Extended_Months__c` in the same update, which lets the change past `End_Date_Changes_Only_By_Extension` (2.3). Accepted is final, so each extension adds its months once, and several accepted extensions stack (OQ-20). If the new end date would overlap a later warranty, the overlap Flow stops the save.                                                                                                                                                                        | System                                         | WC-8                             |

The two before-save Flows on Claim are separate because they belong to different stories and have different responsibilities. Their order is fixed by trigger order, not by luck.

If two extensions for the same warranty were accepted in one save, both Flow interviews would read the same end date and one extension's months would be lost. Agents accept extensions one at a time, so this is unlikely. The WC-8 plan either records it as a known limit or moves the update to Apex, which can add up the months per warranty.

### 4.4 Approval processes

**`Claim_Approval`** on Claim, story WC-4:

- Entry criteria: Status is Draft and Claim Amount is not blank. Auto-rejected claims cannot be submitted. A claim without an amount gets the platform's standard message that the record doesn't meet the entry criteria. The help text on Claim Amount tells agents it is needed before submitting.
- Submitters: the record owner.
- Initial submission: lock the record and set Status to Submitted.
- Step 1, claims manager: approver is the claim owner's manager, from the User Manager field (OQ-7). Every agent needs a manager.
- Step 2, finance controller: entry criteria `Needs_Finance_Approval__c = true`. If the criteria are not met, the record is approved. Approver is the queue `Finance_Controllers`. A queue is referenced by name, so no user ID goes into source.
- Final approval: Status Approved, then unlock so parts can be recorded and the claim closed.
- Final rejection: Status Rejected. The record stays locked.
- Recall: Status Draft, then unlock.
- Record editability: administrators or the currently assigned approver, so the approver can enter the rejection reason (OQ-8).

Approval history records who approved and when.

**`Warranty_Extension_Discount_Approval`** on Warranty Extension, story WC-8:

- Entry criteria: Status is Quoted. Submitters: the record owner.
- Initial submission: lock the record and set Status to Pending Approval.
- Step 1: entry criteria `Needs_Approval__c = true`. If the criteria are not met, the record is approved straight away, because the agent decides discounts up to the limit. Approver is the owner's manager (OQ-7).
- Final approval: Status Approved, then unlock so the agent can record the customer's answer. The validation rules keep the months and discount fixed. Rejection: Status Rejected, and the record stays locked. Recall: Status Quoted, then unlock.

### 4.5 Apex

All classes follow apex.md: one trigger per object with no logic in it, change-based handlers without static guards, bulk queries outside loops, and explicit sharing on every class. Nothing is exposed through `@AuraEnabled`, invocable or REST entry points, so no permission set needs Apex class access.

| Component                                             | Sharing and mode                                     | Responsibility                                                                                                                                                                                                                                                                 | Story       |
| ----------------------------------------------------- | ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------- |
| `ClaimTrigger`                                        | Not applicable                                       | Thin trigger. After insert, update, delete and undelete from WC-3b. Before update from WC-4.                                                                                                                                                                                   | WC-3b, WC-4 |
| `ClaimTriggerHandler`                                 | `with sharing`                                       | Picks the records whose relevant fields changed and passes them on.                                                                                                                                                                                                            | WC-3b, WC-4 |
| `WarrantyTotals`                                      | `without sharing`, `WITH SYSTEM_MODE`                | Recalculates `Total_Approved_Amount__c` from Approved and Closed claims with one aggregate query. Updates only warranties whose total changed. Needs a decision record (5.5).                                                                                                  | WC-3b       |
| `ClaimStatusRules`                                    | `with sharing`, field assignment in before trigger   | Sets the timestamps, decision deadline and finance flag for the moves in 4.2. Blocks an approver's rejection without a reason, with `addError`, because validation rules can't see it (OQ-8).                                                                                  | WC-4, WC-7  |
| `ContentDocumentLinkTrigger`                          | Not applicable                                       | Thin trigger on `ContentDocumentLink`, before insert and before delete. The only trigger on that object.                                                                                                                                                                       | WC-2        |
| `ClaimFileRules`                                      | `with sharing`                                       | Takes the links whose `LinkedEntityId` is a claim, reads the running user's `UserRecordAccess.HasEditAccess` for those claims in one query per 200 claims, and refuses with `addError` each link to a claim the user can't edit. Links to other records pass untouched (0004). | WC-2        |
| `ClaimsSettings`                                      | `with sharing`                                       | Reads `Claims_Setting__mdt.Default` once per transaction, and looks up the Business Hours record by name.                                                                                                                                                                      | WC-4, WC-5  |
| `ClaimPartTrigger`, `ClaimPartTriggerHandler`         | `with sharing`                                       | Before insert, and before update when Part Number or Quantity changes or Check Stock Again is ticked: set Stock Status to Pending and clear Check Stock Again. After those events: enqueue `StockCheckJob` with the part IDs.                                                  | WC-5        |
| `SupplierClient`                                      | `with sharing`                                       | The only class that calls the supplier: `getAvailability(partNumber)` and `requestReturn(...)`. Uses `callout:Supplier` only, sets a timeout, and validates status, body and required fields.                                                                                  | WC-5, WC-7  |
| `StockCheckJob`                                       | Queueable, `Database.AllowsCallouts`, `with sharing` | Re-queries Pending parts, calls the supplier for as many parts as the Supplier Calls per Run setting allows (10 to start) and writes the results. Chains a new run while Pending parts remain (6.5).                                                                           | WC-5        |
| `ReturnRequestTrigger`, `ReturnRequestTriggerHandler` | `with sharing`                                       | After insert: enqueue `ReturnRequestJob` with the IDs.                                                                                                                                                                                                                         | WC-7        |
| `ReturnRequestJob`                                    | Queueable, `Database.AllowsCallouts`, `with sharing` | Re-queries Pending requests, sends as many as the Supplier Calls per Run setting allows and writes the results. Creates a follow-up Task for the claim owner on Supplier Rejected or Failed, due two days later. Chains while Pending requests remain.                         | WC-7        |
| `TestDataFactory`, `SupplierCalloutMock`              | `@IsTest`                                            | Small shared test helpers, as testing.md allows.                                                                                                                                                                                                                               | WC-1, WC-5  |

## 5. Security model

### 5.1 Sharing defaults

| Object             | Internal default     | Grant access using hierarchies | Reason                                                                                                                                                                                                                                                                                                                                                          |
| ------------------ | -------------------- | ------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Account            | Public Read/Write    | Yes                            | Existing org setting, from the retrieved source. Not changed by this design.                                                                                                                                                                                                                                                                                    |
| Asset              | Controlled by Parent | Not applicable                 | Existing org setting. Not changed.                                                                                                                                                                                                                                                                                                                              |
| Warranty           | Public Read Only     | Yes                            | Everyone reads every warranty, to file claims and see totals. Service agents maintain warranties: `Claims_Agent` grants Create and Edit, and the sharing rule `Agents_Edit_Warranties` (5.3) gives the Service Agent role Read/Write on all warranties, not only the ones they created. Other personas get Read only. The total is written by system-mode Apex. |
| Claim              | Private              | Yes                            | "Agents see their own claims; managers see their team's." The owner is the filing agent, managers see their team through the role hierarchy, and the finance controller gets access through a sharing rule. The owner stays the filing agent: only holders of `Reassign_Claims` can move a claim to another agent (2.4).                                        |
| Claim Part         | Controlled by Parent | Not applicable                 | Follows the claim.                                                                                                                                                                                                                                                                                                                                              |
| Return Request     | Controlled by Parent | Not applicable                 | Follows the claim through the claim part.                                                                                                                                                                                                                                                                                                                       |
| Warranty Extension | Private (OQ-19)      | Yes                            | Owned by the selling agent and visible to the managers above them, and to no one else (OQ-19).                                                                                                                                                                                                                                                                  |

External sharing defaults stay Private. The requirements exclude any portal.

### 5.2 Role hierarchy

```text
Service Head
├── Claims Manager
│   └── Service Agent
└── Finance Controller
```

A manager's team is the users in the roles below the manager. There is one team (OQ-26). More teams would need one manager role and one agent role per team. The service head sees all claims through the hierarchy, so no View All permission is needed. WC-1 creates the roles, because the warranty sharing rule shares with the Service Agent role. Roles are metadata, but assigning users to roles is an org change that needs authorisation.

### 5.3 Sharing rules

| Object   | Rule                        | Criteria                                                          | Shared with              | Access     | Why                                                                                                                     |
| -------- | --------------------------- | ----------------------------------------------------------------- | ------------------------ | ---------- | ----------------------------------------------------------------------------------------------------------------------- |
| Warranty | `Agents_Edit_Warranties`    | Owner-based: records owned by the public group All Internal Users | Role: Service Agent      | Read/Write | Service agents maintain every warranty, whoever created it. Editing also needs the object permission in `Claims_Agent`. |
| Claim    | `Finance_High_Value_Claims` | `Needs_Finance_Approval__c = true`                                | Role: Finance Controller | Read Only  | The finance controller must read the claims they approve. They sit outside the claims branch of the hierarchy (OQ-11).  |

### 5.4 Permission sets

Following metadata.md, access comes from focused permission sets grouped into one permission set group per persona. No profile changes and no View All or Modify All.

Fields that are required at field level take no field permissions. Including them fails the deploy, so the lists below leave them out: Warranty Pump, Start Date and End Date; Claim Pump and Failure Date; Claim Part Claim, Part Number and Quantity; Return Request Claim Part; Extension Warranty and Months.

| Permission set    | Grants                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                | Story                        |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------- |
| `Claims_Base`     | The app and tabs. Read on Warranty, Claim, Claim Part, Return Request and Warranty Extension. Read on Account and Asset, where profiles don't already grant it. Read on every new field that is not required at field level, including `Asset.Warranty_Excluded__c`, added in the same change as each field (CLAUDE.md).                                                                                                                                                                                                                                                              | WC-1, then every story       |
| `Claims_Agent`    | Create and Edit on Warranty, Claim, Claim Part and Warranty Extension. Agents can't change a warranty's pump or dates after creating it (2.3). Edit on Return Request. Edit on What Happened, Claim Amount, Replaced, Check Stock Again and Discount (%), on extension Status, and on Return Request Status and Return Reference. Principal access to External Credential `Supplier`, because the stock-check job runs as the agent.                                                                                                                                                  | WC-1, WC-2, WC-5, WC-7, WC-8 |
| `Claims_Reassign` | Custom permission `Reassign_Claims`, and nothing else: no object, field, tab or app access, which administrators already have through their profile. In no permission set group. Assigned only to the administrators the tech lead names (0003).                                                                                                                                                                                                                                                                                                                                      | WC-2                         |
| `Claims_Manager`  | Edit on Asset and on `Asset.Warranty_Excluded__c` (OQ-1). Edit on Warranty and custom permission `Correct_Warranty_Details`, to correct a warranty's pump or dates entered by mistake. Managers get Read/Write on warranties through the role hierarchy, which passes up the sharing rule's access from the Service Agent role. Edit on Claim, needed for approvers and for closing. Edit on Status and Rejection Reason. Custom permission `Close_Claims`. Principal access to External Credential `Supplier`, because the return-request job runs as the user who closed the claim. | WC-3, WC-4, WC-7             |

No permission set grants Delete on Claim, Claim Part or Return Request, so agents, managers and the service head can't remove claim history. Administrators still can, through their profile: an accepted exception (WC-2 spec rule 11).

| Permission set group        | Contains                                                                                |
| --------------------------- | --------------------------------------------------------------------------------------- |
| `Claims_Agent_Group`        | `Claims_Base`, `Claims_Agent`                                                           |
| `Claims_Manager_Group`      | `Claims_Base`, `Claims_Manager`. Managers don't file claims or sell extensions (OQ-25). |
| `Claims_Finance_Group`      | `Claims_Base`                                                                           |
| `Claims_Service_Head_Group` | `Claims_Base`                                                                           |

Deploying a permission set is not assigning it. Assignments are org changes that need authorisation.

Custom permissions:

- `Close_Claims`: close approved claims. The validation rule `Status_Close_Needs_Permission` checks it, so it holds however Status is edited. It also controls whether the Close Claim action is visible, which is for usability only.
- `Correct_Warranty_Details`: change a warranty's pump, start date or end date after it is created, to correct a mistake. The validation rules `Pump_Fixed`, `Start_Date_Fixed` and `End_Date_Changes_Only_By_Extension` check it.
- `Reassign_Claims`: move a claim to another owner, for example when an agent leaves. The validation rule `Owner_Fixed` checks it. Granted only by `Claims_Reassign`, because `Claims_Base` and `Claims_Agent` go to people the PO excluded (0003). Who holds it is kept in the org, not in source, and is reviewed when administrators change.

### 5.5 Work that runs in system context

Each item is kept to the smallest scope, and its reason is recorded where shown. Decision records go in `projects/WC/decisions/`. The stories that need them create them.

| What                                                                                                                           | Why system context                                                                                                                                                                                  | Scope                                                                             | Record                                  |
| ------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- | --------------------------------------- |
| `WarrantyTotals`                                                                                                               | The total must include claims the running user cannot see.                                                                                                                                          | One aggregate query and one update of one field                                   | Decision record, WC-3b                  |
| `StockCheckJob`, `ReturnRequestJob`                                                                                            | They write integration result fields that users can read but not edit.                                                                                                                              | Only the result fields of the records in the job, plus one Task per failed return | Decision record, WC-5, extended in WC-7 |
| Record-triggered and scheduled Flows: SetWarranty, AutoReject, Validate, CreateReturnRequests, Price, ExtendWarranty, FlagLate | They write fields the saving user can't edit, such as Warranty, Rejection Reason, Auto Rejected and prices, or they must see all of a pump's warranties and a warranty's claims, whoever owns them. | Narrow entry conditions in 4.3                                                    | Flow descriptions                       |
| `ClaimStatusRules`                                                                                                             | Sets read-only timestamp fields in a before trigger, with no DML.                                                                                                                                   | Fields in 4.2                                                                     | Class comment                           |

### 5.6 Data

- Only synthetic data, in the org and in tests.
- The supplier receives part numbers, the claim number and the return request number. It never receives customer details.
- Logs and stored error text never contain payloads or credentials.

### 5.7 Users and licences

None: written before this template.

## 6. Supplier integration

### 6.1 Connection

- Named Credential `Supplier` holds the base URL. External Credential `Supplier` holds the authentication.
- Authentication: an API key sent in a request header, as a named principal. This is part of the mock API's contract (OQ-13).
- An authorised admin enters the URL and key in Setup. Neither is ever in source, documentation or tests.
- Principal access is granted through `Claims_Agent` and `Claims_Manager` (5.4).
- The course build uses one mock supplier API (OQ-13). Several real suppliers would each need their own Named Credential and routing by supplier, which is not part of this build.

### 6.2 Calls

The contract below is agreed for the course's mock supplier API (OQ-13).

| Call           | Request                                                                                                | Success                               | Other outcomes                                                                                                                              |
| -------------- | ------------------------------------------------------------------------------------------------------ | ------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| Stock check    | `GET callout:Supplier/parts/{partNumber}/availability`. The part number is URL-encoded.                | 200 with `partNumber` and `available` | Any other status, a timeout, a malformed body or a missing `available` gives Check Failed.                                                  |
| Return request | `POST callout:Supplier/returns` with `partNumber`, `quantity`, `claimNumber` and `returnRequestNumber` | Success with `returnReference`        | The supplier's explicit refusal gives Supplier Rejected, with its reason. A timeout, an unexpected status or a malformed body gives Failed. |

### 6.3 Stock check (WC-5)

1. The agent saves a claim part. Parts can be added only to approved claims (OQ-12). The trigger sets Stock Status to Pending and enqueues `StockCheckJob`. The save finishes at once, so the agent never waits.
2. The job re-queries the parts that are still Pending, which handles records that changed or were deleted. It calls the supplier once per part.
3. Success sets In Stock (at least the part's Quantity available) or Out of Stock, plus Units Available and Stock Checked On. Failure sets Check Failed and a short, safe Stock Check Error. Failures are never lost.
4. The agent sees the result on the claim page after a refresh.

Changing the part number or quantity runs the check again. So does the Check Stock Again action on the claim part, without changing anything (OQ-15). A stock check only reads data, so repeating it is safe.

### 6.4 Return requests (WC-7)

1. A claims manager closes the claim. `Claim_AfterSave_CreateReturnRequests` creates a Pending return request for each replaced part.
2. `ReturnRequestTrigger` enqueues `ReturnRequestJob`.
3. The job sends each Pending request:
   - accepted: Status Accepted, plus Return Reference and Sent On;
   - refused: Status Supplier Rejected, with the reason in Last Error;
   - no answer: Status Failed, with the error.
4. For Supplier Rejected and Failed, the job creates a Task owned by the claim owner, related to the claim, with the subject "Follow up return request RR-nnnnn". It is due two days after it is created (OQ-16).
5. Once the claim owner has sorted out the return with the supplier, they set the request to Resolved Manually and enter the supplier's reference (2.6). Resolved requests drop off the dashboard's follow-up list.
6. There is no automatic retry. Creating a return is not known to be idempotent, apex.md forbids retrying a non-idempotent call after an uncertain result, and the mock API has no idempotency key.

### 6.5 Limits and rules

- Timeout: 10 seconds per call. Calls per job run come from the admin setting `Supplier_Calls_Per_Run__c`, 10 to start. A validation rule on the setting keeps it between 1 and 11, so the worst case stays under the platform's 120-second limit on total callout time per transaction: 11 × 10 seconds is 110 seconds.
- Each job runs until no Pending records remain, then stops. Every run's work is in a method that tests call directly (testing.md).
- Developer Edition orgs limit how deep a Queueable chain can go. This is fine at course volume, but section 12 lists it to confirm.
- Responses are validated for status, content type and required fields before anything is written.
- Tests mock every callout. They cover success, an empty body, a non-success status, a malformed body, missing fields and a callout exception, as testing.md requires.

## 7. Screens

All screens are standard Lightning record pages and quick actions. A Lightning app, **Warranty Claims**, has tabs for Accounts, Assets, Warranties, Claims, Warranty Extensions, Reports and Dashboards. It is navigation only.

The Claims tab lists the claims the user can see, through a list view of all claims that sharing limits. It offers no New, and neither does the pump page's Claims list (7.1): on screen, claims are started only with File Claim on a pump's page. That is usability only. An agent's Create permission still allows other routes, such as a data tool, which the PO accepted (WC-2 spec criterion 12).

Screens are built and checked for desktop browsers. Mobile is not planned (WC-2 spec, section 4).

Setting a Lightning page as the org or app default changes every user's experience. That is a high-impact change that needs explicit authorisation naming it (metadata.md).

The sample values below are synthetic.

### 7.1 Pump page (Asset)

```text
+--------------------------------------------------------------------------+
| Pump  PMP-SN-0001                               [File Claim] [Edit]       |
| Customer: Example Hospital A        Installed: 15/03/2022                |
| Status: Installed                   Excluded from Warranty: [ ]          |
+--------------------------------------------------------------------------+
| Warranties (2)                                                           |
|  WTY-00002  01/04/2024 - 31/03/2027  Active   Approved total  Rs 62,000  |
|  WTY-00001  01/04/2022 - 31/03/2024           Approved total  Rs 0       |
+--------------------------------------------------------------------------+
| Claims (3)                                                               |
|  CLM-00012  Submitted  Failed 02/12/2026  Rs 48,000  Due 05/12 11:00     |
|  CLM-00009  Approved   Failed 02/01/2026  Rs 48,000                      |
|  CLM-00007  Closed     Failed 10/06/2025  Rs 14,000                      |
+--------------------------------------------------------------------------+
```

The Claims list shows each of the pump's claims the user can see, newest first, and offers no New. WC-2 builds it with the claim number, status, failure date and claim amount (WC-2 spec criterion 38).

### 7.2 File Claim (quick action on the pump page)

```text
+---------------------------------------------+
| File Claim                                  |
|  Pump            PMP-SN-0001  (filled in)   |
|  * Failure Date  [ dd/mm/yyyy ]  (i)        |
|  What Happened   [                        ] |
|                  [                        ] |
|  Claim Amount    [ Rs          ]            |
|                                             |
|                        [Cancel]  [Save]     |
+---------------------------------------------+

After saving:  Claim saved. Add photos on the claim page.
```

A quick action shows fields only; it can't show fixed text (WC-2 spec Q7). So the warranty note is in Failure Date's help text, behind (i) (2.4), and the photos note is the action's success message, shown after the claim is saved (WC-2 spec criteria 2 and 3). Status is not on the form, so a new claim takes the default, Draft.

### 7.3 Claim page

```text
+--------------------------------------------------------------------------+
| Claim  CLM-00009                                         [Close Claim]   |
| Draft > Submitted > Approved > Closed > Rejected                         |
| Pump PMP-SN-0001 | Warranty WTY-00002 | Status Approved                  |
| Decision Due 10/01/2026 13:00 | Needs Finance Approval [ ]               |
+--------------------------------------------------------------------------+
| Details                                                                  |
|  Failure Date 02/01/2026     Claim Amount Rs 48,000                      |
|  What Happened  Motor stopped; bearing noise reported.                   |
|  Rejection Reason  -                     Auto Rejected [ ]               |
|  Submitted On 05/01/2026 10:00   Decided On 06/01/2026 16:30             |
|  Closed On -                                                             |
+--------------------------------------------------------------------------+
| Photos (Files)  [Upload Files]                                           |
|  pump-front.jpg   bearing.jpg                                            |
+--------------------------------------------------------------------------+
| Claim Parts (2)                                          [Add Part]      |
|  CP-00031  PN-1001  Qty 1  In Stock (12)                  Replaced [x]   |
|  CP-00032  PN-2002  Qty 2  Check Failed: no answer        Replaced [ ]   |
+--------------------------------------------------------------------------+
| Approval History                                                         |
|  Submitted by agent | Approved by claims manager                         |
+--------------------------------------------------------------------------+
```

Submit for Approval and Recall are the standard approval buttons, shown while the claim is Draft or Submitted. Close Claim is shown only to users with `Close_Claims`, and only on approved claims. Check Stock Again is an action on the claim part's own page, shown when its check failed. All of this visibility is for usability; the validation rules and the trigger enforce the rules. The path shows the status, and a move chosen on the path is checked by the same rules.

The path shows the five statuses in one line, in the picklist's order, with Rejected last (2.4). The page offers no Clone, Change Owner or Delete. Clone would be a second way to start a claim (7), and the owner is fixed (2.4). An administrator holding `Reassign_Claims` moves a claim from the Claims list view's Change Owner instead (WC-2 plan P6; unverified, section 12).

This Lightning record page is the org default for Claim, set in source as a view override on the object (WC-2 plan P3). It affects only Claim pages, and its deployment's authorisation names it (7).

### 7.4 Add Part (quick action on the claim page)

```text
+---------------------------------------------+
| Add Part                                    |
|  * Part Number  [            ]              |
|  * Quantity     [ 1 ]                       |
|                                             |
|  Stock is checked with the supplier after   |
|  you save. Refresh the page to see it.      |
|                        [Cancel]  [Save]     |
+---------------------------------------------+
```

### 7.5 Close Claim (quick action on the claim page)

```text
+---------------------------------------------+
| Close Claim                                 |
|  Claim   CLM-00012      (read-only)         |
|  Pump    PMP-SN-0001    (read-only)         |
|                                             |
|                        [Cancel]  [Save]     |
+---------------------------------------------+
```

An update action that sets Status to Closed. If the claim isn't approved, or the user lacks `Close_Claims`, a validation rule stops the save and shows its message. The warning that closing sends return requests is in the help text of Replaced, because a quick action can't show free text.

### 7.6 Warranty page

```text
+--------------------------------------------------------------------------+
| Warranty  WTY-00002                         [Quote Extension] [Edit]      |
| Pump PMP-SN-0001 | 01/04/2024 - 31/03/2027 | Active [x]                  |
| Approved Claims Total  Rs 62,000                                         |
+--------------------------------------------------------------------------+
| Claims (3)                                                               |
| Warranty Extensions (1)                                                  |
|  EXT-00004  12 months  Price Rs 17,100  Declined                         |
+--------------------------------------------------------------------------+
```

### 7.7 Quote Extension (quick action), then the extension page

```text
+---------------------------------------------+
| Quote Extension                             |
|  Warranty       WTY-00002  (filled in)      |
|  * Months       ( ) 12   ( ) 24             |
|  Discount (%)   [ 0 ]                       |
|                        [Cancel]  [Save]     |
+---------------------------------------------+

+--------------------------------------------------------------------------+
| Warranty Extension  EXT-00005                     [Submit for Approval]  |
| Status Quoted | Months 24 | Pump Age 4 years                             |
| Monthly Price Rs 1,500 | Before Discount Rs 36,000                       |
| Discount 12%  | Price Rs 31,680 | Needs Approval [x]                     |
+--------------------------------------------------------------------------+
```

Submitting approves at once when the discount is within the agent limit. Otherwise the extension goes to the agent's manager. Once it is Approved, the agent records the customer's answer with the Customer Accepted or Customer Declined quick action. These update actions set Status and are checked by the rules in 2.7. Accepting extends the warranty's End Date.

## 8. Reporting

Report types:

- Claims, the standard report type for the custom object.
- Claims with Claim Parts.
- Claim Parts with Return Requests, a custom report type that includes Claim fields through the parent lookup.

| Report                         | Report type                      | Filters                                                       | Shown as                                                    | Requirement line                               |
| ------------------------------ | -------------------------------- | ------------------------------------------------------------- | ----------------------------------------------------------- | ---------------------------------------------- |
| Open Claims by Age             | Claims                           | Status is Draft, Submitted or Approved (OQ-18)                | Bucket on Age (Days): 0-7, 8-15, 16-30, over 30. Bar chart. | Open claims by age                             |
| Claims Past Deadline This Week | Claims                           | Missed Deadline is true and Decision Due is THIS WEEK (OQ-18) | Metric and table                                            | Claims past their deadline this week           |
| Claims Waiting for Approval    | Claims                           | Status is Submitted                                           | Metric, grouped by Needs Finance Approval                   | Claims waiting for approval                    |
| Return Requests to Follow Up   | Claim Parts with Return Requests | Return Request Status is Supplier Rejected or Failed          | Table: claim, part, status, error                           | Return requests that failed and need follow-up |
| Claims In                      | Claims                           | Created Date in the chosen period (OQ-18)                     | Metric                                                      | Claims coming in                               |
| Claims Settled                 | Claims                           | Closed On in the chosen period. Settled means Closed (OQ-18). | Metric                                                      | Claims settled                                 |
| Claims Still Open              | Claims                           | Same filter as Open Claims by Age                             | Metric                                                      | Claims still open                              |

Dashboard **Service Head: Claims** sits in a folder shared with the service head only (OQ-24). It runs as the service head, who sees every claim through the role hierarchy.

```text
+------------------+------------------+------------------+------------------+
| Claims In        | Claims Settled   | Still Open       | Waiting Approval |
|       14         |        9         |       23         |        6         |
+------------------+------------------+------------------+------------------+
| Open Claims by Age (bar)            | Past Deadline This Week (table)     |
|  0-7   ########  8                  |  CLM-00012  due 05/12  owner A      |
|  8-15  #####     5                  |  CLM-00015  due 06/12  owner B      |
|  16-30 ####      4                  |                                     |
|  >30   ###       3                  |                                     |
+-------------------------------------+-------------------------------------+
| Return Requests to Follow Up (table)                                      |
|  RR-00003  CLM-00007  PN-2002  Failed  supplier did not answer            |
+---------------------------------------------------------------------------+
```

The return-request report and its dashboard component need Return Request, which WC-7 builds. WC-6 builds the rest of the dashboard, and WC-7 adds that component (`projects/WC/stories.md`).

## 9. Settings an admin can change

The requirements say limits, hours and prices must be changeable by an administrator without a code change. They are held as follows.

| Setting                              | Where                                                                                                                                                      | Starting value                                  | Used by                                   |
| ------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------- | ----------------------------------------- |
| Approval limit                       | `Claims_Setting__mdt.Default.Approval_Limit__c`                                                                                                            | 50,000 (rupees)                                 | `ClaimStatusRules` at submission          |
| Decision deadline, in business hours | `Claims_Setting__mdt.Default.SLA_Business_Hours__c`                                                                                                        | 48                                              | `ClaimStatusRules`                        |
| Business hours                       | Setup, Business Hours record **Claims Business Hours**. Its name is in `Claims_Setting__mdt.Default.Business_Hours_Name__c`, so no record ID is in source. | Monday to Saturday, 09:00-18:00, Asia/Kolkata   | `ClaimStatusRules`                        |
| Holidays                             | Setup, Holidays linked to Claims Business Hours                                                                                                            | Not used: holidays don't pause the clock (OQ-9) | `BusinessHours.add`                       |
| Discount an agent can give alone     | `Claims_Setting__mdt.Default.Max_Agent_Discount_Percent__c`                                                                                                | 10                                              | `Needs_Approval__c` formula               |
| Maximum discount                     | `Claims_Setting__mdt.Default.Max_Discount_Percent__c`                                                                                                      | 30                                              | Validation rule `Discount_Within_Maximum` |
| Extension price by pump age          | `Extension_Price_Band__mdt` records                                                                                                                        | See below                                       | `Warranty_Extension_BeforeSave_Price`     |
| Extension lengths                    | Picklist values of `Warranty_Extension__c.Months__c`. Values must stay whole numbers, because the price formula reads them as numbers.                     | 12, 24                                          | Quote Extension                           |
| Time of the nightly late check       | Schedule of `Claim_Scheduled_FlagLate`, changed in Flow Builder as a new version                                                                           | 01:00 (OQ-17)                                   | Late check                                |
| Supplier address and key             | Named Credential and External Credential `Supplier`                                                                                                        | Entered manually, never in source               | `SupplierClient`                          |
| Supplier calls per job run           | `Claims_Setting__mdt.Default.Supplier_Calls_Per_Run__c`. A validation rule on the type keeps it between 1 and 11.                                          | 10                                              | `StockCheckJob`, `ReturnRequestJob`       |
| Who approves                         | User Manager field, and members of queue `Finance_Controllers`                                                                                             | Org setup                                       | Approval processes                        |

Custom metadata types:

| Type                        | Field                           | Type         | Help text                                                                                                 |
| --------------------------- | ------------------------------- | ------------ | --------------------------------------------------------------------------------------------------------- |
| `Claims_Setting__mdt`       | `Approval_Limit__c`             | Number(16,2) | Claims above this amount also need the finance controller.                                                |
|                             | `SLA_Business_Hours__c`         | Number(3,0)  | Business hours from submission to the decision deadline.                                                  |
|                             | `Business_Hours_Name__c`        | Text(80)     | Name of the Business Hours record used for the deadline.                                                  |
|                             | `Max_Agent_Discount_Percent__c` | Percent(3,1) | Highest extension discount an agent can give without approval.                                            |
|                             | `Max_Discount_Percent__c`       | Percent(3,1) | Highest extension discount allowed at all.                                                                |
|                             | `Supplier_Calls_Per_Run__c`     | Number(2,0)  | Most supplier calls one background job makes before it passes the rest to the next run. Between 1 and 11. |
| `Extension_Price_Band__mdt` | `Min_Age_Years__c`              | Number(2,0)  | Lowest pump age in this band, included.                                                                   |
|                             | `Max_Age_Years__c`              | Number(2,0)  | Pump age where this band ends, not included.                                                              |
|                             | `Monthly_Price__c`              | Number(16,2) | Extension price per month, in rupees.                                                                     |

Custom metadata has no currency field type, so amounts are Number. The org's corporate currency is in section 12.

Validation rule on `Claims_Setting__mdt`:

| Rule                           | Condition                                                                                               | Message                                                                                                                   |
| ------------------------------ | ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `Supplier_Calls_Per_Run_Range` | `OR(ISBLANK(Supplier_Calls_Per_Run__c), Supplier_Calls_Per_Run__c < 1, Supplier_Calls_Per_Run__c > 11)` | Enter between 1 and 11. Each supplier call can take up to 10 seconds, and one run can spend at most 120 seconds on calls. |

Price band records, with half-open ranges (OQ-21):

| Record        | Min | Max | Monthly price |
| ------------- | --- | --- | ------------- |
| `Under_3`     | 0   | 3   | 1,000         |
| `From_3_To_5` | 3   | 5   | 1,500         |
| `From_5_To_8` | 5   | 8   | 2,200         |

There is no band from 8 years up, so no price is found and the extension is not offered.

Custom metadata records are deployable and kept in source (metadata.md). If an admin changes a value in Setup, the source copy is out of date, and a later deploy of that record would overwrite the admin's change. Retrieve the record after an admin change, or make the change through source.

## 10. Which story builds what

Moved to `projects/WC/stories.md`.

## 11. Questions and decisions

The requirements left these 27 points open. All were answered on 2026-12-06, and the answers are applied throughout this document. Three questions raised by WC-2 are open: see "Open after WC-2" below.

| #     | Question                                                                     | Answer                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| ----- | ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| OQ-1  | Who marks pumps as excluded from warranty?                                   | Claims managers, through `Claims_Manager`. Agents can only read the flag.                                                                                                                                                                                                                                                                                                                                                                              |
| OQ-2  | Which warranty is a claim's "current warranty"?                              | The pump's warranty with the latest start date on or before the failure date. With none, the claim is rejected as having no warranty.                                                                                                                                                                                                                                                                                                                  |
| OQ-3  | Can a pump's warranties overlap?                                             | No. A Flow blocks overlapping dates.                                                                                                                                                                                                                                                                                                                                                                                                                   |
| OQ-4  | Should the reason for an exclusion be recorded?                              | No. The checkbox is enough.                                                                                                                                                                                                                                                                                                                                                                                                                            |
| OQ-5  | What is the claim amount, and when can it change?                            | The agent's estimate of the repair cost, entered before submitting. It can't change after submission.                                                                                                                                                                                                                                                                                                                                                  |
| OQ-6  | Are photos required?                                                         | No. Photos are optional, and any file type is accepted.                                                                                                                                                                                                                                                                                                                                                                                                |
| OQ-7  | Who approves claims, and discounts above the agent limit?                    | The record owner's manager, from the User Manager field.                                                                                                                                                                                                                                                                                                                                                                                               |
| OQ-8  | How is a reason enforced when an approver rejects?                           | The approver enters it in Rejection Reason before rejecting, and Apex blocks a rejection without one. Free text.                                                                                                                                                                                                                                                                                                                                       |
| OQ-9  | How does the 48-hour clock behave?                                           | One clock to the final decision, including the finance step. It restarts when a recalled claim is resubmitted, and a late claim can be notified again. Holidays don't pause it.                                                                                                                                                                                                                                                                        |
| OQ-10 | Can a rejected claim be resubmitted?                                         | No. Rejected is final, and the agent files a new claim.                                                                                                                                                                                                                                                                                                                                                                                                |
| OQ-11 | Which claims does the finance controller see, and when is the limit applied? | Only claims above the limit. The limit is applied at submission.                                                                                                                                                                                                                                                                                                                                                                                       |
| OQ-12 | When can parts be added?                                                     | Only to approved claims.                                                                                                                                                                                                                                                                                                                                                                                                                               |
| OQ-13 | How many supplier APIs are there, and what is the contract?                  | One mock API for the course. The contract in 6.2 is agreed.                                                                                                                                                                                                                                                                                                                                                                                            |
| OQ-14 | Can a repair need several units of a part?                                   | Yes. Each claim part has a quantity, and in stock means at least that many available.                                                                                                                                                                                                                                                                                                                                                                  |
| OQ-15 | Can an agent re-run a failed stock check?                                    | Yes, with the Check Stock Again action.                                                                                                                                                                                                                                                                                                                                                                                                                |
| OQ-16 | How is a failed return request resolved?                                     | The agent sets it to Resolved Manually and enters the supplier's reference. The follow-up task is due two days after it is created.                                                                                                                                                                                                                                                                                                                    |
| OQ-17 | How are late claims notified, and when?                                      | An in-app notification to the owner and their manager, from a check at 01:00 India time.                                                                                                                                                                                                                                                                                                                                                               |
| OQ-18 | What do the dashboard terms mean?                                            | As drafted. Open is Draft, Submitted or Approved. Age is from filing. Settled is Closed. The period is this week. "Past deadline this week" means the deadline fell this week and was missed.                                                                                                                                                                                                                                                          |
| OQ-19 | Who sees warranty extensions?                                                | The seller and the managers above them.                                                                                                                                                                                                                                                                                                                                                                                                                |
| OQ-20 | What does an approved extension do?                                          | Nothing until the customer says yes. The agent records Accepted or Declined, and can accept only once the price is final. On Accepted, a Flow moves the warranty's End Date out by the extension's months. Quotes don't expire, and accepted extensions stack. Once a warranty is created, its pump and start date are fixed and its end date changes only when an extension is accepted; a claims manager can correct a mistake in any of them (2.3). |
| OQ-21 | How is pump age measured?                                                    | Whole years from the Install Date to the quote date. An age exactly on a boundary falls in the higher band. A missing install date blocks the quote.                                                                                                                                                                                                                                                                                                   |
| OQ-22 | When must the warranty be active?                                            | When quoting, and again when the extension is accepted.                                                                                                                                                                                                                                                                                                                                                                                                |
| OQ-23 | Should Asset be relabelled "Pump"?                                           | No.                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| OQ-24 | Who may view the service head's dashboard?                                   | The service head only.                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| OQ-25 | Do claims managers file claims or sell extensions?                           | No.                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| OQ-26 | One claims team or several?                                                  | One team.                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| OQ-27 | Should managers be stopped from rejecting draft claims by hand?              | Yes. The eligibility Flow ticks Auto Rejected, and the rules allow a claim to reach Rejected outside the approval process only when it is ticked.                                                                                                                                                                                                                                                                                                      |

### Changes from WC-2, 2026-12-10

Taken from `projects/WC/WC-2-claims/spec.md` (Approved, PO, 2026-12-10) and decision record 0003 (Approved, tech lead, 2026-12-10). Two come from answers recorded in `projects/WC/WC-2-claims/plan.md`, which is still Draft: P3 and P6. The WC-2 plan departs from this design only in what 0003 covers, so approving this amended design also settles that departure.

| #      | Change                                                                                                                                                         | Where         | Source                                       |
| ------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------- | -------------------------------------------- |
| WC2-1  | Validation rule `Owner_Fixed`: a claim stays with the agent who filed it, except for holders of `Reassign_Claims`                                              | 2.4, 4.1, 5.1 | Spec rule 9, criteria 35 and 46; 0003        |
| WC2-2  | Custom permission `Reassign_Claims` and permission set `Claims_Reassign`, for administrators only, in no group                                                 | 5.4           | 0003                                         |
| WC2-3  | Status values in the order Draft, Submitted, Approved, Closed, Rejected, which the path follows                                                                | 2.4, 7.3      | Spec criterion 29 (plan P4)                  |
| WC2-4  | Failure Date's help text gains "The warranty is filled in when you save."; the File Claim form shows no fixed text, and the photos note is the success message | 2.4, 7.2      | Spec criteria 2 and 3, section 3.7 (Q7, P1)  |
| WC2-5  | The agent can change the pump on a Draft claim, to correct a mistake                                                                                           | 2.4           | Spec rule 1 (Q8)                             |
| WC2-6  | Who can remove photos, and that managers only view them                                                                                                        | 2.4, 12       | Spec rule 8 (Q9)                             |
| WC2-7  | Administrators can still delete claims, an accepted exception                                                                                                  | 3, 5.4        | Spec rule 11 (Q10)                           |
| WC2-8  | No New on the Claims tab or the pump's Claims list; screens only. Desktop only                                                                                 | 7, 7.1        | Spec criteria 12, 38 and 42, section 4 (P13) |
| WC2-9  | No Clone, Change Owner or Delete on the claim page; administrators change the owner from the Claims list view                                                  | 7.3           | Plan P6                                      |
| WC2-10 | The Claim record page is made the org default in source                                                                                                        | 7, 7.3        | Plan P3                                      |
| WC2-11 | New org facts to verify                                                                                                                                        | 12            | Plan 3.7 and section 6; spec Q12; 0003       |

### Changes from the WC-2 build, 2026-12-11

Taken from `projects/WC/WC-2-claims/build.md` (Draft, stopped at plan step 4): validation `0Afg800000PdXLuCAN` and Q3, where the PO kept rule 8 on 2026-12-11. The architect chose the enforcement the same day. It is recorded in decision record 0004, which is Draft and waits for the tech lead.

| #      | Change                                                                                                                           | Where            | Source                                    |
| ------ | -------------------------------------------------------------------------------------------------------------------------------- | ---------------- | ----------------------------------------- |
| WC2-B1 | Photos: only users who can edit the claim add or remove them. Apex on `ContentDocumentLink` enforces it, as the platform doesn't | 1, 2.4, 4.1, 4.5 | Spec rule 8, criterion 45; build Q3; 0004 |
| WC2-B2 | Apex is used in five areas, not four                                                                                             | 1, 13            | 0004                                      |
| WC2-B3 | Org facts the build checked are marked as checked, and the facts 0004 rests on are added                                         | 12               | Build sections 1 and 5; 0004              |

Not changed by the build's findings:

- Currency and time zone (12): the developer changed the org to match the design, so the design stands (build Q1).
- The Asset Claims related list's sort, the record page's component names, and the missing descriptions on compact layouts, list views and paths are plan and standards matters, not design ones (build section 2).

What follows for WC-2: the spec gains the refusal message in 3.7 and goes back to Draft for the PO. The plan adds the trigger, the handler and their tests, and goes back to Draft for the tech lead. The build stays stopped until the plan is approved again (0004, Consequences).

### Open after WC-2

- **A1 (architect).** WC-2 lets an agent change the pump on a Draft claim (spec rule 1), and `Claim_BeforeSave_SetWarranty` runs only on Draft claims. Nothing in this design stops a pump change on an Approved claim, which the approval process unlocks (4.4). `Warranty_Matches_Pump` would then refuse the save, with a message about the warranty rather than the pump. Recommended: no change now; WC-4's plan checks it, and asks the PO whether the pump is fixed after submission.
- **A2 (PO, then architect).** The Claims list on the warranty page (7.6) is in no story, so WC-2 doesn't build it (WC-2 plan, section 1, principle 1). Recommended: the PO decides whether a story adds it, for example WC-3b, which shows the warranty's total on that page, or whether 7.6 drops it.
- **A3 (PO, then architect; from WC-4).** Rule 8 lets anyone who can edit a claim add or remove its photos (0004). While the approval process locks a claim (4.4), the owning agent can't edit it. It is unverified whether `UserRecordAccess.HasEditAccess`, which `ClaimFileRules` reads, takes the lock into account. Recommended: WC-4's plan checks it, and the PO decides whether agents may add photos to a submitted or approved claim. Nothing changes in WC-2, where no claim is locked.

## 12. Org facts to verify

None of these was checked for this design. Each story's plan checks the facts it depends on, within authorised scope. The WC-2 build has checked some of them; they are listed at the end of this section, with what it found.

- Existing automation on Account and Asset in the org, such as Flows, triggers and validation rules. An empty repository does not mean an empty org (flow.md).
- Whether users' profiles already grant Read on Account and Asset.
- Whether Business Hours can be kept in source (`BusinessHoursSettings`), or stays a manual setup step.
- Approval-process field updates don't run validation rules. The status rules in 4.2 depend on this: if it were wrong, they would block the approval process itself. Prove it first in WC-4.
- The assigned approver can edit a locked claim, which is needed to enter a rejection reason. Because of the answer to OQ-8, an `addError` in a before-update trigger must also stop an approval rejection. WC-4 tests prove both.
- How deep a Queueable chain can go in this Developer Edition org.
- That the Custom Error element works in after-save record-triggered Flows at this org's API version. The overlap and claims checks in `Warranty_AfterSave_Validate` depend on it (WC-1, WC-3).
- That every agent's user record has a Manager. Without one, claim and discount approvals can't be routed.
- That approvers can open the claims they are asked to approve, given the sharing in 5.1 to 5.3.
- That `TODAY()` in a validation rule follows each user's time zone, not the org's, so every user who files claims should be on Asia/Kolkata (WC-2 spec Q12).
- That the Status picklist's default is applied before before-save Flows, so `Claim_BeforeSave_SetWarranty`'s entry condition (Status is Draft) holds on create (WC-2).
- That an administrator can change a claim's owner from the Claims list view, since the claim page has no Change Owner (WC-2 plan P6).
- Whether Setup's Mass Transfer Records tool runs validation rules on custom objects. If not, it is a way around `Owner_Fixed`, open to administrators only (0003).
- That when `ClaimFileRules` refuses a link, a file upload to the claim (Upload Files on the claim page, or a `ContentVersion` with `FirstPublishLocationId`) fails as a whole and leaves no file behind (2.4, 0004).
- That unlinking a file from a claim fires before-delete triggers on `ContentDocumentLink` (0004).
- That `UserRecordAccess.HasEditAccess` gives the running user's edit access to a claim inside a test's `System.runAs`, and whether it takes an approval lock into account (0004; 11, A3).
- Whether `ContentDocumentLink` can start a record-triggered Flow, and whether a Flow can read `UserRecordAccess`. If both can, 0004 is looked at again (constitution principle 3).

Checked by the WC-2 build, 2026-12-10 and 2026-12-11 (`projects/WC/WC-2-claims/build.md` sections 1 and 5). The org checks were read-only. The behaviour comes from Apex tests run in check-only validations, so nothing was deployed.

- **Currency and time zone: checked, after an org change.** The corporate currency was not Indian rupee and the time zone was America/Los_Angeles. The developer set the currency locale to English (India), INR, and the org's default time zone to Asia/Kolkata, with the tech lead's agreement (build Q1, section 7). The checks then passed. Multi-currency is off. The three other active users are still on America/Los_Angeles; they are not app users.
- **Grant Access Using Hierarchies works on Claim**: managers see their team's claims, and the service head sees all (5.1, 5.2).
- **`Owner_Fixed` with `$Permission.Reassign_Claims`: proved.** It refuses the owner and an administrator without `Claims_Reassign`, others are refused by access, and a holder gets through (0003). The list view's Change Owner is still unverified (above).
- **The Status default**, Draft, is applied on an Apex insert that leaves Status out. That it applies before before-save Flows is still unverified (above): the Flow was Draft and its test was not run.
- **Photos: disproved.** A claims manager who can only read a claim can attach a file to it and unlink another user's file from it. Deleting another user's file is refused. An agent with `Claims_Agent_Group` attaches files of any type and deletes their own. Hence 0004 (2.4).
- **Files settings** were read in Setup, not changed. "Set file access to Set by Record for files attached to records" is off; whether it would affect the photos rule was not checked.
- **A field the user can't edit**, in user-mode DML, fails with "Operation failed due to fields being inaccessible on Sobject Claim\_\_c".

## 13. Constitution check

| Principle                                   | How this design meets it                                                                                                                                                                                                                                             |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Scope comes from the requirement         | Every component traces to a requirement line. The gaps in the requirements were asked rather than guessed, and section 11 has the answers. The app and tabs are only the navigation needed to reach the objects.                                                     |
| 2. Spec and plan before build               | This document is a design, not a plan. Each story still needs an approved spec and plan.                                                                                                                                                                             |
| 3. Simplest design that works               | Declarative first. Apex is used in five areas, each with its reason in 4.1. The fifth, guarding a claim's photos, is recorded in 0004. No Lightning Web Components, frameworks or new dependencies.                                                                  |
| 4. One owner per responsibility             | Table 4.1 lists the owners. Table 4.2 gives every status move one mechanism and a guard. Timestamps belong to Apex alone.                                                                                                                                            |
| 5. Least privilege                          | Permission sets and groups only, with no profile changes and no View All or Modify All. System-context work is listed in 5.5 with its scope. The one way to change a claim's owner is a custom permission in its own permission set, for administrators only (0003). |
| 6. Bulk-safe by design                      | Aggregate queries, before-save Flows, bulk record creation after the loop, and callout jobs that work through small batches set by an admin.                                                                                                                         |
| 7. Nothing secret or org-specific in source | The supplier uses Named and External Credentials. Business Hours and queues are referenced by name. Custom metadata holds no secrets.                                                                                                                                |
| 8. Untrusted input stays data               | Validation rules and Apex checks run on the server. Supplier responses are validated before use. Part numbers are URL-encoded and never choose the host.                                                                                                             |
| 9. Tests prove behaviour                    | Section 10 sets the test expectations for each story, per testing.md.                                                                                                                                                                                                |
| 10. Explicit target, explicit authorisation | This document creates nothing in the org. Deployment, activation, credential entry and assignments are separate, authorised steps.                                                                                                                                   |
| 11. Synthetic data only                     | The wireframes and sample values are synthetic. The supplier receives no customer details.                                                                                                                                                                           |
| 12. Evidence over claims                    | Section 12 lists what is unverified.                                                                                                                                                                                                                                 |

## 14. Volumes and limits

None: written before this template.
