/**
 * The only trigger on ContentDocumentLink. No logic here: ClaimFileRules refuses a file link added
 * to or removed from a claim by a user who can't edit the claim (spec rule 8; decision record 0004).
 */
trigger ContentDocumentLinkTrigger on ContentDocumentLink(
  before insert,
  before delete
) {
  switch on Trigger.operationType {
    when BEFORE_INSERT {
      ClaimFileRules.refuseWithoutEditAccess(Trigger.new);
    }
    when BEFORE_DELETE {
      ClaimFileRules.refuseWithoutEditAccess(Trigger.old);
    }
  }
}
