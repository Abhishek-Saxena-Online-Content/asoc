Status: Approved

# 0004: Only users who can edit a claim add or remove its photos, enforced by Apex on file links

- Date: 2026-12-11
- Scope: story WC-2; written for `projects/WC/design.md`, sections 2.4, 4.1 and 4.5, from `projects/WC/WC-2-claims/build.md`, section 5 and Q3
- Departs from: `projects/WC/design.md` section 2.4, "Nothing is built for this: it is the platform's Files behaviour", and section 1, which lists four areas where Apex is used. No standard is departed from.
- Constitution: no exception. Principle 3 asks for the reason Apex is used to be recorded; this record and design 4.1 give it.

## Context

WC-2 spec rule 8 and criterion 45: managers can view a claim's photos but can't add or remove them. The PO accepted this as the platform's default (spec Q9), and the design built nothing for it (2.4), listing it as unverified (12).

The WC-2 build disproved it on 2026-12-11 (build.md section 5, validation `0Afg800000PdXLuCAN`, test `managerCannotAddOrRemovePhotos`). A claims manager who can only read the claim:

- can attach a file to it (refused: false);
- can unlink the agent's file from it (refused: false);
- can't delete the agent's file itself (refused: true).

The org's Files setting "Set file access to Set by Record for files attached to records" is off. Whether turning it on changes this was not checked (build.md section 1, 3.4).

The PO decided on 2026-12-11 that the rule stands (build.md Q3, option 2). It covers everyone who can only read a claim: claims managers, service heads and read-only users. Only users who can edit the claim add or remove its photos. WC-2 delivers it in full; it is not split into a later story. Plan P14 leaves the means to the architect.

## Options considered

1. **Accept the platform's behaviour.** Against the PO's decision. Rejected.
2. **Hide Upload and Remove from managers only**, with a separate page or related list. Usability only. The API, and other screens that list files, still allow both, so criterion 45's "can't do either" would not hold. Rejected.
3. **Turn on the Files setting "Set by Record".** It is an org-wide change that affects every file attached to any record. Nothing shows that it controls who may attach or unlink a file, as opposed to who may see it. Not chosen. It could be looked at again if an org check shows it does the job (Consequences).
4. **A record-triggered Flow on `ContentDocumentLink`.** Declarative first (principle 3). Not chosen: it is unverified whether `ContentDocumentLink` can start a record-triggered Flow, including on delete, and whether a Flow can read the running user's edit access to the claim (Unverified points). If both prove possible, this record is looked at again.
5. **Apex: a thin trigger on `ContentDocumentLink`, with a `with sharing` handler that checks the running user's edit access to the claim.** It holds for every route that adds or removes a link (screens, API, other automation running as the user), and it uses the platform's own access answer rather than restating the sharing model. Chosen.

## Decision

In WC-2:

- **Trigger `ContentDocumentLinkTrigger`** on `ContentDocumentLink`, before insert and before delete, with no logic in it (apex.md, Triggers). It is the one trigger on the object.
- **Handler `ClaimFileRules`**, `with sharing`:
  - From the links in the trigger, picks those whose `LinkedEntityId` is a `Claim__c`. All other links pass untouched, so files on other records are not affected.
  - Reads the running user's access to those claims with one `UserRecordAccess` query per 200 claim IDs, the query's limit, outside any loop (apex.md, Bulk).
  - Refuses, with `addError` on each link, any link to a claim where `HasEditAccess` is false. The message is the PO's to word; proposed: "Only someone who can edit this claim can add or remove its photos." It goes in the WC-2 spec's messages (3.7).
- **What this gives**, with WC-2's sharing (5.1 to 5.4):
  - The owning agent can add photos, and remove the ones they uploaded (criteria 25 and 44).
  - Claims managers, the service head and the finance controller, who can only read a claim, can't add or unlink a photo (criterion 45). Deleting another user's file was already refused by the platform.
  - Administrators can edit every claim, so they pass.
  - From WC-4, managers get Edit on Claim (5.4), so they will be able to add and remove photos on their team's claims. That follows the PO's rule as stated: only users who can edit the claim.
- **No permission set changes.** A trigger needs no Apex class access, and the class is not exposed through `@AuraEnabled`, invocable or REST entry points.
- **Not system context.** The handler runs `with sharing` and reads only the running user's own access, so it isn't listed in design 5.5.

## Unverified points

| Unverified point                                                                                                                                                                             | Checked by                                                                           |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| A `ContentVersion` upload to a claim (the claim page's Upload Files, and `FirstPublishLocationId` in Apex) fails as a whole when the trigger refuses its link, and leaves no file behind     | `managerCannotAddOrRemovePhotos`, unchanged, in WC-2 validation                      |
| Unlinking a file from a record fires before-delete triggers on `ContentDocumentLink`                                                                                                         | The same test's unlink attempt                                                       |
| `UserRecordAccess.HasEditAccess` reports the access the trigger needs, inside a test's `System.runAs`                                                                                        | `managerCannotAddOrRemovePhotos`, `agentAddsPhotosOfAnyType`, `agentRemovesOwnPhoto` |
| Whether `HasEditAccess` is true for the owning agent while the claim is locked by the approval process (from WC-4). If it is, agents can add photos to a submitted claim; if not, they can't | WC-4's plan; the PO decides which is wanted (design 11, A3)                          |
| Whether deleting a whole file (`ContentDocument`) fires the link trigger. It doesn't matter for criterion 45: a manager's delete of the agent's file is already refused                      | Not needed for WC-2; noted for later stories                                         |
| Option 4: whether `ContentDocumentLink` can start a record-triggered Flow, and whether a Flow can read `UserRecordAccess`                                                                    | Not checked. If both hold, this record is looked at again                            |

## Consequences

- The design goes back to Draft for the architect (2.4, 4.1, 4.5, 1, 11, 12 and 13 change). This record must be Approved by the tech lead before the design can be approved again.
- The WC-2 spec gains the refusal message in 3.7, so it goes back to Draft for the PO. Rule 8 and criterion 45 themselves stand as written.
- The WC-2 plan goes back to Draft for the tech lead. It adds the trigger and handler to plan 2.1, adds tests (bulk, other objects' files unaffected, administrator passes, agent adds and removes, manager refused), and runs the validation again with the new test class. `managerCannotAddOrRemovePhotos` stays as it is: it is the test that failed, and it must pass.
- The build stays stopped at plan step 4 until the plan is approved again.
- If a later story adds automation that links files to claims while running as a user without edit access, that story must route it through a user who has edit access, or come back to this record.
- If option 3 or 4 is later shown to do the job, this record is superseded and the Apex removed.

## Approval

- Approved by: Tech lead (Abhishek)
- Date: 2026-12-11

## Questions and decisions

None yet.
