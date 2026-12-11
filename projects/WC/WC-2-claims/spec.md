Status: Approved

Approved: PO, 2026-12-11

# WC-2: Claims filed from the pump's page, with photos

History: 2026-12-10, amended with the PO's answers recorded in `projects/WC/WC-2-claims/plan.md` section 8 (Q1, Q7, Q11, P1, P4, P13 and P16): rule 9, criteria 2, 3, 12, 22, 29 and 35, the new criterion 46, section 3.7, section 4 and D3. The Source line corrected (Q17). Back to Draft for the PO's approval, and approved again by the PO the same day.

History: 2026-12-10, amended with the PO's answer to P17 in `projects/WC/WC-2-claims/plan.md` section 8: criterion 35 and the "When" of section 3.7's owner message. Back to Draft for the PO's approval, and approved again by the PO the same day.

History: 2026-12-10, QA's answers recorded from `projects/WC/WC-2-claims/plan.md` section 8: Q4 and Q16 accepted; the wording of criteria 22 (Q11) and 35 (P17) confirmed. No content changes, so the spec stays Approved.

History: 2026-12-11, amended from the WC-2 build's finding (`projects/WC/WC-2-claims/build.md`, section 5 and Q3), the PO's decision that rule 8 stands for everyone who can only read a claim, and the approved design (section 2.4) and decision record 0004: rule 8, criterion 45, the new criteria 47 and 48, section 3.7, Q9 and the Source line. New question Q18, answered by the PO. Back to Draft for the PO's approval, and approved again by the PO the same day.

Source: `projects/WC/stories.md` (the WC-2 row), `projects/WC/requirements.md` (sections 3 to 6 and 10) and `projects/WC/design.md` (sections 2.4, 4.2, 4.3, 5 and 7, and the answers OQ-2, OQ-5, OQ-6, OQ-25 and OQ-26 in section 11), with decision record `projects/WC/decisions/0004-claim-photos-only-by-editors.md` (rule 8).

Depends on: WC-1 (warranties recorded against each pump), merged.

## 1. The story

As a service agent, I want to file a claim from the broken pump's page, with the pump's warranty filled in for me and photos attached, so that every claim is recorded, owned and tracked from the first call.

Today claims are kept in Excel and email, and they get lost. After this story, an agent taking a customer's call opens the pump, files a claim with the failure date, what happened and the expected repair cost, and adds photos to it. The pump and its warranty are filled in automatically. Each claim belongs to the agent who filed it, and starts as Draft. The agent's managers can see their team's claims; other agents can't.

Checking eligibility, submitting and approving claims come in later stories (section 4). Until then every claim stays Draft.

## 2. Business rules

| #   | Rule                                                                                                                                                                                                                                                                                                                                                                                         | Source                                                      |
| --- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| 1   | A claim is for one pump. The agent files it from that pump's page, and the pump is filled in from the page. On a Draft claim, the agent can change the pump to correct a mistake.                                                                                                                                                                                                            | Requirements 4 and 5.2; PO, 2026-12-10; Q8                  |
| 2   | A claim's warranty is filled in automatically: the pump's warranty with the latest start date on or before the failure date. If the pump has no such warranty, the claim has no warranty.                                                                                                                                                                                                    | Requirements 5.2; OQ-2                                      |
| 3   | The warranty is worked out again whenever the pump or failure date of a Draft claim changes. A claim's warranty always belongs to the claim's own pump.                                                                                                                                                                                                                                      | Design 2.4 and 4.3                                          |
| 4   | A new claim starts as Draft.                                                                                                                                                                                                                                                                                                                                                                 | Requirements 5.2                                            |
| 5   | The failure date is required, and can't be later than today (India time).                                                                                                                                                                                                                                                                                                                    | Design 2.4; requirements 6 (India time)                     |
| 6   | The claim amount is the agent's estimate of the repair cost, in rupees. It may be left blank while the claim is Draft. When entered, it must be greater than zero.                                                                                                                                                                                                                           | OQ-5; design 2.4                                            |
| 7   | What happened is optional free text, up to 5,000 characters.                                                                                                                                                                                                                                                                                                                                 | Design 2.4                                                  |
| 8   | Photos are optional. Any file type is accepted. They are added on the claim's page after the claim is saved. Only someone who can edit the claim can add photos to it or remove them, and whoever uploaded a photo can remove it. Everyone else who can see the claim, such as the agent's manager and the service head, can view its photos but can't add or remove them, however they try. | OQ-6; design 2.4 and 7.2; Q9; build Q3; decision 0004       |
| 9   | Every claim has one owner, a service agent: the agent who filed it, and it stays with that agent. Only an administrator can move a claim to another service agent, for example when an agent leaves. The system doesn't check that the new owner is a service agent. Agents see their own claims; managers see their team's.                                                                 | Requirements 6 (Ownership); PO, 2026-12-10; plan Q1 and P16 |
| 10  | Only service agents file claims. Claims managers don't.                                                                                                                                                                                                                                                                                                                                      | Requirements 3; OQ-25                                       |
| 11  | Agents, managers and the service head can't remove a claim, so claim history is kept. Administrators can still remove claims; this is an accepted exception.                                                                                                                                                                                                                                 | Design 5.4; Q10                                             |

