Status: Approved

# Warranty Claims: business requirements

History: agreed starting point for the course build. Sample data only; no real customer data.

History: 2026-12-10, sections 11 to 14 added to match `templates/sdd-requirements.md`. Structure only: no requirement, rule, numbering or Status changed. How the rest maps to the template is in `project.md`.

## 1. Background

A pump manufacturer sells pumps to hospitals, housing societies and factories. It does not make every part itself: components come from several suppliers.

When an installed pump breaks, the customer calls the service desk. Today the whole process runs in Excel and email: checking warranty cover, approving claims, chasing suppliers for parts, and getting money back for faulty parts. Claims get lost, approvals are slow, nobody can see which claims are late, and faulty parts are rarely returned, so suppliers are never charged.

The business wants the whole process in Salesforce.

## 2. Goals

- Every claim is recorded, owned and tracked from the first call to closure.
- Warranty cover is checked automatically, not from memory or a spreadsheet.
- Expensive claims are approved by the right people, with a record of who approved.
- Agents know quickly whether a replacement part is in stock, so they can give the customer a realistic repair date.
- Faulty parts are returned to the supplier and the cost is recovered.
- Managers can see at a glance how many claims are open, late, settled or waiting.
- Agents can sell warranty extensions to customers whose pumps are still covered.

## 3. People

| Role               | What they do                                                                                                               |
| ------------------ | -------------------------------------------------------------------------------------------------------------------------- |
| Service agent      | Takes the customer's call, files the claim, records the parts needed, offers warranty extensions.                          |
| Claims manager     | Reviews and approves or rejects claims, and closes them after the repair.                                                  |
| Finance controller | Approves high-value claims, above the approval limit.                                                                      |
| Service head       | Watches the dashboard: claims coming in, settled, still open and late.                                                     |
| Supplier           | An outside company. Its systems report part stock and accept return requests through APIs. It never logs in to Salesforce. |

## 4. What the business keeps track of

| Item               | Meaning                                                                                                                            |
| ------------------ | ---------------------------------------------------------------------------------------------------------------------------------- |
| Customer           | The hospital, housing society or factory that owns pumps.                                                                          |
| Pump               | One installed pump at a customer site, identified by its serial number.                                                            |
| Warranty           | The period a pump is covered for. A pump can have more than one over its life.                                                     |
| Claim              | One request to repair a broken pump under warranty. A claim is for one pump and is covered by that pump's warranty, if it has one. |
| Claim part         | A part the repair needs. One claim can need several parts.                                                                         |
| Return request     | A request to send one replaced, faulty part back to its supplier, like a return on Amazon.                                         |
| Warranty extension | Extra cover bought for a pump before its warranty ends.                                                                            |

In Salesforce, customers are Accounts and pumps are Assets (standard objects). The others will be custom objects, as the solution design decides.

## 5. The process

1. **Call.** A customer reports a broken pump to the service desk.
2. **Claim.** The agent files a claim against that pump. The pump and its current warranty are filled in automatically, and the agent adds what happened, the failure date and photos. A new claim starts as Draft.
3. **Eligibility.** The claim is rejected automatically, with a reason, if:
   - the pump is excluded from warranty, for example installed without approval;
   - the pump has no warranty on the claim;
   - the pump failed after its warranty ended.
4. **Submit.** The agent submits the claim. From that moment the 48-hour clock starts.
5. **Approval.** A claims manager approves or rejects the claim. Claims above the approval limit also need the finance controller. Rejections always carry a reason.
6. **Parts.** The agent records the parts the repair needs. For each part, Salesforce asks the supplier whether it is in stock. In stock: the agent can confirm a repair date. Out of stock: the agent knows the date may slip.
7. **Repair and close.** After the repair, the agent marks which parts were actually replaced, and a claims manager closes the claim. Only an approved claim can be closed.
8. **Return.** When a claim closes, one return request is raised with the supplier for each replaced part. The supplier answers with a return reference. If the supplier does not answer or rejects the request, a task is created for the claim owner to follow up, so the money is still recovered.

Claim statuses: **Draft → Submitted → Approved or Rejected → Closed.** A submitted claim waiting for approval can be recalled to Draft.

## 6. Business rules

| Rule                      | Value                                                                                                          |
| ------------------------- | -------------------------------------------------------------------------------------------------------------- |
| Decision deadline (SLA)   | 48 business hours from submission                                                                              |
| Business hours            | Monday to Saturday, 09:00 to 18:00 India time. Nights and Sundays don't count.                                 |
| Approval limit            | Claims above ₹50,000 also need the finance controller                                                          |
| Ownership                 | Every claim has one owner, the agent who filed it. Agents see their own claims; managers see their team's.     |
| Warranty total            | Each warranty shows the total amount of its approved and closed claims, counting every claim, whoever owns it. |
| Late claims               | Checked every night. The owner and their manager are told once when a claim passes its deadline.               |
| Extension lengths         | 12 or 24 months, sold only while the warranty is still active                                                  |
| Extension price per month | Pump under 3 years: ₹1,000. 3 to 5 years: ₹1,500. 5 to 8 years: ₹2,200. 8 years or older: not offered.         |
| Extension discount        | Up to 10%: the agent decides. Above 10%: manager approval. Never above 30%.                                    |

Limits, hours and prices must be changeable by an administrator without a code change.

## 7. Reporting

The service head's dashboard shows:

- open claims by age: 0–7, 8–15, 16–30 and over 30 days;
- claims past their deadline this week;
- claims waiting for approval;
- return requests that failed and need follow-up;
- claims coming in, settled and still open.

## 8. Supplier integration

- **Stock check:** for a part number, the supplier returns the units available.
- **Return request:** for a replaced part, the supplier returns a return reference.
- Calls must never make the agent wait or block a save. Failures are shown on the record, never lost.
- The supplier's address and keys are kept in Salesforce's secure settings, never in code.

## 9. Out of scope

- Invoicing and payments to or from suppliers.
- A customer portal or a supplier portal.
- Scheduling engineers' visits.
- Migrating old Excel data.

## 10. Delivery

The app is built in eight user stories, one at a time, each on its own branch with its own spec, plan and tasks in `projects/WC/<KEY>-<name>/`.

| Story | Business outcome                                                                                   |
| ----- | -------------------------------------------------------------------------------------------------- |
| WC-1  | Warranties recorded against each pump, with valid dates                                            |
| WC-2  | Claims filed from the pump's page, with photos                                                     |
| WC-3  | Ineligible claims rejected automatically with a reason; WC-3b keeps each warranty's approved total |
| WC-4  | Approvals for high-value claims, and the 48-hour clock on every claim                              |
| WC-5  | Part stock checked with the supplier                                                               |
| WC-6  | Late claims flagged every night, and the service head's dashboard                                  |
| WC-7  | Return requests sent to the supplier when a claim closes                                           |
| WC-8  | Warranty extensions quoted, discounted and approved                                                |

## 11. Features

None: written before this template. Section 10 lists the stories instead.

## 12. Non-functional needs

None: written before this template.

## 13. Constraints and assumptions

None: written before this template.

## 14. Questions and decisions

None: written before this template. The questions the requirements left open, OQ-1 to OQ-27, are answered in `projects/WC/design.md` section 11.
