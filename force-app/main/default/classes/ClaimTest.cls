/**
 * WC-2 record rules on Claim__c (plan 4.3): auto-number name, Draft default, owner, required
 * fields, the validation rules Failure_Date_Not_In_Future, Claim_Amount_Positive,
 * Warranty_Matches_Pump and Owner_Fixed, the 5,000-character limit, restrict delete on Pump and
 * the administrator's delete. Since WC-3 a claim for a pump with no warranty on its failure date is
 * rejected automatically, so these tests' pumps have a warranty, 01/04/2024 to 31/03/2027, that
 * covers every failure date they use, and their claims stay Draft as WC-2 expects. The restrict
 * delete test keeps a pump without warranties, so only its claim can stop the delete.
 */
@IsTest
private with sharing class ClaimTest {
  private static final String FUTURE_DATE_MESSAGE = 'The failure date can\'t be in the future.';
  private static final String AMOUNT_MESSAGE = 'Enter a claim amount greater than zero.';
  private static final String WARRANTY_PUMP_MESSAGE = 'The warranty must belong to the claim\'s pump.';
  private static final String OWNER_FIXED_MESSAGE = 'A claim stays with the agent who filed it.';
  private static final String REASSIGN_PERMISSION = 'Reassign_Claims';
  private static final String REASSIGN_PERMISSION_SET = 'Claims_Reassign';
  private static final String SERVICE_AGENT = 'Service_Agent';
  private static final String AGENT_GROUP = 'Claims_Agent_Group';
  private static final Date FAILURE_DATE = Date.newInstance(2026, 12, 2);

  // A pump with a warranty covering FAILURE_DATE, so its claims stay Draft (WC-3).
  private static Asset createPump() {
    return TestDataFactory.createPumpWithWarranty(
      Date.newInstance(2024, 4, 1),
      Date.newInstance(2027, 3, 31)
    );
  }

  private static Id warrantyOf(Id pumpId) {
    return [SELECT Id FROM Warranty__c WHERE Pump__c = :pumpId].Id;
  }

  private static Claim__c createClaim(Id pumpId) {
    return TestDataFactory.createClaims(
      new List<Claim__c>{ TestDataFactory.newClaim(pumpId, FAILURE_DATE) }
    )[0];
  }

  private static Claim__c storedClaim(Id claimId) {
    return [
      SELECT
        Name,
        OwnerId,
        Pump__c,
        Warranty__c,
        Status__c,
        Failure_Date__c,
        Failure_Description__c,
        Claim_Amount__c
      FROM Claim__c
      WHERE Id = :claimId
    ];
  }

  private static void assertValidationRefused(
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
      'The validation rule should show the spec message'
    );
    if (field != null) {
      Assert.isTrue(
        e.getDmlFields(0).contains(field),
        'The error should show on ' + field + ', got ' + e.getDmlFields(0)
      );
    }
  }

  // Criterion 3
  @IsTest
  static void insertDefaultsAndOwner() {
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(
      pump.Id,
      Date.today().addDays(-1)
    );
    claim.Failure_Description__c = 'Motor stopped after a power cut.';
    claim.Claim_Amount__c = 48000;

    Test.startTest();
    insert claim;
    Test.stopTest();

    Claim__c stored = storedClaim(claim.Id);
    // Tests don't start the auto number at 1, so the pattern is checked, not CLM-00001.
    Assert.isTrue(
      Pattern.matches('CLM-\\d{5,}', stored.Name),
      'Expected CLM- and at least five digits, got ' + stored.Name
    );
    Assert.areEqual('Draft', stored.Status__c, 'A new claim should be Draft');
    Assert.areEqual(
      UserInfo.getUserId(),
      stored.OwnerId,
      'The user who filed the claim should own it'
    );
    Assert.areEqual(pump.Id, stored.Pump__c, 'The pump should be as given');
    Assert.areEqual(48000, stored.Claim_Amount__c, 'The amount should be kept');
  }

  // Criteria 4 and 27
  @IsTest
  static void savesWithOnlyFailureDate() {
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);

    Test.startTest();
    insert claim;
    Test.stopTest();

    Claim__c stored = storedClaim(claim.Id);
    Assert.isNull(
      stored.Failure_Description__c,
      'What Happened should be blank'
    );
    Assert.isNull(stored.Claim_Amount__c, 'Claim Amount should be blank');
    Assert.areEqual(
      0,
      [
        SELECT COUNT()
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :claim.Id
      ],
      'A claim needs no file'
    );
  }

  // Criterion 5
  @IsTest
  static void refusesMissingFailureDate() {
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, null);

    Test.startTest();
    try {
      insert claim;
      Assert.fail('A claim without a failure date should not be saved');
    } catch (DmlException e) {
      Assert.areEqual(
        StatusCode.REQUIRED_FIELD_MISSING,
        e.getDmlType(0),
        'Unexpected failure: ' + e.getMessage()
      );
      // The platform's wording is not asserted (spec Q16).
      Assert.isTrue(
        e.getDmlFields(0).contains(Claim__c.Failure_Date__c),
        'The error should name Failure Date, got ' + e.getDmlFields(0)
      );
    }
    Test.stopTest();

    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Claim__c],
      'Nothing should be saved'
    );
  }

  // Criterion 6
  @IsTest
  static void acceptsFailureDateToday() {
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, Date.today());

    Test.startTest();
    insert claim;
    Test.stopTest();

    Assert.areEqual(
      Date.today(),
      storedClaim(claim.Id).Failure_Date__c,
      'Today should be accepted as the failure date'
    );
  }

  // Criterion 7
  @IsTest
  static void refusesFailureDateTomorrow() {
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, Date.today().addDays(1));

    Test.startTest();
    try {
      insert claim;
      Assert.fail('A failure date of tomorrow should be refused');
    } catch (DmlException e) {
      assertValidationRefused(e, FUTURE_DATE_MESSAGE, Claim__c.Failure_Date__c);
    }
    Test.stopTest();

    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Claim__c],
      'Nothing should be saved'
    );
  }

  // Criteria 8 and 9
  @IsTest
  static void refusesZeroOrNegativeAmount() {
    Asset pump = createPump();
    Claim__c zero = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    zero.Claim_Amount__c = 0;
    Claim__c negative = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    negative.Claim_Amount__c = -100;

    Test.startTest();
    List<Database.SaveResult> results = Database.insert(
      new List<Claim__c>{ zero, negative },
      false
    );
    Test.stopTest();

    for (Database.SaveResult result : results) {
      Assert.isFalse(result.isSuccess(), 'The amount should be refused');
      Database.Error error = result.getErrors()[0];
      Assert.areEqual(
        StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,
        error.getStatusCode(),
        'Unexpected failure: ' + error.getMessage()
      );
      Assert.areEqual(
        AMOUNT_MESSAGE,
        error.getMessage(),
        'The validation rule should show the spec message'
      );
      Assert.isTrue(
        new Set<String>(error.getFields()).contains('Claim_Amount__c'),
        'The error should show on Claim Amount, got ' + error.getFields()
      );
    }
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Claim__c],
      'Nothing should be saved'
    );
  }

  // Criterion 10
  @IsTest
  static void acceptsSmallestPositiveAmount() {
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    claim.Claim_Amount__c = 0.01;

    Test.startTest();
    insert claim;
    Test.stopTest();

    Assert.areEqual(
      0.01,
      storedClaim(claim.Id).Claim_Amount__c,
      'The smallest positive amount should be stored as 0.01'
    );
  }

  // Criterion 11
  @IsTest
  static void whatHappenedHoldsFiveThousandCharacters() {
    Asset pump = createPump();
    String text = 'x'.repeat(5000);
    Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    claim.Failure_Description__c = text;

    Test.startTest();
    insert claim;
    Test.stopTest();

    Assert.areEqual(
      text,
      storedClaim(claim.Id).Failure_Description__c,
      'All 5,000 characters should be stored'
    );
  }

  // Criterion 11
  @IsTest
  static void refusesWhatHappenedOverLimit() {
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    claim.Failure_Description__c = 'x'.repeat(5001);

    Test.startTest();
    try {
      insert claim;
      Assert.fail('More than 5,000 characters should be refused');
    } catch (DmlException e) {
      Assert.areEqual(
        StatusCode.STRING_TOO_LONG,
        e.getDmlType(0),
        'Unexpected failure: ' + e.getMessage()
      );
    }
    Test.stopTest();

    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Claim__c],
      'Nothing should be saved'
    );
  }

  // Criterion 22
  @IsTest
  static void refusesWarrantyOfAnotherPump() {
    // Each pump has its own warranty; the claim is Draft with pump A's (WC-3).
    Asset pumpA = createPump();
    Asset pumpB = createPump();
    Claim__c claim = createClaim(pumpA.Id);
    // Pump and Failure Date unchanged, so the Flows do not start.
    Claim__c change = new Claim__c(
      Id = claim.Id,
      Warranty__c = warrantyOf(pumpB.Id)
    );

    Test.startTest();
    try {
      update change;
      Assert.fail('A warranty of another pump should be refused');
    } catch (DmlException e) {
      assertValidationRefused(e, WARRANTY_PUMP_MESSAGE, Claim__c.Warranty__c);
    }
    Test.stopTest();

    Assert.areEqual(
      warrantyOf(pumpA.Id),
      storedClaim(claim.Id).Warranty__c,
      'The stored warranty should be unchanged'
    );
  }

  // Criterion 35
  @IsTest
  static void ownerCannotChangeWithoutReassign() {
    // Precondition: the administrator running the tests does not hold Reassign_Claims.
    Assert.isFalse(
      FeatureManagement.checkPermission(REASSIGN_PERMISSION),
      'The running user must not hold Reassign_Claims for this test'
    );
    User agent = TestDataFactory.createUser(SERVICE_AGENT, AGENT_GROUP, null);
    Claim__c claim = createClaim(createPump().Id);
    Claim__c change = new Claim__c(Id = claim.Id, OwnerId = agent.Id);

    Test.startTest();
    try {
      update change;
      Assert.fail('The owner should not change without Reassign_Claims');
    } catch (DmlException e) {
      assertValidationRefused(e, OWNER_FIXED_MESSAGE, null);
    }
    Test.stopTest();

    Assert.areEqual(
      UserInfo.getUserId(),
      storedClaim(claim.Id).OwnerId,
      'The owner should be unchanged'
    );
  }

  // Criteria 35 and 46
  @IsTest
  static void reassignPermissionAllowsOwnerChange() {
    User filingAgent = TestDataFactory.createUser(
      SERVICE_AGENT,
      AGENT_GROUP,
      null
    );
    User newAgent = TestDataFactory.createUser(
      SERVICE_AGENT,
      AGENT_GROUP,
      null
    );
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    System.runAs(filingAgent) {
      insert claim;
    }
    User administrator = new User(Id = UserInfo.getUserId());
    // Test data, rolled back with the test.
    System.runAs(administrator) {
      insert new PermissionSetAssignment(
        AssigneeId = administrator.Id,
        PermissionSetId = [
          SELECT Id
          FROM PermissionSet
          WHERE
            Name = :REASSIGN_PERMISSION_SET
            AND NamespacePrefix = NULL
            AND IsOwnedByProfile = FALSE
        ]
        .Id
      );
    }

    Test.startTest();
    System.runAs(administrator) {
      update new Claim__c(Id = claim.Id, OwnerId = newAgent.Id);
    }
    Test.stopTest();

    Assert.areEqual(
      newAgent.Id,
      storedClaim(claim.Id).OwnerId,
      'A holder of Reassign_Claims should move the claim'
    );
    System.runAs(newAgent) {
      Assert.areEqual(
        1,
        [SELECT Id FROM Claim__c WHERE Id = :claim.Id WITH USER_MODE].size(),
        'The new owner should see the claim'
      );
    }
    System.runAs(filingAgent) {
      Assert.areEqual(
        0,
        [SELECT Id FROM Claim__c WHERE Id = :claim.Id WITH USER_MODE].size(),
        'The agent who filed it should no longer see the claim'
      );
    }
  }

  // Design 3: restrict delete on Pump
  @IsTest
  static void pumpWithClaimCannotBeDeleted() {
    // No warranty, so only the claim can stop the delete. WC-3 rejects the claim, which doesn't
    // matter here.
    Asset pump = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(1),
      1
    )[0];
    createClaim(pump.Id);

    Test.startTest();
    try {
      delete pump;
      Assert.fail('A pump with a claim should not be deleted');
    } catch (DmlException e) {
      Assert.areEqual(
        StatusCode.DELETE_FAILED,
        e.getDmlType(0),
        'Unexpected failure: ' + e.getMessage()
      );
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Asset WHERE Id = :pump.Id],
      'The pump should still exist'
    );
  }

  // Criterion 36: the permitted side; the refusals are in ClaimAccessTest
  @IsTest
  static void administratorDeletesClaim() {
    Claim__c claim = createClaim(createPump().Id);

    Test.startTest();
    delete claim;
    Test.stopTest();

    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Claim__c WHERE Id = :claim.Id],
      'The administrator should delete the claim'
    );
  }
}
