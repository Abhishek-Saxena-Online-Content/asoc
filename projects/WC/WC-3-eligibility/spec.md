Status: Partially approved

Approved: PO, 2026-12-11

# WC-3: Ineligible claims rejected automatically with a reason

Source: `projects/WC/stories.md` (the WC-3 row), `projects/WC/requirements.md` (sections 3, 4, 5.2, 5.3 and 10) and `projects/WC/design.md` (sections 2.2, 2.3, 2.4, 4.2, 4.3, 5.4 and 7, and the answers OQ-1, OQ-4, OQ-10, OQ-20, OQ-25 and OQ-27 in section 11).

Depends on: WC-2 (claims filed from the pump's page), merged.

## 1. The story

As a service agent, I want a claim that isn't covered to be rejected automatically with the reason, so that I can tell the customer at once and no one spends time approving a claim the warranty doesn't cover.

Today agents check warranty cover from memory or a spreadsheet. After this story, when an agent files a claim, or changes its pump or failure date while it is Draft, the claim is checked. If the pump is excluded from warranty, has no warranty on the failure date, or failed after its warranty ended, the claim becomes Rejected at once, with the reason and a mark that it was rejected automatically. Eligible claims stay Draft.

Claims managers gain two things: they mark pumps that are excluded from warranty, and they correct a warranty's pump or dates when they were entered by mistake. Agents can no longer change a warranty's pump or dates after creating it.

## 2. Business rules

| #   | Rule                                                                                                                                                                                                                                                                                | Source                              |
| --- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- |
| 1   | A claim is rejected automatically if it isn't eligible. It is checked in this order, and only the first reason that applies is given: (a) the pump is excluded from warranty; (b) the claim has no warranty; (c) the pump failed after its warranty ended.                          | Requirements 5.3; design 4.3        |
| 2   | A Draft claim is checked when it is first saved, and again whenever its pump or failure date changes. Nothing else starts the check.                                                                                                                                                | Design 4.3; Q1                      |
| 3   | A pump that fails on the last day of its warranty is covered. Only a failure date after the warranty's end date makes it ineligible.                                                                                                                                                | Requirements 5.3; design 4.3        |
| 4   | An automatically rejected claim shows its reason, and a mark that it was rejected automatically. No one fills in or changes either by hand in this story.                                                                                                                           | Design 2.4; OQ-27                   |
| 5   | Rejected is final. Agents, claims managers and the service head can't move a rejected claim back to Draft or on to another status; to try again, the agent files a new claim. Administrators are an exception until WC-4 and WC-7 (section 4).                                      | Requirements 5; OQ-10; Q10          |
| 6   | A new claim starts as Draft, whoever creates it and however. The only exception is a claim the automatic check rejects as it is saved.                                                                                                                                              | Requirements 5.2; design 4.2; OQ-27 |
| 7   | Only claims managers mark a pump as excluded from warranty, or clear the mark. Everyone else who uses the app can see the mark but not change it. No reason for the exclusion is recorded. On a pump, claims managers change only the exclusion mark, no other detail.              | OQ-1; OQ-4; Q2                      |
| 8   | Once a warranty is created, its pump and start date are fixed, and its end date changes only when a warranty extension is accepted (WC-8). Agents enter all three freely when they create a warranty. A claims manager can correct any of the three when it was entered by mistake. | OQ-20; design 2.3                   |
| 9   | A corrected warranty is still checked as in WC-1: its end date is on or after its start date, and it doesn't overlap another warranty for the same pump.                                                                                                                            | Design 2.3; WC-1                    |
| 10  | A warranty's pump can't be changed once the warranty has any claim, whoever filed it and whatever its status. A warranty recorded against the wrong pump after claims were filed stays as it is; a new warranty is recorded for the right pump.                                     | Design 2.3 and 4.3                  |

## 3. Acceptance criteria

In these criteria:

- "agent" means a service agent: a user who takes customers' calls and files claims (requirements 3);
- "claims manager" means a user who reviews claims and, from this story, marks pumps excluded and corrects warranties (requirements 3, OQ-1);
- "service head" means the user who watches the claims dashboard; in this story they only read (requirements 3);
- "administrator" means a system administrator, not a user of the app's roles;
- "today" means today's date in India time.

The sample data, all synthetic:

- Pump A has two warranties: 01/04/2022 to 31/03/2024, and 01/04/2024 to 31/03/2027. It is not excluded.
- Pump B has one warranty, 01/04/2024 to 31/03/2027, and is excluded from warranty.
- Pump C has one warranty, 01/04/2021 to 31/03/2024. It is not excluded.
- Pump D has no warranties. It is not excluded.
- Pump E has one warranty, 01/04/2021 to 31/03/2024, and is excluded from warranty.

### 3.1 Marking a pump as excluded

1. A claims manager opens a pump's page and sees Excluded from Warranty, not ticked. They tick it and save. The pump's page now shows it ticked.
2. The claims manager clears the mark on an excluded pump and saves. The pump's page shows it not ticked.
3. A pump that no one has marked is not excluded.
4. Marking a pump as excluded asks for no reason.
5. An agent sees Excluded from Warranty on a pump's page but can't change it, on the page or any other way. The same holds for the service head.

### 3.2 Automatic rejection

6. An agent files a claim for pump A with failure date 02/12/2026. The claim is saved as Draft with the 2024 to 2027 warranty. Its rejection reason is empty and it is not marked as rejected automatically.
7. An agent files a claim for pump B with failure date 02/12/2026. The claim is saved as Rejected, with the reason "The pump is excluded from warranty." and marked as rejected automatically.
8. An agent files a claim for pump D. The claim is saved as Rejected, with the reason "The claim has no warranty." and marked as rejected automatically.
9. An agent files a claim for pump A with failure date 15/03/2022, before either warranty starts. The claim is saved as Rejected, with no warranty and the reason "The claim has no warranty."
10. An agent files a claim for pump C with failure date 01/06/2024. The claim is saved as Rejected, with the 2021 to 2024 warranty shown and the reason "The pump failed after its warranty ended."
11. An agent files a claim for pump C with failure date 31/03/2024, the warranty's last day. The claim is saved as Draft, not rejected.
12. An agent files a claim for pump C with failure date 01/04/2024, the day after the warranty ends. The claim is saved as Rejected with the reason "The pump failed after its warranty ended."
13. A pump that is excluded gets only the first reason, "The pump is excluded from warranty.", even when another reason also applies: an agent files a claim for pump B with failure date 15/03/2024, before its warranty starts, and another for pump E with failure date 01/06/2024, after its warranty ended. Both are saved as Rejected with that reason.
14. A pump with no warranty on the failure date never gets "The pump failed after its warranty ended."; it gets "The claim has no warranty."
15. After filing a claim that is rejected automatically, the agent sees on the claim's page that its status is Rejected, with the reason and the automatic mark.
16. On a Draft claim for pump A with failure date 02/12/2026, the agent changes the failure date to 15/03/2022. When saved, the claim is Rejected with the reason "The claim has no warranty."
17. On a Draft claim for pump A, the agent changes the pump to pump B. When saved, the claim is Rejected with the reason "The pump is excluded from warranty."
18. On a Draft claim for pump A, the agent changes only what happened or the claim amount. The claim stays Draft.
19. A claims manager marks pump A as excluded after an agent has filed a Draft claim for it. The claim stays Draft until its pump or failure date is next changed, and is then rejected (rule 2; Q1).
20. A claims manager clears the exclusion mark on pump B. Claims already rejected for pump B stay Rejected, with their reason. A new claim for pump B is checked as usual.
21. No one can move a rejected claim back to Draft or to any other status: not the agent who filed it, a claims manager or the service head.
22. Agents, claims managers and the service head see a claim's rejection reason and automatic mark, but can't fill in or change either.
23. Two hundred claims are saved together by an automated test, for pumps A to D with different failure dates. Each claim gets the result criteria 6 to 14 give for its own pump and failure date.

On a warranty's first day:

47. An agent files a claim for pump A with failure date 01/04/2024, the first day of its second warranty. The claim is saved as Draft with the 2024 to 2027 warranty.

### 3.3 New claims start as Draft

24. A claim filed with File Claim, eligible or not, never starts in any status other than Draft or, when the check rejects it, Rejected.
25. An administrator creates a claim for pump A with its status set to Submitted, Approved or Closed. The claim is not saved, and they see "A new claim starts as Draft." on the status.
26. An administrator creates a claim with its status set to Rejected, for an eligible pump or an ineligible one. The claim is not saved, and they see the same message. Only the automatic check can reject a claim as it is created.

### 3.4 Correcting a warranty

27. An agent creates a warranty, entering its pump, start date and end date. It is saved, as in WC-1.
28. An agent changes the pump of an existing warranty. The warranty is not saved, and they see "Only a claims manager can change the pump, to correct a mistake." on the pump.
29. An agent changes the start date of an existing warranty. The warranty is not saved, and they see "Only a claims manager can change the start date, to correct a mistake." on the start date.
30. An agent changes the end date of an existing warranty. The warranty is not saved, and they see "The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake." on the end date.
31. A claims manager changes the start date or end date of a warranty. It is saved.
32. A claims manager sets a warranty's end date before its start date. It is not saved, and they see "End date must be on or after the start date." (WC-1).
33. A claims manager changes a warranty's dates so that it overlaps another warranty for the same pump. It is not saved, and they see "This warranty's dates overlap another warranty for the same pump." (WC-1).
34. A claims manager changes the pump of a warranty that has no claims. It is saved, and the warranty shows on the new pump's page.
35. A claims manager changes the pump of a warranty that has a claim, whoever filed it and whatever its status, including a rejected claim. It is not saved, and they see "This warranty already has claims, so its pump can't be changed. Record a new warranty for the right pump."
36. A claims manager changes the dates of a warranty that has claims. It is saved. Its claims keep their warranty and status (rule 2; Q1).
37. The service head can't change a warranty.
38. Two hundred warranties that have claims are given another pump together by an automated test, running as a claims manager. None of them has its pump changed.

### 3.5 Who can see and do what

39. A claims manager can mark and clear a pump's exclusion, and correct a warranty's pump and dates, as above. They can't change any other detail of a pump, such as its name, serial number, install date or status (Q2). They still can't file a claim or change one (WC-2 rule 10; WC-4 gives approvers their access).
40. An agent keeps the access WC-2 gave them, except that they can no longer change a warranty's pump or dates after creating it.
41. The service head, and every other user of the app, can read pumps, warranties, the exclusion mark, and the rejection reason and mark on the claims they can see, and can't change them.
42. Who can see a claim is unchanged from WC-2.

### 3.6 What users see on screen

43. A pump's page shows Excluded from Warranty next to the pump's status, at the top of the page. Its help text says what it means (section 3.7).
44. A claim's page shows the rejection reason and the automatic mark in the claim's details, with their help text. On an eligible Draft claim the reason is empty and the mark is not ticked.
45. Marking a pump as excluded, and correcting a warranty, work with the keyboard alone, and a screen reader announces each field's label and each error message.
46. The screens are checked on desktop browsers only. Mobile is not part of this story.

### 3.7 Messages

| Where                            | When                                                                            | Exact wording                                                                                                                                       |
| -------------------------------- | ------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| Claim's rejection reason         | The pump is excluded from warranty                                              | The pump is excluded from warranty.                                                                                                                 |
| Claim's rejection reason         | The claim has no warranty                                                       | The claim has no warranty.                                                                                                                          |
| Claim's rejection reason         | The failure date is after the warranty's end date                               | The pump failed after its warranty ended.                                                                                                           |
| Claim's status                   | A claim is created in a status other than Draft, and not by the automatic check | A new claim starts as Draft.                                                                                                                        |
| Warranty's pump                  | Someone other than a claims manager changes it                                  | Only a claims manager can change the pump, to correct a mistake.                                                                                    |
| Warranty's start date            | Someone other than a claims manager changes it                                  | Only a claims manager can change the start date, to correct a mistake.                                                                              |
| Warranty's end date              | Someone other than a claims manager changes it                                  | The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake.                                                 |
| Top of the warranty's page       | A warranty that has claims is given another pump                                | This warranty already has claims, so its pump can't be changed. Record a new warranty for the right pump.                                           |
| Excluded from Warranty help text | Always available on the pump's page                                             | Tick if this pump is excluded from warranty cover, for example because it was installed without approval. Claims for it are rejected automatically. |
| Rejection reason help text       | Always available on the claim's page                                            | Why the claim was rejected. Filled in automatically for ineligible claims; the approver enters it when rejecting.                                   |
| Automatic mark help text         | Always available on the claim's page                                            | Ticked when the claim was rejected automatically because it wasn't eligible.                                                                        |

The two WC-1 messages in criteria 32 and 33 are unchanged.

## 4. Out of scope

- Each warranty's total of approved claims (WC-3b).
- Submitting, recalling, approving and rejecting claims, and the reason an approver enters when rejecting (WC-4). A claims manager's access to change claims (WC-4).
- Whether a pump can change after a claim is submitted (WC-4; design A1).
- The end date changing when a warranty extension is accepted (WC-8).
- A list of a warranty's claims on the warranty's page (no story yet; design A2, for the PO).
- Recording why a pump is excluded (not planned; OQ-4).
- Reopening or resubmitting a rejected claim (not planned; OQ-10).
- Stopping an administrator from moving a rejected claim to another status (WC-4, WC-7).
- Telling anyone, other than on the claim's page, that a claim was rejected (not planned).
- Whether a rejected claim's details can still be changed (WC-4, with design A1; Q3).
- Mobile devices (not planned; WC-2 section 4).

## 5. Impact on other teams

None: one team (design OQ-26).

## 6. Questions and decisions

Answered by the PO, 2026-12-11:

- Q1 (For the PO). Rule 2 and criteria 19 and 36: marking a pump as excluded, or a claims manager correcting a warranty's dates, doesn't re-check the pump's Draft claims. They stay Draft until their pump or failure date changes, and from WC-4 they could be submitted; the approver would then reject them by hand. Recommended: accept, as the design has it. Re-checking would change the design and needs the architect. **Answer (PO, 2026-12-11): accepted.**
- Q2 (For the PO; tech lead). Criterion 1: claims managers need to change pumps to mark them excluded. Should they be able to change any other detail of a pump, such as its name, serial number, install date or status? Recommended: no, only the exclusion mark; the tech lead confirms in the plan whether every other detail can be kept read-only for them, and says which can't. **Answer (PO, 2026-12-11): accepted. Applied: rule 7, criterion 39. If the plan finds a detail that can't be kept read-only, the PO decides again.**
- Q3 (For the PO). Nothing in this story stops the agent who filed a rejected claim from changing its failure date, what happened, its claim amount or its photos afterwards. The change doesn't re-check the claim or change its reason (rule 2). Recommended: a rejected claim's details are fixed, decided in WC-4 together with design A1 (whether the pump is fixed after submission), because both are about which claims can still be changed. Until then, accept it. **Answer (PO, 2026-12-11): accepted; for WC-4.**
- Q4 (For the PO). File Claim always shows "Claim saved. Add photos on the claim page." after saving (WC-2 criterion 3), even when the claim was just rejected automatically. The form can't show a different message (design 7.2). Recommended: accept; the claim's page shows the status and reason (criterion 15). **Answer (PO, 2026-12-11): accepted.**
- Q5 (For the PO). Section 3.7: the wording of the three rejection reasons and the four new messages is the design's. Recommended: accept as written. **Answer (PO, 2026-12-11): accepted.**

Open, for review:

- Q6 (tech lead). Criteria 6 to 12: the check runs only on Draft claims, so a new claim must be Draft before it is checked. The design lists this as unverified (design 12, the Status default). Recommended: the plan checks it before the first deployment.
- Q7 (tech lead). Criteria 33 to 35 and 38: refusing a pump change on a warranty with claims, and the overlap check, rely on a behaviour the design lists as unverified (design 12, the error in an after-save check). Recommended: the plan checks it before the first deployment.
- Q8 (tech lead; QA). Test users: the claims manager test user has only the base access, and giving it claims manager access changes its base access, which is a step for `/sdd-project WC` (project.md, Test personas). The service head test user isn't created, and at most three test users can be active at a time. Recommended: the tech lead gives the manager test user claims manager access through `/sdd-project WC` before the build; criteria 5, 37 and 41 are tested for the service head by an automated test, and by hand with a user who has only the base access.
- Q9 (QA). Criteria 23 and 38 need two hundred records saved together. Recommended: both are checked by automated tests, not by hand.

Raised by `/sdd-review`, 2026-12-11:

- Q10 (For the PO; tech lead). Rule 5 and criterion 21: in this story only access keeps a rejected claim rejected. Agents, claims managers and the service head can't change a claim's status, but an administrator can move a rejected claim to any status until WC-4 and WC-7 stop moves made by hand. Same pattern as WC-2 Q10. Recommended: rule 5 names the people it covers, and section 4 lists stopping administrators as later work. **Answer (PO, 2026-12-11): accepted. Applied: rule 5, section 4.**
- Q11 (For the PO; QA). Criterion 13 can't be tested for "whose warranty has ended" with the sample data: the only excluded pump, B, has a warranty to 2027, and a failure date can't be in the future (WC-2 rule 5). Recommended: add an excluded pump E whose warranty has ended, and give criterion 13 two concrete cases. **Answer (PO, 2026-12-11): accepted. Applied: sample data, criterion 13.**
- Q12 (For the PO; QA). No criterion covers a failure on a warranty's first day, the other boundary of OQ-2. Recommended: add criterion 47. **Answer (PO, 2026-12-11): accepted. Applied: criterion 47.**
- Q13 (tech lead; PO if confirmed). Criterion 39 and rule 7: a pump's name is required by the platform and very likely has no field-level access setting, so claims managers, who need to edit pumps, could change it. Keeping it fixed would need a check outside WC-3's row in `stories.md`. Recommended: no spec change now; the plan checks the name first, and the PO decides Q2 again before the plan is approved. Open.
- Q14 (tech lead). Criteria 31 to 36: claims managers can edit warranties only if their role inherits the Read/Write that the warranty sharing rule gives the Service Agent role (design 5.4). Design 12 records hierarchy access as proved on Claim, not for access from a sharing rule on Warranty. Recommended: the plan checks it before the first deployment, as for Q6 and Q7. Open.
- Q15 (For the PO). Rule 8 and the Source line cite OQ-22, whose answer is about when a warranty must be active for an extension; OQ-20 is rule 8's source. Design 2.3 cites OQ-22 the same way, for the architect. Recommended: remove OQ-22 from both. **Answer (PO, 2026-12-11): accepted. Applied: Source line, rule 8.**

## 7. Unapproved changes

### U1: Claims managers can also change a pump's name

- **Kind:** change
- **Where:** section 2, rule 7, last sentence; section 3.5, criterion 39, second sentence
- **Wording:** rule 7, last sentence, becomes: "On a pump, claims managers change only the exclusion mark and the pump's name, no other detail." Criterion 39, second sentence, becomes: "They can't change any other detail of a pump, such as its serial number, install date or status, except its name (Q2, Q13)."
- **Proposed by:** Tech lead, 2026-12-11, with `/sdd-plan WC-3`
- **Why:** Q13. A pump's name is required, so the platform gives it no field-level access setting, and claims managers need Edit on pumps to mark them excluded. Keeping the name fixed would need a validation rule on Asset, which is outside WC-3's row in `stories.md` and design 2.2. Claims and warranties refer to the pump record, not its name. If the PO rejects this, the design and story list need that rule first, for the architect and the PO.
- **Relied on by:** `projects/WC/WC-3-eligibility/plan.md` sections 2.6, 3 (B8), 4.1 (criterion 39), 4.3 (`PumpExclusionTest.managerChangesOnlyExclusionAndName`) and 8 (Q13, P3)

### U2: Administrators' system-mode code creating an automatically rejected claim is out of scope

- **Kind:** add
- **Where:** section 4, a new bullet after "Stopping an administrator from moving a rejected claim to another status (WC-4, WC-7)."
- **Wording:** "Stopping an administrator's system-mode code from creating a claim already marked as rejected automatically (WC-4, WC-7)."
- **Proposed by:** Tech lead, 2026-12-11, with `/sdd-review WC-3 plan.md` (P10)
- **Why:** Rule 6 says a new claim starts as Draft "whoever creates it and however". The new-claim rule lets a claim be created as Rejected when Auto Rejected is ticked, and only system-mode code run by an administrator can tick it. Nothing in WC-3's scope can tell that apart from the automatic check. The plan already lists it as a risk (section 6).
- **Relied on by:** None. `projects/WC/WC-3-eligibility/plan.md` section 6 already states the limit.