## 3. Acceptance criteria

In these criteria:

- "agent" means a service agent: a user who takes customers' calls and files claims (requirements 3);
- "the agent's manager" means a claims manager or the service head, above the agent in the reporting line (requirements 6, design 5.2);
- "other agent" means a second service agent who did not file the claim;
- "user without agent access" means anyone who can use the Warranty Claims app but is not a service agent;
- "today" means today's date in India time.

### 3.1 Filing a claim

1. On a pump's page, an agent sees a File Claim button.
2. The agent clicks File Claim and sees a form with the pump already filled in, the failure date (marked required), what happened and the claim amount. The failure date's help text says the warranty is filled in when they save.
3. The agent enters a failure date of yesterday, a description and a claim amount of ₹48,000, and saves. A claim is created with a number in the form CLM-00001, the pump from the page, Status Draft, and the agent as owner. The agent sees "Claim saved. Add photos on the claim page."
4. The agent saves a claim with only the failure date entered. It is saved, with what happened and the claim amount blank.
5. The agent tries to save without a failure date. The claim is not saved, and the agent is told the failure date is required.
6. The agent enters today as the failure date. The claim is saved.
7. The agent enters tomorrow as the failure date. The claim is not saved, and the agent sees "The failure date can't be in the future." on the failure date.
8. The agent enters a claim amount of ₹0. The claim is not saved, and the agent sees "Enter a claim amount greater than zero." on the claim amount.
9. The agent enters a negative claim amount, such as -₹100. The claim is refused with the same message as criterion 8.
10. The agent enters a claim amount of ₹0.01. The claim is saved.
11. The agent enters exactly 5,000 characters in what happened. The claim is saved with the full text. More than 5,000 characters can't be entered or saved.
12. On the Claims tab of the Warranty Claims app, an agent sees their claims but is not offered a way to start a new claim there. The Claims list on a pump's page offers no way to start one either. On screen, claims are started only with File Claim on a pump's page. This criterion is about screens only (plan P13).
13. A user without agent access does not see File Claim on a pump's page, and can't create a claim any other way.

### 3.2 The claim's warranty

In these criteria the sample pump has two warranties: 01/04/2022 to 31/03/2024, and 01/04/2024 to 31/03/2027.

