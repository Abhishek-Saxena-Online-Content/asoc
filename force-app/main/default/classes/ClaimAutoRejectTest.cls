/**
 * WC-3 automatic rejection (plan 4.3): Flow Claim_BeforeSave_AutoReject, run after
 * Claim_BeforeSave_SetWarranty, and validation rule Status_New_Claim_Is_Draft. These tests pass
 * only while both Flows are active (plan steps 4 and 8). Status is never set on a normal insert, so
 * the picklist default is what the entry conditions see (B1).
 *
 * Fixture, the spec's sample data (section 3): pump A with warranties 01/04/2022-31/03/2024 and
 * 01/04/2024-31/03/2027; B with 01/04/2024-31/03/2027, excluded; C with 01/04/2021-31/03/2024;
 * D with none; E with 01/04/2021-31/03/2024, excluded.
 *
 * Claims are filed by an agent in user mode unless the criterion names an administrator. The new
 * fields are read as the agent: the administrator running the tests has no field permission on
 * them (platform-facts, B12).
 */
@IsTest
private with sharing class ClaimAutoRejectTest {
  private static final String REASON_EXCLUDED = 'The pump is excluded from warranty.';
  private static final String REASON_NO_WARRANTY = 'The claim has no warranty.';
  private static final String REASON_AFTER_END = 'The pump failed after its warranty ended.';
  private static final String NEW_CLAIM_MESSAGE = 'A new claim starts as Draft.';
  private static final String INACCESSIBLE = 'fields being inaccessible';
  private static final String DRAFT = 'Draft';
  private static final String REJECTED = 'Rejected';

  private static final Date D_2026_12_02 = Date.newInstance(2026, 12, 2);
  private static final Date D_2022_03_15 = Date.newInstance(2022, 3, 15);
  private static final Date D_2024_06_01 = Date.newInstance(2024, 6, 1);
  private static final Date D_2024_03_31 = Date.newInstance(2024, 3, 31);
  private static final Date D_2024_04_01 = Date.newInstance(2024, 4, 1);
  private static final Date D_2024_03_15 = Date.newInstance(2024, 3, 15);
  private static final Date D_2021_03_15 = Date.newInstance(2021, 3, 15);

  private static Map<String, Id> pumps;
  private static Map<String, Warranty__c> warranties;

  @TestSetup
  static void createFixture() {
    Account customer = TestDataFactory.createAccounts(1)[0];
    List<Asset> created = new List<Asset>();
    for (String key : new List<String>{ 'A', 'B', 'C', 'D', 'E' }) {
      created.add(
        new Asset(
          Name = 'WC3 Pump ' + key,
          AccountId = customer.Id,
          Warranty_Excluded__c = (key == 'B' ||
          key == 'E')
        )
      );
    }
    insert created;
    TestDataFactory.createWarranties(
      new List<Warranty__c>{
        TestDataFactory.newWarranty(
          created[0].Id,
          Date.newInstance(2022, 4, 1),
          Date.newInstance(2024, 3, 31)
        ),
        TestDataFactory.newWarranty(
          created[0].Id,
          Date.newInstance(2024, 4, 1),
          Date.newInstance(2027, 3, 31)
        ),
        TestDataFactory.newWarranty(
          created[1].Id,
          Date.newInstance(2024, 4, 1),
          Date.newInstance(2027, 3, 31)
        ),
        TestDataFactory.newWarranty(
          created[2].Id,
          Date.newInstance(2021, 4, 1),
          Date.newInstance(2024, 3, 31)
        ),
        TestDataFactory.newWarranty(
          created[4].Id,
          Date.newInstance(2021, 4, 1),
          Date.newInstance(2024, 3, 31)
        )
      }
    );
  }

  // Pumps by A to E; warranties by pump and start year, such as A-2024.
  private static void loadFixture() {
    pumps = new Map<String, Id>();
    Map<Id, String> keysById = new Map<Id, String>();
    for (Asset pump : [
      SELECT Id, Name
      FROM Asset
      WHERE Name LIKE 'WC3 Pump %'
    ]) {
      String key = pump.Name.right(1);
      pumps.put(key, pump.Id);
      keysById.put(pump.Id, key);
    }
    warranties = new Map<String, Warranty__c>();
    for (Warranty__c warranty : [
      SELECT Id, Pump__c, Start_Date__c, End_Date__c
      FROM Warranty__c
    ]) {
      warranties.put(
        keysById.get(warranty.Pump__c) + '-' + warranty.Start_Date__c.year(),
        warranty
      );
    }
  }

  private static Id warrantyId(String key) {
    return warranties.get(key).Id;
  }

  private static User createAgent() {
    return TestDataFactory.createUser(
      'Service_Agent',
      'Claims_Agent_Group',
      null
    );
  }

  private static Claim__c newClaim(String pumpKey, Date failureDate) {
    return TestDataFactory.newClaim(pumps.get(pumpKey), failureDate);
  }

  // The agent files the claims in user mode, as File Claim does.
  private static void fileAs(User agent, List<Claim__c> claims) {
    System.runAs(agent) {
      Database.insert(claims, AccessLevel.USER_MODE);
    }
  }

  private static Claim__c fileOne(
    User agent,
    String pumpKey,
    Date failureDate
  ) {
    Claim__c claim = newClaim(pumpKey, failureDate);
    fileAs(agent, new List<Claim__c>{ claim });
    return claim;
  }

  // Read as the user, in user mode, so the new fields are read with the user's access.
  private static Map<Id, Claim__c> readAs(User user, Set<Id> claimIds) {
    Map<Id, Claim__c> found;
    System.runAs(user) {
      found = new Map<Id, Claim__c>(
        [
          SELECT
            Id,
            Pump__c,
            Failure_Date__c,
            Status__c,
            Warranty__c,
            Rejection_Reason__c,
            Auto_Rejected__c
          FROM Claim__c
          WHERE Id IN :claimIds
          WITH USER_MODE
        ]
      );
    }
    return found;
  }

  private static Claim__c readOne(User user, Id claimId) {
    return readAs(user, new Set<Id>{ claimId }).get(claimId);
  }

  // Asserts the status, the warranty, the reason, and that the mark is ticked only with a reason.
  private static void assertOutcome(
    Claim__c claim,
    String status,
    Id warranty,
    String reason,
    String scenario
  ) {
    Assert.isNotNull(
      claim,
      scenario + ': the claim should be saved and visible'
    );
    Assert.areEqual(status, claim.Status__c, scenario + ': wrong status');
    Assert.areEqual(warranty, claim.Warranty__c, scenario + ': wrong warranty');
    Assert.areEqual(
      reason,
      claim.Rejection_Reason__c,
      scenario + ': wrong reason'
    );
    Assert.areEqual(
      reason != null,
      claim.Auto_Rejected__c,
      scenario +
      ': the automatic mark should be ticked only on a rejected claim'
    );
  }

  private static void markExcluded(String pumpKey, Boolean excluded) {
    update new Asset(Id = pumps.get(pumpKey), Warranty_Excluded__c = excluded);
  }

  private static void assertInaccessible(Exception e, String scenario) {
    Assert.isTrue(
      e.getMessage().contains(INACCESSIBLE),
      scenario +
        ': expected a field access refusal, got ' +
        e.getTypeName() +
        ': ' +
        e.getMessage()
    );
  }

  private static void assertNewClaimRefused(
    Database.SaveResult result,
    String scenario
  ) {
    Assert.isFalse(
      result.isSuccess(),
      scenario + ': the claim should not be saved'
    );
    Database.Error error = result.getErrors()[0];
    Assert.areEqual(
      StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,
      error.getStatusCode(),
      scenario + ': unexpected failure: ' + error.getMessage()
    );
    Assert.areEqual(
      NEW_CLAIM_MESSAGE,
      error.getMessage(),
      scenario + ': wrong message'
    );
    Assert.isTrue(
      error.getFields().contains('Status__c'),
      scenario + ': the error should show on Status, got ' + error.getFields()
    );
  }

  // Criterion 6; B1: the Status default is applied before the Flows' entry conditions
  @IsTest
  static void eligibleClaimStaysDraft() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'A', D_2026_12_02);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      DRAFT,
      warrantyId('A-2024'),
      null,
      'A on 02/12/2026'
    );
  }

  // Criteria 7 and 15; B5: the validation rule lets an automatically rejected new claim through
  @IsTest
  static void excludedPumpRejected() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'B', D_2026_12_02);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      warrantyId('B-2024'),
      REASON_EXCLUDED,
      'B on 02/12/2026'
    );
  }

  // Criterion 8; B5
  @IsTest
  static void noWarrantyRejected() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'D', D_2026_12_02);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      null,
      REASON_NO_WARRANTY,
      'D on 02/12/2026'
    );
  }

  // Criterion 9; B4: AutoReject (order 20) sees the blank warranty SetWarranty (order 10) left
  @IsTest
  static void noWarrantyBeforeFirstStart() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'A', D_2022_03_15);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      null,
      REASON_NO_WARRANTY,
      'A on 15/03/2022'
    );
  }

  // Criterion 10; B4: AutoReject sees the warranty SetWarranty set in the same save
  @IsTest
  static void failedAfterEndShowsWarrantyAndReason() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'C', D_2024_06_01);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      warrantyId('C-2021'),
      REASON_AFTER_END,
      'C on 01/06/2024'
    );
  }

  // Criterion 11: the warranty's last day is covered
  @IsTest
  static void lastDayCovered() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'C', D_2024_03_31);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      DRAFT,
      warrantyId('C-2021'),
      null,
      'C on 31/03/2024'
    );
  }

  // Criterion 12: the day after the warranty ends is not
  @IsTest
  static void dayAfterEndRejected() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'C', D_2024_04_01);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      warrantyId('C-2021'),
      REASON_AFTER_END,
      'C on 01/04/2024'
    );
  }

  // Criterion 13: an excluded pump gets only the first reason
  @IsTest
  static void exclusionIsFirstReason() {
    loadFixture();
    User agent = createAgent();
    Claim__c beforeStart = newClaim('B', D_2024_03_15);
    Claim__c afterEnd = newClaim('E', D_2024_06_01);

    Test.startTest();
    fileAs(agent, new List<Claim__c>{ beforeStart, afterEnd });
    Test.stopTest();

    Map<Id, Claim__c> found = readAs(
      agent,
      new Set<Id>{ beforeStart.Id, afterEnd.Id }
    );
    assertOutcome(
      found.get(beforeStart.Id),
      REJECTED,
      null,
      REASON_EXCLUDED,
      'B on 15/03/2024, before its warranty starts'
    );
    assertOutcome(
      found.get(afterEnd.Id),
      REJECTED,
      warrantyId('E-2021'),
      REASON_EXCLUDED,
      'E on 01/06/2024, after its warranty ended'
    );
  }

  // Criterion 14: no warranty on the failure date never gives the ended reason
  @IsTest
  static void noWarrantyNeverGetsEndedReason() {
    loadFixture();
    User agent = createAgent();
    Claim__c beforeOnlyWarranty = newClaim('C', D_2021_03_15);
    Claim__c noWarranties = newClaim('D', D_2024_06_01);

    Test.startTest();
    fileAs(agent, new List<Claim__c>{ beforeOnlyWarranty, noWarranties });
    Test.stopTest();

    Map<Id, Claim__c> found = readAs(
      agent,
      new Set<Id>{ beforeOnlyWarranty.Id, noWarranties.Id }
    );
    assertOutcome(
      found.get(beforeOnlyWarranty.Id),
      REJECTED,
      null,
      REASON_NO_WARRANTY,
      'C on 15/03/2021, before its only warranty'
    );
    assertOutcome(
      found.get(noWarranties.Id),
      REJECTED,
      null,
      REASON_NO_WARRANTY,
      'D, which has no warranties'
    );
  }

  // Criterion 47: a warranty's first day is covered
  @IsTest
  static void firstDayOfSecondWarrantyCovered() {
    loadFixture();
    User agent = createAgent();

    Test.startTest();
    Claim__c claim = fileOne(agent, 'A', D_2024_04_01);
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      DRAFT,
      warrantyId('A-2024'),
      null,
      'A on 01/04/2024'
    );
  }

  // Criterion 16
  @IsTest
  static void failureDateChangeRechecks() {
    loadFixture();
    User agent = createAgent();
    Claim__c claim = fileOne(agent, 'A', D_2026_12_02);

    Test.startTest();
    System.runAs(agent) {
      Database.update(
        new Claim__c(Id = claim.Id, Failure_Date__c = D_2022_03_15),
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      null,
      REASON_NO_WARRANTY,
      'Failure date changed to 15/03/2022'
    );
  }

  // Criterion 17
  @IsTest
  static void pumpChangeRechecks() {
    loadFixture();
    User agent = createAgent();
    Claim__c claim = fileOne(agent, 'A', D_2026_12_02);

    Test.startTest();
    System.runAs(agent) {
      Database.update(
        new Claim__c(Id = claim.Id, Pump__c = pumps.get('B')),
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      warrantyId('B-2024'),
      REASON_EXCLUDED,
      'Pump changed to B'
    );
  }

  // Criterion 18. Pump A is marked excluded after filing, so a re-check would reject the claim:
  // that it stays Draft shows these edits don't start the check.
  @IsTest
  static void otherChangesDoNotRecheck() {
    loadFixture();
    User agent = createAgent();
    Claim__c claim = fileOne(agent, 'A', D_2026_12_02);
    markExcluded('A', true);

    Test.startTest();
    System.runAs(agent) {
      Database.update(
        new Claim__c(
          Id = claim.Id,
          Failure_Description__c = 'Customer called again.',
          Claim_Amount__c = 2500
        ),
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      DRAFT,
      warrantyId('A-2024'),
      null,
      'Only What Happened and Claim Amount changed'
    );
  }

  // Criterion 19 (rule 2; spec Q1)
  @IsTest
  static void exclusionAfterFilingWaitsForChange() {
    loadFixture();
    User agent = createAgent();
    Claim__c claim = fileOne(agent, 'A', D_2026_12_02);

    Test.startTest();
    markExcluded('A', true);
    Claim__c afterMark = readOne(agent, claim.Id);
    System.runAs(agent) {
      Database.update(
        new Claim__c(
          Id = claim.Id,
          Failure_Date__c = Date.newInstance(2026, 12, 1)
        ),
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    assertOutcome(
      afterMark,
      DRAFT,
      warrantyId('A-2024'),
      null,
      'After A is marked excluded'
    );
    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      warrantyId('A-2024'),
      REASON_EXCLUDED,
      'After the failure date changes'
    );
  }

  // Criterion 20
  @IsTest
  static void clearingExclusionKeepsRejectedClaims() {
    loadFixture();
    User agent = createAgent();
    Claim__c earlier = fileOne(agent, 'B', D_2026_12_02);

    Test.startTest();
    markExcluded('B', false);
    Claim__c later = fileOne(agent, 'B', D_2026_12_02);
    Test.stopTest();

    assertOutcome(
      readOne(agent, earlier.Id),
      REJECTED,
      warrantyId('B-2024'),
      REASON_EXCLUDED,
      'The claim rejected before the mark was cleared'
    );
    assertOutcome(
      readOne(agent, later.Id),
      DRAFT,
      warrantyId('B-2024'),
      null,
      'A new claim after the mark was cleared'
    );
  }

  // Criteria 21 and 22; B10 for the agent, B11 for the manager and the service head
  @IsTest
  static void noOneChangesReasonMarkOrStatus() {
    loadFixture();
    User agent = createAgent();
    User manager = TestDataFactory.createUser(
      'Claims_Manager',
      'Claims_Manager_Group',
      null
    );
    User head = TestDataFactory.createUser(
      'Service_Head',
      null,
      new List<String>{ 'Claims_Base' }
    );
    Claim__c claim = fileOne(agent, 'B', D_2026_12_02);
    List<Claim__c> agentChanges = new List<Claim__c>{
      new Claim__c(Id = claim.Id, Status__c = DRAFT),
      new Claim__c(Id = claim.Id, Status__c = 'Submitted'),
      new Claim__c(Id = claim.Id, Rejection_Reason__c = 'Changed by hand.'),
      new Claim__c(Id = claim.Id, Auto_Rejected__c = false)
    };
    Claim__c withReason = newClaim('A', D_2026_12_02);
    withReason.Rejection_Reason__c = 'Entered by hand.';
    Claim__c withMark = newClaim('A', D_2026_12_02);
    withMark.Auto_Rejected__c = true;

    Test.startTest();
    System.runAs(agent) {
      for (Claim__c change : agentChanges) {
        try {
          Database.update(change, AccessLevel.USER_MODE);
          Assert.fail('The agent should not change ' + change);
        } catch (Exception e) {
          assertInaccessible(e, 'Agent update ' + change);
        }
      }
      for (
        Claim__c insertAttempt : new List<Claim__c>{ withReason, withMark }
      ) {
        try {
          Database.insert(insertAttempt, AccessLevel.USER_MODE);
          Assert.fail(
            'The agent should not file a claim with ' + insertAttempt
          );
        } catch (Exception e) {
          assertInaccessible(e, 'Agent insert ' + insertAttempt);
        }
      }
    }
    for (User other : new List<User>{ manager, head }) {
      System.runAs(other) {
        try {
          Database.update(
            new Claim__c(Id = claim.Id, Status__c = DRAFT),
            AccessLevel.USER_MODE
          );
          Assert.fail(
            'A manager or the service head should not change a claim'
          );
        } catch (TypeException e) {
          Assert.areEqual(
            'DML operation UPDATE not allowed on Claim__c',
            e.getMessage(),
            'Expected the missing Edit permission to stop the change'
          );
        }
      }
    }
    Test.stopTest();

    assertOutcome(
      readOne(agent, claim.Id),
      REJECTED,
      warrantyId('B-2024'),
      REASON_EXCLUDED,
      'After every refused change'
    );
    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Claim__c],
      'Only the rejected claim should exist'
    );
  }

  // Criterion 24
  @IsTest
  static void agentCannotSetStatusOnCreate() {
    loadFixture();
    User agent = createAgent();
    Claim__c submitted = newClaim('A', D_2026_12_02);
    submitted.Status__c = 'Submitted';
    Claim__c eligible = newClaim('A', D_2026_12_02);
    Claim__c ineligible = newClaim('D', D_2026_12_02);

    Test.startTest();
    System.runAs(agent) {
      try {
        Database.insert(submitted, AccessLevel.USER_MODE);
        Assert.fail('The agent should not set the status of a new claim');
      } catch (Exception e) {
        assertInaccessible(e, 'Agent insert with Status Submitted');
      }
    }
    fileAs(agent, new List<Claim__c>{ eligible, ineligible });
    Test.stopTest();

    Map<Id, Claim__c> found = readAs(
      agent,
      new Set<Id>{ eligible.Id, ineligible.Id }
    );
    Assert.areEqual(
      2,
      found.size(),
      'Only the two normal claims should be saved'
    );
    Assert.areEqual(
      DRAFT,
      found.get(eligible.Id).Status__c,
      'An eligible claim starts Draft'
    );
    Assert.areEqual(
      REJECTED,
      found.get(ineligible.Id).Status__c,
      'An ineligible claim is Rejected by the check'
    );
  }

  // Criterion 25
  @IsTest
  static void newClaimInOtherStatusRefused() {
    loadFixture();
    List<String> statuses = new List<String>{
      'Submitted',
      'Approved',
      'Closed'
    };
    List<Claim__c> claims = new List<Claim__c>();
    for (String status : statuses) {
      Claim__c claim = newClaim('A', D_2026_12_02);
      claim.Status__c = status;
      claims.add(claim);
    }

    Test.startTest();
    List<Database.SaveResult> results = Database.insert(claims, false);
    Test.stopTest();

    for (Integer i = 0; i < results.size(); i++) {
      assertNewClaimRefused(results[i], 'Administrator, status ' + statuses[i]);
    }
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Claim__c],
      'Nothing should be saved'
    );
  }

  // Criterion 26: only the automatic check rejects a claim as it is created
  @IsTest
  static void newClaimAsRejectedRefused() {
    loadFixture();
    Claim__c eligible = newClaim('A', D_2026_12_02);
    eligible.Status__c = REJECTED;
    Claim__c ineligible = newClaim('D', D_2026_12_02);
    ineligible.Status__c = REJECTED;

    Test.startTest();
    List<Database.SaveResult> results = Database.insert(
      new List<Claim__c>{ eligible, ineligible },
      false
    );
    Test.stopTest();

    assertNewClaimRefused(
      results[0],
      'Administrator, Rejected, eligible pump A'
    );
    assertNewClaimRefused(
      results[1],
      'Administrator, Rejected, pump D without warranties'
    );
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Claim__c],
      'Nothing should be saved'
    );
  }

  // The outcome criteria 6 to 14 and 47 give a pump and failure date: status, warranty key, reason.
  private static List<String> expectedOutcome(
    String pumpKey,
    Date failureDate
  ) {
    String warrantyKey = null;
    if (pumpKey == 'A') {
      warrantyKey = failureDate >= D_2024_04_01
        ? 'A-2024'
        : (failureDate >= Date.newInstance(2022, 4, 1) ? 'A-2022' : null);
    } else if (pumpKey == 'B') {
      warrantyKey = failureDate >= D_2024_04_01 ? 'B-2024' : null;
    } else if (pumpKey == 'C') {
      warrantyKey = failureDate >= Date.newInstance(2021, 4, 1)
        ? 'C-2021'
        : null;
    }
    if (pumpKey == 'B') {
      return new List<String>{ REJECTED, warrantyKey, REASON_EXCLUDED };
    }
    if (warrantyKey == null) {
      return new List<String>{ REJECTED, null, REASON_NO_WARRANTY };
    }
    if (failureDate > warranties.get(warrantyKey).End_Date__c) {
      return new List<String>{ REJECTED, warrantyKey, REASON_AFTER_END };
    }
    return new List<String>{ DRAFT, warrantyKey, null };
  }

  // Criterion 23: 200 claims for A to D in one save, each checked on its own
  @IsTest
  static void bulkOf200AcrossPumps() {
    loadFixture();
    User agent = createAgent();
    List<String> keys = new List<String>{ 'A', 'B', 'C', 'D' };
    List<Date> dates = new List<Date>{
      D_2026_12_02,
      D_2022_03_15,
      D_2024_06_01,
      D_2024_03_31,
      D_2024_04_01,
      D_2024_03_15,
      D_2021_03_15
    };
    List<Claim__c> claims = new List<Claim__c>();
    List<String> claimKeys = new List<String>();
    for (Integer i = 0; i < 200; i++) {
      String key = keys[Math.mod(i, keys.size())];
      claims.add(newClaim(key, dates[Math.mod(i / keys.size(), dates.size())]));
      claimKeys.add(key);
    }

    Test.startTest();
    fileAs(agent, claims);
    Test.stopTest();

    Map<Id, Claim__c> found = readAs(
      agent,
      new Map<Id, Claim__c>(claims).keySet()
    );
    Assert.areEqual(200, found.size(), 'All 200 claims should be saved');
    Integer drafts = 0;
    for (Integer i = 0; i < claims.size(); i++) {
      Claim__c claim = found.get(claims[i].Id);
      List<String> expected = expectedOutcome(
        claimKeys[i],
        claim.Failure_Date__c
      );
      assertOutcome(
        claim,
        expected[0],
        expected[1] == null ? null : warrantyId(expected[1]),
        expected[2],
        'Pump ' + claimKeys[i] + ' on ' + claim.Failure_Date__c.format()
      );
      if (claim.Status__c == DRAFT) {
        drafts++;
      }
    }
    Assert.isTrue(
      drafts > 0 && drafts < 200,
      'The batch should mix Draft and Rejected claims, got ' + drafts + ' Draft'
    );
  }
}
