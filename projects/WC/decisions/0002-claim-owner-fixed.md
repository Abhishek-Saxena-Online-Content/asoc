Status: Superseded

# 0002: Keep each claim with the agent who filed it, with a validation rule on the owner

- Date: 2026-12-10
- Scope: story WC-2; written by `/sdd-plan` for `projects/WC/WC-2-claims/plan.md`, sections 2.2 and 8 (Q1)
- Departs from: `projects/WC/design.md` section 2.4, which lists WC-2's validation rules on Claim as `Failure_Date_Not_In_Future`, `Claim_Amount_Positive` and `Warranty_Matches_Pump`. This record adds a fourth, `Owner_Fixed`, which the design doesn't have. No standard is departed from.
- Constitution: no exception
- History: 2026-12-10, after approval, one Consequences line reworded to say the spec goes back to Draft only when the PO amends it. The decision is unchanged. Approved again by the tech lead the same day.

## Context

Spec rule 9 and criterion 35 (`projects/WC/WC-2-claims/spec.md`, Approved 2026-12-10) say a claim can't be handed to another agent: its owner stays the agent who filed it. The PO decided this on 2026-12-10 (spec D3).

The design gives no mechanism for it. Claim is Private, with Grant Access Using Hierarchies (design 5.1). On the platform, the owner of a record can change its owner, and so can users above the owner in the role hierarchy, who get the owner's access to the record. Hiding the Change Owner action stops neither: the same change can be made through the API or a data tool. This is from Salesforce experience, not checked in `asoc`; the tests below check it.

The spec's Q1 asked the tech lead to check whether handovers can be stopped simply, and Q6 said that something the design lacks makes the plan a departure from the design.

## Options considered

1. **Follow the design as written.** No mechanism. Criterion 35 fails: owners and managers can change the owner. Rejected.
2. **Leave Change Owner off the claim page only.** Usability, not enforcement (security.md: "Hidden buttons … are usability features, not security"). The API still allows the change. Rejected as the enforcement, kept as usability (plan 2.6).
3. **Validation rule `ISCHANGED(OwnerId)`, no exception.** One declarative rule. It holds for every route that saves the record, and for every user, administrators included. Chosen, subject to the PO's answer on administrators.
4. **The same rule with an exception for a custom permission, held by administrators.** Lets an administrator reassign the claims of an agent who leaves. Adds a custom permission and its assignment, and a business rule the spec doesn't have. Offered to the PO; not chosen unless the PO asks for it.
5. **An Apex trigger that refuses owner changes.** Does the same as option 3 with code. Rejected under constitution principle 3 (declarative first).

## Decision

Add the validation rule `Owner_Fixed` on `Claim__c`, in WC-2:

- Condition: `ISCHANGED(OwnerId)`.
- Message: to be worded by the PO, as section 3.7 of the spec gives every message. Proposed: "A claim stays with the agent who filed it."
- Error field: none, so the message shows at the top of the page.
- Description: says it enforces spec rule 9 and criterion 35, and names this record.

It does not apply on create (`ISCHANGED` is false on insert), so the filing agent becomes the owner as usual. It applies to every later save that changes the owner, by anyone. Approved as option 3, with no administrator exception, before the PO's answer on administrators. If the PO asks for option 4, this record is superseded by a new one, not edited.

## Unverified points

| Unverified point                                                                       | Checked by                                                                        |
| -------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| An owner and a manager above the owner can change a claim's owner without the rule     | Not tested separately: the rule's tests show the change is refused with it        |
| `ISCHANGED(OwnerId)` refuses a change made by the owner and by a manager, in user mode | `ClaimAccessTest.agentAndManagerCannotHandOverClaim`, in validation (plan step 3) |
| The rule refuses an administrator's change too                                         | `ClaimTest.ownerCannotChange`, in validation (plan step 3)                        |
| The Change Owner action in the UI shows the rule's message                             | Not tested: Change Owner is left off the claim page (plan 2.6)                    |
| Setup's Mass Transfer Records tool runs validation rules on custom objects             | Not checked. Administrators only; recorded as a known limit                       |

## Consequences

- The plan's section 2.1 row 4 and the tests above depend on this record. The plan can't be approved before this record is, and it needs the architect's approval because of this departure.
- The spec needs the message in section 3.7. When the PO adds it with `/sdd-spec`, the spec goes back to Draft until the PO approves it again. Until then the spec stays Approved as it is.
- When an agent leaves, their claims stay with them; a deactivated owner still owns them, and managers still see them through the hierarchy. To reassign them, an administrator would have to deactivate the rule, change the owners and reactivate it, which is an authorised org change each time. If that becomes common, option 4 should be revisited.
- WC-4's approval process routes to the owner's manager and a queue; neither changes the owner, so the rule doesn't affect it. Look at this record again if a later story needs to change a claim's owner.

## Approval

- Approved by: Tech lead (Abhishek)
- Date: 2026-12-10

## Superseded

- Date: 2026-12-10
- Decided by: Tech lead (Abhishek)
- Why: in a live session on 2026-12-10, the PO answered the WC-2 plan's Q1: administrators may move claims to another owner. That is option 4 above, which this record did not choose.
- Replaced by: `projects/WC/decisions/0003-claim-owner-fixed-except-reassign.md`, which keeps `Owner_Fixed` but lets through holders of the custom permission `Reassign_Claims`.

## Questions and decisions

None yet.