14. The agent files a claim with failure date 02/12/2026. When saved, the claim's warranty is the 2024 to 2027 warranty.
15. The agent files a claim with failure date 01/04/2024, the day the second warranty starts. The claim's warranty is the 2024 to 2027 warranty.
16. The agent files a claim with failure date 31/03/2024, the last day of the first warranty. The claim's warranty is the 2022 to 2024 warranty.
17. The agent files a claim with failure date 15/03/2022, before either warranty starts. The claim is saved as Draft with no warranty.
18. The agent files a claim for a pump that has no warranties. The claim is saved as Draft with no warranty.
19. A pump's only warranty ended on 31/03/2024 and the agent files a claim with failure date 01/06/2024. The claim's warranty is that ended warranty. Deciding that the claim isn't covered is WC-3's work (section 4).
20. On a Draft claim, the agent changes the failure date from 02/12/2026 to 10/01/2023. When saved, the claim's warranty changes to the 2022 to 2024 warranty. Changing it to a date before any warranty starts clears the warranty.
21. The agent can't choose or change the claim's warranty by hand: it is shown, but can't be edited.
22. An administrator changes a Draft claim's warranty to another pump's warranty, without changing the pump or failure date. The claim is not saved, and they see "The warranty must belong to the claim's pump."
23. A new warranty is added to a pump that already has Draft claims. Those claims keep their warranty until their pump or failure date changes.
24. Two hundred claims are saved together by an automated test, for several pumps with different failure dates. Each claim gets the right warranty for its own pump and failure date, as in criteria 14 to 18.

Added after review (Q8):

43. On a Draft claim with failure date 02/12/2026, the agent changes the pump to a second pump whose only warranty runs from 01/01/2026 to 31/12/2027. When saved, the claim's pump is the second pump and its warranty is the second pump's warranty. Changing it to a pump with no warranty on the failure date clears the warranty.

### 3.3 Photos

25. On a saved claim's page, the agent who owns it can upload one or more photos, and sees each file listed on the claim.
26. The agent uploads a file that is not a picture, such as a PDF. It is accepted and listed.
27. A claim with no photos can be saved and used as normal; the photos area shows that there are none.
28. Anyone who can see the claim can see and open its photos. Someone who can't see the claim can't see its photos.

Added after review (Q9):

44. The agent removes a photo they uploaded. It no longer shows on the claim, and the claim is otherwise unchanged.
45. The agent's manager can open the claim's photos, but can't upload a photo to the claim or remove one from it. If they try, nothing is added or removed, and they see "Only someone who can edit this claim can add or remove its photos."

Added after the build (build Q3, decision 0004):

47. The service head, and anyone else who can see a claim but can't edit it, is refused in the same way as criterion 45, including when they try to add several photos at once. The claim's own photos are unchanged.
48. Photos and files on other records, such as a pump or a warranty, can still be added and removed as before this story.

### 3.4 Status

29. Every claim filed in this story is Draft. The claim's page shows the stages Draft, Submitted, Approved, Closed and Rejected, in that order, with Draft marked as the current stage.
30. An agent can't change a claim's status by hand, on the form, on the claim's page or through the stages shown.

### 3.5 Who can see and do what

31. An agent sees the claims they filed, and can change the pump, the failure date, what happened and the claim amount on their own Draft claims.
32. An agent can't see or open a claim filed by another agent, from the Claims tab, the pump's page, a search or a direct link.
33. The agent's manager can see every claim filed by the agents in their team, including its photos.
34. The service head can see every claim.
35. The claim's owner, another agent, the agent's manager and the service head can't hand a claim to someone else; the owner stays the agent who filed it. Anyone who can edit the claim and tries sees "A claim stays with the agent who filed it."
36. No agent, including the claim's owner, and no manager or service head can remove a claim. Administrators can (rule 11).
37. Every user of the app can still read every warranty, as in WC-1, so an agent can see which warranty a claim was given.

### 3.6 What users see on screen

38. The pump's page shows a Claims list with each of the pump's claims the user can see, newest first: its number, status, failure date and claim amount. A pump with no visible claims shows an empty list.
39. The claim's page shows, at the top, the claim number, the stages bar, the pump, the warranty and the status. Below are the failure date, claim amount and what happened, then the photos with an upload button.
40. The Warranty Claims app has a Claims tab listing the claims the user can see.
41. Filing a claim and uploading photos work with the keyboard alone, and a screen reader announces each field's label, the required failure date, and each error message.
42. The screens are checked on desktop browsers only. Mobile is not part of this story.

