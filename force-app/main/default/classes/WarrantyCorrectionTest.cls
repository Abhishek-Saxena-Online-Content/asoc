/**
 * WC-3 warranty corrections (plan 4.3): validation rules Pump_Fixed, Start_Date_Fixed and
 * End_Date_Changes_Only_By_Extension with custom permission Correct_Warranty_Details, and the claims
 * check added to Flow Warranty_AfterSave_Validate. The overlap and claims tests pass only while the
 * new Flow version is active (plan steps 4 and 8). Permission cases use user-mode DML inside
 * System.runAs.
 */
@IsTest
private with sharing class WarrantyCorrectionTest {
  private static final String PUMP_MESSAGE = 'Only a claims manager can change the pump, to correct a mistake.';
  private static final String START_MESSAGE = 'Only a claims manager can change the start date, to correct a mistake.';
  private static final String END_MESSAGE = 'The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake.';
  private static final String END_BEFORE_START_MESSAGE = 'End date must be on or after the start date.';
  private static final String OVERLAP_MESSAGE = 'This warranty\'s dates overlap another warranty for the same pump.';
  private static final String HAS_CLAIMS_MESSAGE = 'This warranty already has claims, so its pump can\'t be changed. Record a new warranty for the right pump.';
  private static final Date START_2024 = Date.newInstance(2024, 4, 1);
  private static final Date END_2027 = Date.newInstance(2027, 3, 31);
  private static final Date FAILURE_DATE = Date.newInstance(2026, 12, 2);

  private static User createAgent() {
    return TestDataFactory.createUser(
      'Service_Agent',
      'Claims_Agent_Group',
      null
    );
  }

  private static User createManager() {
    return TestDataFactory.createUser(
      'Claims_Manager',
      'Claims_Manager_Group',
      null
    );
  }

  private static List<Asset> createPumps(Integer n) {
    return TestDataFactory.createPumps(TestDataFactory.createAccounts(1), n);
  }

  // Owned by ownerId, or by the running administrator when ownerId is null.
  private static Warranty__c createWarranty(Id pumpId, Id ownerId) {
    Warranty__c warranty = TestDataFactory.newWarranty(
      pumpId,
      START_2024,
      END_2027
    );
    if (ownerId != null) {
      warranty.OwnerId = ownerId;
    }
    insert warranty;
    return warranty;
  }

  private static Warranty__c stored(Id warrantyId) {
    return [
      SELECT Pump__c, Start_Date__c, End_Date__c
      FROM Warranty__c
      WHERE Id = :warrantyId
    ];
  }

  private static void assertUnchanged(Warranty__c before, Id warrantyId) {
    Warranty__c after = stored(warrantyId);
    Assert.areEqual(
      before.Pump__c,
      after.Pump__c,
      'The pump should be unchanged'
    );
    Assert.areEqual(
      before.Start_Date__c,
      after.Start_Date__c,
      'The start date should be unchanged'
    );
    Assert.areEqual(
      before.End_Date__c,
      after.End_Date__c,
      'The end date should be unchanged'
    );
  }

  private static void assertRuleRefused(
    DmlException e,
    String message,
    Schema.SObjectField field
  ) {
    Assert.areEqual(
      StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,
      e.getDmlType(0),
      'Unexpected failure: ' + e.getMessage()
    );
    Assert.areEqual(
      message,
      e.getDmlMessage(0),
      'The rule should show the spec message'
    );
    Assert.isTrue(
      e.getDmlFields(0).contains(field),
      'The error should show on ' + field + ', got ' + e.getDmlFields(0)
    );
  }

  // Updates as the user in user mode and returns the DmlException, or null if it saved.
  private static DmlException updateAs(User user, SObject change) {
    DmlException failure;
    System.runAs(user) {
      try {
        Database.update(change, AccessLevel.USER_MODE);
      } catch (DmlException e) {
        failure = e;
      }
    }
    return failure;
  }

  // Criterion 27
  @IsTest
  static void agentCreatesWarranty() {
    User agent = createAgent();
    Asset pump = createPumps(1)[0];
    Warranty__c warranty = TestDataFactory.newWarranty(
      pump.Id,
      START_2024,
      END_2027
    );

    Test.startTest();
    System.runAs(agent) {
      Database.insert(warranty, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Warranty__c result = stored(warranty.Id);
    Assert.areEqual(pump.Id, result.Pump__c, 'The pump should be as entered');
    Assert.areEqual(
      START_2024,
      result.Start_Date__c,
      'The start date should be as entered'
    );
    Assert.areEqual(
      END_2027,
      result.End_Date__c,
      'The end date should be as entered'
    );
  }

  // Criteria 28 and 40; B6
  @IsTest
  static void agentRefusedPumpChange() {
    User agent = createAgent();
    List<Asset> pumps = createPumps(2);
    Warranty__c warranty = createWarranty(pumps[0].Id, null);
    Warranty__c before = stored(warranty.Id);

    Test.startTest();
    DmlException e = updateAs(
      agent,
      new Warranty__c(Id = warranty.Id, Pump__c = pumps[1].Id)
    );
    Test.stopTest();

    Assert.isNotNull(e, 'An agent should not change a warranty\'s pump');
    assertRuleRefused(e, PUMP_MESSAGE, Warranty__c.Pump__c);
    assertUnchanged(before, warranty.Id);
  }

  // Criteria 29 and 40; B6
  @IsTest
  static void agentRefusedStartDateChange() {
    User agent = createAgent();
    Warranty__c warranty = createWarranty(createPumps(1)[0].Id, null);
    Warranty__c before = stored(warranty.Id);

    Test.startTest();
    DmlException e = updateAs(
      agent,
      new Warranty__c(
        Id = warranty.Id,
        Start_Date__c = Date.newInstance(2024, 5, 1)
      )
    );
    Test.stopTest();

    Assert.isNotNull(e, 'An agent should not change a warranty\'s start date');
    assertRuleRefused(e, START_MESSAGE, Warranty__c.Start_Date__c);
    assertUnchanged(before, warranty.Id);
  }

  // Criteria 30 and 40; B6
  @IsTest
  static void agentRefusedEndDateChange() {
    User agent = createAgent();
    Warranty__c warranty = createWarranty(createPumps(1)[0].Id, agent.Id);
    Warranty__c before = stored(warranty.Id);

    Test.startTest();
    DmlException e = updateAs(
      agent,
      new Warranty__c(
        Id = warranty.Id,
        End_Date__c = Date.newInstance(2028, 3, 31)
      )
    );
    Test.stopTest();

    Assert.isNotNull(
      e,
      'An agent should not change a warranty\'s end date, even their own'
    );
    assertRuleRefused(e, END_MESSAGE, Warranty__c.End_Date__c);
    assertUnchanged(before, warranty.Id);
  }

  // Criterion 31; B6: the custom permission comes through Claims_Manager_Group
  @IsTest
  static void managerChangesDates() {
    User agent = createAgent();
    User manager = createManager();
    Warranty__c warranty = createWarranty(createPumps(1)[0].Id, agent.Id);
    Date newStart = Date.newInstance(2024, 3, 1);
    Date newEnd = Date.newInstance(2027, 2, 28);

    Test.startTest();
    DmlException e = updateAs(
      manager,
      new Warranty__c(
        Id = warranty.Id,
        Start_Date__c = newStart,
        End_Date__c = newEnd
      )
    );
    Test.stopTest();

    Assert.isNull(e, 'A claims manager should correct the dates: ' + e);
    Warranty__c result = stored(warranty.Id);
    Assert.areEqual(
      newStart,
      result.Start_Date__c,
      'The start date should change'
    );
    Assert.areEqual(newEnd, result.End_Date__c, 'The end date should change');
  }

  // Criterion 31; B3: the manager's role inherits the Edit the sharing rule gives Service Agent
  @IsTest
  static void managerCorrectsWarrantyOwnedOutsideTeam() {
    User manager = createManager();
    Warranty__c warranty = createWarranty(createPumps(1)[0].Id, null);
    Date newEnd = Date.newInstance(2027, 2, 28);

    Test.startTest();
    DmlException e = updateAs(
      manager,
      new Warranty__c(Id = warranty.Id, End_Date__c = newEnd)
    );
    Test.stopTest();

    Assert.isNull(
      e,
      'A claims manager should correct a warranty owned outside their team: ' +
      e
    );
    Assert.areEqual(
      newEnd,
      stored(warranty.Id).End_Date__c,
      'The end date should change'
    );
  }

  // Criterion 32
  @IsTest
  static void managerEndBeforeStartRefused() {
    User manager = createManager();
    Warranty__c warranty = createWarranty(createPumps(1)[0].Id, null);
    Warranty__c before = stored(warranty.Id);

    Test.startTest();
    DmlException e = updateAs(
      manager,
      new Warranty__c(Id = warranty.Id, End_Date__c = START_2024.addDays(-1))
    );
    Test.stopTest();

    Assert.isNotNull(e, 'An end date before the start date should be refused');
    assertRuleRefused(e, END_BEFORE_START_MESSAGE, Warranty__c.End_Date__c);
    assertUnchanged(before, warranty.Id);
  }

  // Criterion 33
  @IsTest
  static void managerOverlapRefused() {
    User manager = createManager();
    Asset pump = createPumps(1)[0];
    Warranty__c first = createWarranty(pump.Id, null);
    insert TestDataFactory.newWarranty(
      pump.Id,
      END_2027.addDays(1),
      Date.newInstance(2028, 3, 31)
    );
    Warranty__c before = stored(first.Id);

    Test.startTest();
    DmlException e = updateAs(
      manager,
      new Warranty__c(
        Id = first.Id,
        End_Date__c = Date.newInstance(2027, 6, 30)
      )
    );
    Test.stopTest();

    Assert.isNotNull(e, 'A correction into an overlap should be refused');
    Assert.areEqual(
      OVERLAP_MESSAGE,
      e.getDmlMessage(0),
      'Unexpected failure: ' + e.getMessage()
    );
    assertUnchanged(before, first.Id);
  }

  // Criterion 34
  @IsTest
  static void managerMovesWarrantyWithoutClaims() {
    User manager = createManager();
    List<Asset> pumps = createPumps(2);
    Warranty__c warranty = createWarranty(pumps[0].Id, null);

    Test.startTest();
    DmlException e = updateAs(
      manager,
      new Warranty__c(Id = warranty.Id, Pump__c = pumps[1].Id)
    );
    Test.stopTest();

    Assert.isNull(e, 'A warranty with no claims should move: ' + e);
    Assert.areEqual(
      pumps[1].Id,
      stored(warranty.Id).Pump__c,
      'The warranty should be on the new pump'
    );
  }

  // Criterion 35; B2: a Draft claim, and a Rejected claim filed by another agent in the team
  @IsTest
  static void pumpChangeRefusedWhenWarrantyHasClaims() {
    User agent = createAgent();
    User otherAgent = createAgent();
    User manager = createManager();
    List<Asset> pumps = createPumps(3);
    Asset excludedPump = pumps[1];
    excludedPump.Warranty_Excluded__c = true;
    update excludedPump;
    Warranty__c withDraft = createWarranty(pumps[0].Id, null);
    Warranty__c withRejected = createWarranty(excludedPump.Id, null);
    Claim__c draftClaim = TestDataFactory.newClaim(pumps[0].Id, FAILURE_DATE);
    System.runAs(agent) {
      Database.insert(draftClaim, AccessLevel.USER_MODE);
    }
    Claim__c rejectedClaim = TestDataFactory.newClaim(
      excludedPump.Id,
      FAILURE_DATE
    );
    System.runAs(otherAgent) {
      Database.insert(rejectedClaim, AccessLevel.USER_MODE);
    }
    Map<Id, Claim__c> claims = new Map<Id, Claim__c>(
      [SELECT Warranty__c, Status__c FROM Claim__c]
    );
    Assert.areEqual(
      withDraft.Id,
      claims.get(draftClaim.Id).Warranty__c,
      'Setup: Draft claim'
    );
    Assert.areEqual(
      'Draft',
      claims.get(draftClaim.Id).Status__c,
      'Setup: Draft claim status'
    );
    Assert.areEqual(
      withRejected.Id,
      claims.get(rejectedClaim.Id).Warranty__c,
      'Setup: rejected claim'
    );
    Assert.areEqual(
      'Rejected',
      claims.get(rejectedClaim.Id).Status__c,
      'Setup: rejected claim status'
    );

    Test.startTest();
    DmlException draftFailure = updateAs(
      manager,
      new Warranty__c(Id = withDraft.Id, Pump__c = pumps[2].Id)
    );
    DmlException rejectedFailure = updateAs(
      manager,
      new Warranty__c(Id = withRejected.Id, Pump__c = pumps[2].Id)
    );
    Test.stopTest();

    for (
      DmlException e : new List<DmlException>{ draftFailure, rejectedFailure }
    ) {
      Assert.isNotNull(
        e,
        'A warranty with a claim should not move to another pump'
      );
      Assert.areEqual(
        HAS_CLAIMS_MESSAGE,
        e.getDmlMessage(0),
        'Unexpected failure: ' + e.getMessage()
      );
    }
    Assert.areEqual(
      pumps[0].Id,
      stored(withDraft.Id).Pump__c,
      'The pump should be unchanged'
    );
    Assert.areEqual(
      excludedPump.Id,
      stored(withRejected.Id).Pump__c,
      'The pump should be unchanged'
    );
  }

  // Criterion 36 (rule 2; spec Q1)
  @IsTest
  static void datesChangeKeepsClaims() {
    User agent = createAgent();
    User manager = createManager();
    Asset pump = createPumps(1)[0];
    Warranty__c warranty = createWarranty(pump.Id, null);
    Claim__c draftClaim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    System.runAs(agent) {
      Database.insert(draftClaim, AccessLevel.USER_MODE);
    }
    // Marked after the first claim, so the second is rejected with the same warranty.
    pump.Warranty_Excluded__c = true;
    update pump;
    Claim__c rejectedClaim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    System.runAs(agent) {
      Database.insert(rejectedClaim, AccessLevel.USER_MODE);
    }

    Test.startTest();
    DmlException e = updateAs(
      manager,
      new Warranty__c(
        Id = warranty.Id,
        Start_Date__c = Date.newInstance(2024, 3, 1),
        End_Date__c = Date.newInstance(2027, 6, 30)
      )
    );
    Test.stopTest();

    Assert.isNull(
      e,
      'Dates of a warranty with claims should be corrected: ' + e
    );
    Map<Id, Claim__c> claims = new Map<Id, Claim__c>(
      [SELECT Warranty__c, Status__c FROM Claim__c]
    );
    Assert.areEqual(
      warranty.Id,
      claims.get(draftClaim.Id).Warranty__c,
      'Draft claim keeps it'
    );
    Assert.areEqual(
      'Draft',
      claims.get(draftClaim.Id).Status__c,
      'Draft claim stays Draft'
    );
    Assert.areEqual(
      warranty.Id,
      claims.get(rejectedClaim.Id).Warranty__c,
      'Rejected claim keeps it'
    );
    Assert.areEqual(
      'Rejected',
      claims.get(rejectedClaim.Id).Status__c,
      'Rejected claim stays Rejected'
    );
  }

  // Criterion 37; B11
  @IsTest
  static void serviceHeadCannotChangeWarranty() {
    User head = TestDataFactory.createUser(
      'Service_Head',
      null,
      new List<String>{ 'Claims_Base' }
    );
    Warranty__c warranty = createWarranty(createPumps(1)[0].Id, null);
    Warranty__c before = stored(warranty.Id);

    Test.startTest();
    System.runAs(head) {
      try {
        Database.update(
          new Warranty__c(
            Id = warranty.Id,
            End_Date__c = Date.newInstance(2027, 6, 30)
          ),
          AccessLevel.USER_MODE
        );
        Assert.fail('The service head should not change a warranty');
      } catch (TypeException e) {
        Assert.areEqual(
          'DML operation UPDATE not allowed on Warranty__c',
          e.getMessage(),
          'Expected the missing Edit permission to stop the change'
        );
      }
    }
    Test.stopTest();

    assertUnchanged(before, warranty.Id);
  }

  // Criterion 38: 200 warranties with claims, on 50 pumps, moved together to 50 empty pumps
  @IsTest
  static void bulkPumpChangeOf200WithClaimsRefused() {
    User manager = createManager();
    List<Asset> pumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(2),
      50
    );
    List<Asset> withWarranties = new List<Asset>();
    List<Asset> empty = new List<Asset>();
    for (Integer i = 0; i < pumps.size(); i++) {
      if (i < 50) {
        withWarranties.add(pumps[i]);
      } else {
        empty.add(pumps[i]);
      }
    }
    // Four adjacent calendar-year warranties per pump, 2022 to 2025, as WarrantyOverlapTest.
    List<Warranty__c> warranties = new List<Warranty__c>();
    for (Asset pump : withWarranties) {
      for (Integer year = 2022; year <= 2025; year++) {
        warranties.add(
          TestDataFactory.newWarranty(
            pump.Id,
            Date.newInstance(year, 1, 1),
            Date.newInstance(year, 12, 31)
          )
        );
      }
    }
    insert warranties;
    List<Claim__c> claims = new List<Claim__c>();
    for (Warranty__c warranty : warranties) {
      claims.add(
        TestDataFactory.newClaim(
          warranty.Pump__c,
          Date.newInstance(warranty.Start_Date__c.year(), 6, 15)
        )
      );
    }
    insert claims;
    Assert.areEqual(
      200,
      [SELECT COUNT() FROM Claim__c WHERE Warranty__c IN :warranties],
      'Setup: every warranty should have one claim'
    );
    List<Warranty__c> moves = new List<Warranty__c>();
    for (Integer i = 0; i < warranties.size(); i++) {
      moves.add(
        new Warranty__c(Id = warranties[i].Id, Pump__c = empty[i / 4].Id)
      );
    }
    List<Database.SaveResult> results;

    Test.startTest();
    System.runAs(manager) {
      results = Database.update(moves, false, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Assert.areEqual(200, results.size(), 'The bulk case needs 200 warranties');
    for (Database.SaveResult result : results) {
      Assert.isFalse(
        result.isSuccess(),
        'No warranty with a claim should move'
      );
      Assert.areEqual(
        HAS_CLAIMS_MESSAGE,
        result.getErrors()[0].getMessage(),
        'Unexpected failure: ' + result.getErrors()
      );
    }
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Warranty__c WHERE Pump__c IN :empty],
      'No warranty should be on the empty pumps'
    );
  }
}
