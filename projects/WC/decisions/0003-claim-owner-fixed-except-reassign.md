Status: Approved

# 0003: Keep each claim with the agent who filed it, except for holders of a Reassign Claims permission

- Date: 2026-12-10
- Scope: story WC-2; written by `/sdd-plan` for `projects/WC/WC-2-claims/plan.md`, sections 2.2, 2.6 and 8 (Q1)
- Supersedes: `projects/WC/decisions/0002-claim-owner-fixed.md`, marked Superseded by the tech lead on 2026-12-10
- Departs from: `projects/WC/design.md` section 2.4, which lists WC-2's validation rules on Claim without `Owner_Fixed`, and section 5.4, which has no permission set or custom permission for reassigning claims. No standard is departed from: metadata.md's own pattern for an exemption is a custom permission checked in the rule.
- Constitution: no exception

## Context

Spec rule 9 and criterion 35 say a claim stays with the agent who filed it (PO, 2026-12-10, spec D3). The design gives no mechanism for this. Owners can change the owner of records they own, and managers can too through the role hierarchy (0002, Context).

Decision record 0002 chose a validation rule that blocks every change of owner, administrators included. In a live session on 2026-12-10, the PO answered the plan's Q1: administrators may move claims to another owner, for example when an agent leaves. That is option 4 of 0002, which 0002 did not choose. An approved record is never edited to change its decision, so this record replaces it.

The spec doesn't yet say this. Its rule 9 and criterion 35 are amended by the PO with `/sdd-spec`, and the spec goes back to Draft until the PO approves it again.

## Options considered

1. **0002 as approved: block everyone.** Against the PO's answer. Rejected.
2. **Exempt the System Administrator profile in the rule** (`$Profile.Name`). No new metadata, but it ties the rule to a profile label, which can be renamed or translated, and to a whole profile rather than to a deliberate grant. Every user on that profile gets the exception whether or not they should. Rejected: metadata.md's pattern for an exemption is a custom permission.
3. **A custom permission `Reassign_Claims`, checked in the rule, granted by a permission set `Claims_Reassign` that is assigned only to administrators.** One rule, one custom permission, one permission set, all declarative. The exception is a deliberate, reviewable assignment. Assigning it is an [AUTH] org change. Chosen.
4. **Put the custom permission in an existing permission set.** `Claims_Base` and `Claims_Agent` go to every user or every agent, so either would give the exception to people the PO excluded. Rejected.
5. **An Apex trigger.** Does the same as option 3 with code. Rejected under constitution principle 3.

## Decision

In WC-2:

- **Custom permission `Reassign_Claims`.** Label Reassign Claims. Description: lets the holder change the owner of a claim, for example to move a leaver's claims; spec rule 9, this record.
- **Permission set `Claims_Reassign`.** Grants `Reassign_Claims` and nothing else. No object, field, tab or app access: an administrator already has that through their profile. Description says it is for administrators only, and names this record.
- **Validation rule `Owner_Fixed` on `Claim__c`.**
  - Condition: `AND(ISCHANGED(OwnerId), NOT($Permission.Reassign_Claims))`.
  - Message: "A claim stays with the agent who filed it." (PO, 2026-12-10).
  - Error field: none, so the message shows at the top of the page.
  - Description: enforces spec rule 9 and criterion 35, with the exception for `Reassign_Claims`, and names this record.
- **Assignment.** Deploying `Claims_Reassign` assigns it to no one. Assigning it to the administrators the tech lead names is a separate [AUTH] step in the plan, after delivery.

`ISCHANGED` is false on create, so the filing agent becomes the owner as usual. Managers and agents, including the owner, can't change the owner. A holder of `Reassign_Claims` can, provided they can edit the claim, which administrators can.

## Unverified points

| Unverified point                                                                                                       | Checked by                                                                        |
| ---------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| The rule refuses a change of owner by the owner and by a manager, in user mode                                         | `ClaimAccessTest.agentAndManagerCannotHandOverClaim`, in validation (plan step 3) |
| The rule refuses an administrator without `Claims_Reassign`                                                            | `ClaimTest.ownerCannotChangeWithoutReassign`, in validation                       |
| The rule lets through a user who holds `Claims_Reassign` (the running administrator, assigned in the test)             | `ClaimTest.reassignPermissionAllowsOwnerChange`, in validation                    |
| `$Permission` in a validation rule sees a custom permission granted through a permission set assigned in the same test | The same test                                                                     |
| How an administrator changes the owner on screen, given that the plan leaves Change Owner off the claim page (P6)      | Open: see Consequences                                                            |
| Setup's Mass Transfer Records tool runs validation rules on custom objects                                             | Not checked. Administrators only; recorded as a known limit                       |

## Consequences

- The plan changes before it can be approved: `Owner_Fixed`'s condition and message in 2.2; the custom permission and `Claims_Reassign` in 2.1 and 2.6; the two tests above in 4.3; an [AUTH] assignment of `Claims_Reassign` under "Required after delivery" in section 6; and the reference to 0002 replaced by this record. The plan still needs the architect's approval for the departure from the design.
- The spec changes: rule 9 or criterion 35 gains the exception, and section 3.7 the message. The PO amends it.
- How administrators change the owner on screen. The plan (P6) leaves Change Owner off the claim page's actions, and a layout's actions show to every user who opens the page. Two choices, for the tech lead with the PO:
  - Keep it off the page. Administrators change the owner from the Claims list view's Change Owner button (not yet confirmed for this object in `asoc`), or with a data tool. Agents never see an action that would only fail.
  - Put Change Owner back on the page. Administrators use it directly; agents and managers who click it get the rule's message.
- Who holds `Claims_Reassign` is a list of named people, kept in the org, not in source. Review it when administrators change.
- 0002 stays as it is until this record is approved. The tech lead then marks 0002 Superseded and fills in its Superseded section, naming this record.

## Approval

- Approved by: Tech lead (Abhishek)
- Date: 2026-12-10

## Questions and decisions

None yet.