Added after the plan's questions (Q1, P16):

46. An administrator moves a claim to another service agent. The claim's owner is now that agent, who sees it with their own claims. The agent who filed it no longer sees it (criterion 32).

### 3.7 Messages

| Where                   | When                                                                                                          | Exact wording                                                                                    |
| ----------------------- | ------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| Failure date            | The failure date is later than today                                                                          | The failure date can't be in the future.                                                         |
| Claim amount            | A claim amount of zero or less is entered                                                                     | Enter a claim amount greater than zero.                                                          |
| Warranty                | The warranty belongs to a different pump                                                                      | The warranty must belong to the claim's pump.                                                    |
| Failure date            | The failure date is blank                                                                                     | The platform's standard "required" message.                                                      |
| Failure date help text  | Always available on the failure date                                                                          | The date the pump failed. Used to check warranty cover. The warranty is filled in when you save. |
| After File Claim        | The claim is saved                                                                                            | Claim saved. Add photos on the claim page.                                                       |
| Top of the claim's page | Someone who can edit the claim, other than an administrator, tries to change the claim's owner                | A claim stays with the agent who filed it.                                                       |
| Claim's photos          | Someone who can see the claim but can't edit it tries to add a photo to it or remove one (criteria 45 and 47) | Only someone who can edit this claim can add or remove its photos.                               |

## 4. Out of scope

- Rejecting ineligible claims automatically, with a reason, and checking that a new claim starts as Draft whoever creates it (WC-3).
- The claims manager's access, including marking pumps as excluded from warranty (WC-3).
- Each warranty's total of approved claims (WC-3b).
- Submitting, recalling, approving and rejecting claims; the 48-hour clock; making the claim amount required before submission and fixed after it; the finance controller's access to high-value claims (WC-4).
- Recording parts and checking supplier stock (WC-5).
- Late claims and the service head's dashboard (WC-6).
- Closing claims, and return requests to suppliers (WC-7).
- Warranty extensions (WC-8).
- Filing claims or adding photos on mobile devices (not planned; PO, 2026-12-10).
- Agents, managers or the service head handing a claim to another agent (not planned; PO, 2026-12-10). Only administrators can move a claim (rule 9).
- Required photos, or limits on file type (not planned; OQ-6).

## 5. Impact on other teams

None: one team (design OQ-26).

## 6. Questions and decisions

Decided by the PO, 2026-12-10, while drafting:

- D1. The pump's page shows the pump's claims in this story (criterion 38), as the design's pump page (7.1) shows. The WC-2 row in `projects/WC/stories.md` was amended to name it on 2026-12-10, and the PO approved the amended story list the same day (Q5).
- D2. Claims are started only from the pump's page, not from the Claims tab (criterion 12).
- D3. A claim stays with the agent who filed it and can't be handed to another agent (criterion 35). Amended by the PO, 2026-12-10 (plan Q1 and P16): an administrator can move it to another service agent (rule 9, criterion 46).
- D4. Desktop only; mobile is out of scope (criterion 42).

Open, for review:

- Q1 (tech lead). Criterion 35: check that owners can be stopped from handing their own claims to another agent, and how. If it can't be done simply, the PO decides again. **Answered in the plan's section 8 (tech lead and PO, 2026-12-10): handovers are refused with the message "A claim stays with the agent who filed it.", and administrators may move claims to another service agent. Applied: rule 9, criteria 35 and 46, section 3.7, section 4 and D3.**
- Q2 (tech lead). Criterion 12: check that starting a claim from the Claims tab can be removed without affecting the tab's list of claims.
- Q3 (tech lead). Criterion 13: until WC-3 and WC-4 add the manager, finance and service-head access, which users exist in the development org to test "user without agent access" and "the agent's manager" (criteria 13, 33, 34)? Assigning users is an authorised org change.
- Q4 (QA). Criterion 24 needs two hundred claims saved together. Confirm it is checked by an automated test rather than by hand. **Answer (QA, 2026-12-10, plan Q4): accepted, by the automated test `bulkInsertOf200AcrossPumps`.**

