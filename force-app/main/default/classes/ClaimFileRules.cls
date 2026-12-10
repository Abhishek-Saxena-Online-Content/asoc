/**
 * Only someone who can edit a claim adds or removes its photos (WC-2 spec rule 8, criteria 45, 47
 * and 48; decision record 0004). The platform lets a user who can only read a record attach and
 * unlink files, so ContentDocumentLinkTrigger calls this class before a link is inserted or deleted.
 *
 * Runs with sharing and reads only the running user's own access to the claims, so it is not
 * system-context work. It writes nothing. Links to any record other than a claim pass untouched.
 */
public with sharing class ClaimFileRules {
  @TestVisible
  private static final String NO_EDIT_ACCESS_MESSAGE = 'Only someone who can edit this claim can add or remove its photos.';

  // UserRecordAccess accepts at most 200 record IDs in one query.
  private static final Integer ACCESS_QUERY_LIMIT = 200;

  /**
   * Adds an error to each link to a claim the running user can't edit. Before insert this stops
   * the file being attached; before delete it stops the file being unlinked.
   * @param links the trigger's links: Trigger.new on insert, Trigger.old on delete
   */
  public static void refuseWithoutEditAccess(List<ContentDocumentLink> links) {
    if (links == null || links.isEmpty()) {
      return;
    }
    Map<Id, List<ContentDocumentLink>> linksByClaim = new Map<Id, List<ContentDocumentLink>>();
    for (ContentDocumentLink link : links) {
      Id entityId = link.LinkedEntityId;
      if (
        entityId == null ||
        entityId.getSObjectType() != Claim__c.SObjectType
      ) {
        continue;
      }
      if (!linksByClaim.containsKey(entityId)) {
        linksByClaim.put(entityId, new List<ContentDocumentLink>());
      }
      linksByClaim.get(entityId).add(link);
    }
    if (linksByClaim.isEmpty()) {
      return;
    }

    Set<Id> editable = editableClaims(linksByClaim.keySet());
    for (Id claimId : linksByClaim.keySet()) {
      if (editable.contains(claimId)) {
        continue;
      }
      for (ContentDocumentLink link : linksByClaim.get(claimId)) {
        link.addError(NO_EDIT_ACCESS_MESSAGE);
      }
    }
  }

  // A trigger run passes at most 200 links, so there this is one query. A larger call is split
  // into sets of 200 IDs, the query's limit, so the number of queries grows only past 200 claims.
  private static Set<Id> editableClaims(Set<Id> claimIds) {
    Set<Id> editable = new Set<Id>();
    List<Id> ids = new List<Id>(claimIds);
    for (Integer start = 0; start < ids.size(); start += ACCESS_QUERY_LIMIT) {
      Set<Id> part = new Set<Id>();
      Integer stop = Math.min(start + ACCESS_QUERY_LIMIT, ids.size());
      for (Integer i = start; i < stop; i++) {
        part.add(ids[i]);
      }
      for (UserRecordAccess access : [
        SELECT RecordId, HasEditAccess
        FROM UserRecordAccess
        WHERE UserId = :UserInfo.getUserId() AND RecordId IN :part
        WITH USER_MODE
      ]) {
        if (access.HasEditAccess) {
          editable.add(access.RecordId);
        }
      }
    }
    return editable;
  }
}