Review, 2026-12-10 (`/sdd-review`). Answers from the PO, 2026-12-10; questions for the tech lead and QA are still open:

- Q5 (PO). The story list was amended for D1 and is back to Draft, and D1 still says the WC-2 row doesn't name the Claims list. Recommended: the PO approves the amended story list before approving this spec, not only before the plan, and D1 is updated to say the row was amended on 2026-12-10. **Answer (PO, 2026-12-10): accepted.**
- Q6 (tech lead). Q1 and Q2 can change criteria 35 and 12, so they block approval; Q3 and Q4 are for the plan. On Q1, owners can usually hand over records they own, and the design has nothing that stops it. Recommended: answer Q1 and Q2 before the PO approves, and carry Q3 and Q4 into the plan. If stopping handovers needs something the design lacks, the plan departs from the design and the architect approves it. **Answer (PO, 2026-12-10): recommendation overruled. The questions for the tech lead and QA (Q1 to Q4, Q7, Q11 to Q13, Q16 and Q17) are taken up during the plan, and don't block approval. An answer there that changes a criterion sends this spec back to Draft.**
- Q7 (tech lead). Criterion 2 and section 3.7: the two notes on the File Claim form. The design uses no custom screens, and a standard form shows fields; it may not be able to show fixed text. Recommended: the tech lead confirms how the notes are shown before approval. If they can't be shown, the PO chooses between help text on a field and dropping them; a custom screen departs from the design and needs the architect. **Answer (PO, 2026-12-10, plan Q7 and P1): the form can't show fixed text. The warranty note goes in the failure date's help text, and the photos note becomes the message shown after saving. Applied: criteria 2 and 3, section 3.7.**
- Q8 (For the PO). Can an agent change the pump on a Draft claim? Rule 3 assumes so; criterion 31 doesn't list it. Recommended: yes, on Draft claims, to correct a mistake, with a criterion that the warranty is then worked out again for the new pump. **Answer (PO, 2026-12-10): accepted.**
- Q9 (For the PO). Who can remove photos, and can managers add them? Criterion 25 covers only the owner uploading. Recommended: the platform's default, confirmed by the tech lead first (likely: whoever uploaded a photo can remove it; managers can view photos only), with criteria added for both. **Answer (PO, 2026-12-10): accepted.** **Overturned, 2026-12-11:** the WC-2 build showed the platform lets a manager who can only read a claim add a photo to it and remove another user's photo from it (`build.md` section 5, Q3). The PO decided the rule stands for everyone who can only read a claim, and the design enforces it (design 2.4, decision 0004). Applied: rule 8, criteria 45, 47 and 48, section 3.7.
- Q10 (For the PO). Rule 11 and criterion 36 say no one can remove a claim, and criterion 22 says "anyone who tries"; administrators can still remove claims. Recommended: name the people the rule covers (agents, managers and the service head), and state that administrators are an accepted exception. **Answer (PO, 2026-12-10): accepted.**
- Q11 (QA). Criterion 22 can't be tested as written: agents can't edit the warranty (criterion 21), and the automatic fill replaces it when the claim is new or its pump or failure date changes. Recommended: "An administrator changes a Draft claim's warranty to another pump's warranty, without changing the pump or failure date. The claim is not saved, and they see the message." **Answer (PO, 2026-12-10, plan Q11): accepted. Applied: criterion 22.** **Confirmed (QA, 2026-12-10): the wording of criterion 22 stands.**
- Q12 (tech lead). Rule 5, criteria 6 and 7: the platform works out "today" from each user's own time zone, not the org's. Recommended: criteria unchanged; the plan checks every app user's time zone is India time, and QA tests criteria 6 and 7 with such a user. **Open.**
- Q13 (tech lead). Criteria 33 and 34: managers and the service head see their team's claims through the reporting line, but also need read access to claims, which the design gives through the access every app user gets. The WC-2 row names only agent access. Recommended: the plan adds read access to claims for every app user in WC-2, as the design says each story adds its access; Q3 chooses the test users. **Open.**
- Q14 (tech lead; PO for criterion 12). The pump page's Claims list (criterion 38) may offer its own "New", a second way to start a claim without the form's notes; criterion 24's "for example by a data load" suggests a route criterion 12 rules out. Recommended: criterion 12 adds that the pump's Claims list offers no "New", and criterion 24 says "by an automated test". **Answer (PO, 2026-12-10): accepted. The tech lead still confirms it can be built.**
- Q15 (For the PO). Criterion 38 doesn't give the order of the pump page's Claims list. Recommended: newest first, as design 7.1 shows. **Answer (PO, 2026-12-10): accepted, newest first.**
- Q16 (QA). Section 3.7: the failure-date "required" message isn't given word for word. Recommended: accept it; criterion 5 checks that a "required" message appears on the failure date, and the platform's wording isn't checked. **Answer (QA, 2026-12-10, plan Q16): accepted.**
- Q17 (tech lead or PO). The Source line lists OQ-10, which nothing cites, and leaves out design 4.3 (rule 3) and OQ-26 (section 5). Recommended: add design 4.3 and OQ-26, and drop OQ-10. **Applied, 2026-12-10, when the spec was next amended (plan Q17).**
- Q18 (For the PO). Section 3.7: the wording of the message shown when someone who can only read a claim tries to add or remove a photo. Decision record 0004 proposes "Only someone who can edit this claim can add or remove its photos." Recommended: accept it. **Answer (PO, 2026-12-11): accepted.**

Applied to the spec, 2026-12-10: the accepted answers to Q5 (D1), Q8 (rules 1 and 3, criteria 31 and 43), Q9 (rule 8, criteria 44 and 45), Q10 (rule 11, criterion 36), Q14 (criteria 12 and 24) and Q15 (criterion 38). New criteria take the next numbers, 43 to 45, so the numbers cited above still hold. The open questions are not applied.

Amended, 2026-12-10, from the PO's answers in `projects/WC/WC-2-claims/plan.md` section 8:

- Q1 and P16: rule 9, criteria 35 and 46, section 3.7, section 4 and D3. Administrators may move a claim to another service agent; the system doesn't check the new owner.
- Q7 and P1: criteria 2 and 3, and section 3.7. The two notes are the failure date's help text and the message shown after saving.
- Q11: criterion 22. Wording confirmed by QA, 2026-12-10.
- P4: criterion 29. The stages are shown in the order Draft, Submitted, Approved, Closed, Rejected.
- P13: criterion 12 applies to screens only. An agent can still create a claim another way, for example with a data tool (plan section 6).
- Q17: the Source line.

Amended, 2026-12-10, from the PO's answer to P17 in `projects/WC/WC-2-claims/plan.md` section 8: criterion 35 and section 3.7. All four people are still refused and the owner is unchanged; the message is shown only to those who can edit the claim. In this story that is the owner: another agent can't see the claim (criterion 32), and the manager and the service head can only read it, so they are refused with the platform's own message. Wording confirmed by QA, 2026-12-10.

The plan records the answers to Q2, Q4, Q12 to Q14 and Q16. None of them changes a criterion. Q3 (test users) is still open for the tech lead and changes no criterion.

Amended, 2026-12-11, from the WC-2 build's Q3 and the PO's decision the same day: rule 8, criterion 45, the new criteria 47 and 48, and section 3.7 (Q9, Q18). New criteria take the next numbers, so the numbers cited above still hold. Criterion 45 no longer says the manager is not offered a way to upload: decision record 0004 chose not to hide the upload and remove buttons (its option 2), so the attempt is refused with the message instead. From WC-4 managers can edit their team's claims, and so can add and remove photos on them (design 2.4).
