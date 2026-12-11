/**
 * WC-3 exclusion mark and pump access (plan 4.3): who marks a pump as excluded, who reads it, and
 * which other pump details a claims manager can change (spec rule 7). Permission cases use
 * user-mode DML and SOQL inside System.runAs, because runAs alone does not enforce object or field
 * permissions. The new fields are read as users who have access: the administrator running the
 * tests has no field permission on them (platform-facts, B12).
 */
@IsTest
private with sharing class PumpExclusionTest {
  private static final String INACCESSIBLE = 'fields being inaccessible';
  private static final Date FAILURE_DATE = Date.newInstance(2026, 12, 2);

  private static User createManager() {
    return TestDataFactory.createUser(
      'Claims_Manager',
      'Claims_Manager_Group',
      null
    );
  }

  private static User createAgent() {
    return TestDataFactory.createUser(
      'Service_Agent',
      'Claims_Agent_Group',
      null
    );
  }

  private static User createBaseUser(String roleDeveloperName) {
    return TestDataFactory.createUser(
      roleDeveloperName,
      null,
      new List<String>{ 'Claims_Base' }
    );
  }

  private static Asset createPump() {
    return TestDataFactory.createPumps(TestDataFactory.createAccounts(1), 1)[0];
  }

  // Read as the user, in user mode. Only fields every app user can read: Claims_Base grants no
  // other Asset field.
  private static Asset readPumpAs(User user, Id pumpId) {
    Asset pump;
    System.runAs(user) {
      pump = [
        SELECT Id, Name, Warranty_Excluded__c
        FROM Asset
        WHERE Id = :pumpId
        WITH USER_MODE
      ];
    }
    return pump;
  }

  private static Claim__c newRejectedClaim(Id pumpId, Id ownerId) {
    Claim__c claim = TestDataFactory.newClaim(pumpId, FAILURE_DATE);
    claim.OwnerId = ownerId;
    claim.Status__c = 'Rejected';
    claim.Rejection_Reason__c = 'The pump is excluded from warranty.';
    claim.Auto_Rejected__c = true;
    return claim;
  }

  private static void assertObjectPermissionDenied(
    TypeException e,
    String operation,
    String objectName
  ) {
    Assert.areEqual(
      'DML operation ' + operation + ' not allowed on ' + objectName,
      e.getMessage(),
      'Expected the missing ' +
        operation +
        ' permission on ' +
        objectName +
        ' to stop the change'
    );
  }

  // Criteria 1 and 2; B7: Asset is Controlled by Parent and Account is Public Read/Write
  @IsTest
  static void managerMarksAndClearsExclusion() {
    User manager = createManager();
    Asset pump = createPump();
    Boolean afterMark;

    Test.startTest();
    System.runAs(manager) {
      Database.update(
        new Asset(Id = pump.Id, Warranty_Excluded__c = true),
        AccessLevel.USER_MODE
      );
    }
    afterMark = readPumpAs(manager, pump.Id).Warranty_Excluded__c;
    System.runAs(manager) {
      Database.update(
        new Asset(Id = pump.Id, Warranty_Excluded__c = false),
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    Assert.isTrue(afterMark, 'The manager should mark the pump as excluded');
    Assert.isFalse(
      readPumpAs(manager, pump.Id).Warranty_Excluded__c,
      'The manager should clear the mark'
    );
  }

  // Criterion 3
  @IsTest
  static void newPumpIsNotExcluded() {
    User reader = createBaseUser(null);

    Test.startTest();
    Asset pump = createPump();
    Test.stopTest();

    Assert.isFalse(
      readPumpAs(reader, pump.Id).Warranty_Excluded__c,
      'A pump no one has marked should not be excluded'
    );
  }

  // Criterion 5; B11
  @IsTest
  static void agentAndServiceHeadCannotChangeExclusion() {
    Map<String, User> users = new Map<String, User>{
      'agent' => createAgent(),
      'service head' => createBaseUser('Service_Head')
    };
    Asset pump = createPump();

    Test.startTest();
    for (String name : users.keySet()) {
      System.runAs(users.get(name)) {
        try {
          Database.update(
            new Asset(Id = pump.Id, Warranty_Excluded__c = true),
            AccessLevel.USER_MODE
          );
          Assert.fail('The ' + name + ' should not mark a pump as excluded');
        } catch (TypeException e) {
          assertObjectPermissionDenied(e, 'UPDATE', 'Asset');
        }
      }
    }
    Test.stopTest();

    for (String name : users.keySet()) {
      Assert.isFalse(
        readPumpAs(users.get(name), pump.Id).Warranty_Excluded__c,
        'The mark should be unchanged, read by the ' + name
      );
    }
  }

  // Criterion 41: the service head and a reader with no role read, and can't change
  @IsTest
  static void readersReadButCannotChange() {
    User agent = createAgent();
    User head = createBaseUser('Service_Head');
    User reader = createBaseUser(null);
    Asset excluded = createPump();
    excluded.Warranty_Excluded__c = true;
    update excluded;
    Warranty__c warranty = TestDataFactory.createWarranties(
      new List<Warranty__c>{
        TestDataFactory.newWarranty(
          excluded.Id,
          Date.newInstance(2024, 4, 1),
          Date.newInstance(2027, 3, 31)
        )
      }
    )[0];
    // Two rejected claims, created by the administrator as test data with the reason and mark
    // already set, so this test doesn't depend on Flow Claim_BeforeSave_AutoReject (plan step 6):
    // Rejected with the mark passes Status_New_Claim_Is_Draft, and the Flow runs only on Draft
    // claims. The head sees the one owned by an agent through the role hierarchy; the reader, who
    // has no role, sees the one they own.
    Claim__c agentClaim = newRejectedClaim(excluded.Id, agent.Id);
    Claim__c readerClaim = newRejectedClaim(excluded.Id, reader.Id);
    insert new List<Claim__c>{ agentClaim, readerClaim };
    Map<User, Id> claimsByUser = new Map<User, Id>{
      head => agentClaim.Id,
      reader => readerClaim.Id
    };
    Map<User, String> namesByUser = new Map<User, String>{
      head => 'service head',
      reader => 'reader'
    };

    Test.startTest();
    for (User user : claimsByUser.keySet()) {
      String name = namesByUser.get(user);
      Id claimId = claimsByUser.get(user);
      System.runAs(user) {
        Asset pump = [
          SELECT Warranty_Excluded__c
          FROM Asset
          WHERE Id = :excluded.Id
          WITH USER_MODE
        ];
        Warranty__c readWarranty = [
          SELECT Pump__c, Start_Date__c, End_Date__c
          FROM Warranty__c
          WHERE Id = :warranty.Id
          WITH USER_MODE
        ];
        Claim__c claim = [
          SELECT Status__c, Rejection_Reason__c, Auto_Rejected__c
          FROM Claim__c
          WHERE Id = :claimId
          WITH USER_MODE
        ];
        Assert.isTrue(
          pump.Warranty_Excluded__c,
          'The ' + name + ' should read the mark'
        );
        Assert.areEqual(
          excluded.Id,
          readWarranty.Pump__c,
          'The ' + name + ' should read the warranty'
        );
        Assert.areEqual(
          'The pump is excluded from warranty.',
          claim.Rejection_Reason__c,
          'The ' + name + ' should read the rejection reason'
        );
        Assert.isTrue(
          claim.Auto_Rejected__c,
          'The ' + name + ' should read the automatic mark'
        );
        try {
          Database.update(
            new Asset(Id = excluded.Id, Warranty_Excluded__c = false),
            AccessLevel.USER_MODE
          );
          Assert.fail('The ' + name + ' should not change the mark');
        } catch (TypeException e) {
          assertObjectPermissionDenied(e, 'UPDATE', 'Asset');
        }
        try {
          Database.update(
            new Warranty__c(
              Id = warranty.Id,
              End_Date__c = Date.newInstance(2028, 3, 31)
            ),
            AccessLevel.USER_MODE
          );
          Assert.fail('The ' + name + ' should not change the warranty');
        } catch (TypeException e) {
          assertObjectPermissionDenied(e, 'UPDATE', 'Warranty__c');
        }
        try {
          Database.update(
            new Claim__c(Id = claimId, Rejection_Reason__c = 'Changed.'),
            AccessLevel.USER_MODE
          );
          Assert.fail('The ' + name + ' should not change the reason');
        } catch (TypeException e) {
          assertObjectPermissionDenied(e, 'UPDATE', 'Claim__c');
        }
      }
    }
    Test.stopTest();

    Assert.isTrue(
      readPumpAs(head, excluded.Id).Warranty_Excluded__c,
      'The mark should be unchanged'
    );
    Assert.areEqual(
      Date.newInstance(2027, 3, 31),
      [SELECT End_Date__c FROM Warranty__c WHERE Id = :warranty.Id].End_Date__c,
      'The warranty should be unchanged'
    );
  }

  // Criterion 39; B8 (Name takes no field permissions) and B15 (owner)
  @IsTest
  static void managerChangesOnlyExclusionAndName() {
    User manager = createManager();
    Asset pump = createPump();
    pump.SerialNumber = 'SN-0001';
    pump.InstallDate = Date.newInstance(2024, 1, 15);
    pump.Status = 'Installed';
    update pump;
    Asset before = [
      SELECT Name, SerialNumber, InstallDate, Status, OwnerId
      FROM Asset
      WHERE Id = :pump.Id
    ];
    Map<String, Asset> refused = new Map<String, Asset>{
      'serial number' => new Asset(Id = pump.Id, SerialNumber = 'SN-9999'),
      'install date' => new Asset(
        Id = pump.Id,
        InstallDate = Date.newInstance(2025, 1, 1)
      ),
      'status' => new Asset(Id = pump.Id, Status = 'Obsolete'),
      'owner' => new Asset(Id = pump.Id, OwnerId = manager.Id)
    };
    Map<String, String> outcomes = new Map<String, String>();

    Test.startTest();
    System.runAs(manager) {
      for (String detail : refused.keySet()) {
        try {
          Database.update(refused.get(detail), AccessLevel.USER_MODE);
          outcomes.put(detail, 'saved');
        } catch (Exception e) {
          outcomes.put(detail, e.getTypeName() + ': ' + e.getMessage());
        }
      }
      Database.update(
        new Asset(Id = pump.Id, Name = 'WC Test Pump renamed'),
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    for (
      String detail : new List<String>{
        'serial number',
        'install date',
        'status'
      }
    ) {
      Assert.isTrue(
        outcomes.get(detail).contains(INACCESSIBLE),
        'The manager should not change the ' +
          detail +
          ', got: ' +
          outcomes.get(detail)
      );
    }
    Assert.areNotEqual(
      'saved',
      outcomes.get('owner'),
      'The manager should not change the pump\'s owner (B15)'
    );
    Asset after = [
      SELECT Name, SerialNumber, InstallDate, Status, OwnerId
      FROM Asset
      WHERE Id = :pump.Id
    ];
    Assert.areEqual(
      before.SerialNumber,
      after.SerialNumber,
      'Serial number unchanged'
    );
    Assert.areEqual(
      before.InstallDate,
      after.InstallDate,
      'Install date unchanged'
    );
    Assert.areEqual(before.Status, after.Status, 'Status unchanged');
    Assert.areEqual(before.OwnerId, after.OwnerId, 'Owner unchanged');
    Assert.areEqual(
      'WC Test Pump renamed',
      after.Name,
      'The manager may change the pump\'s name (spec rule 7)'
    );
  }

  // Criteria 39 and 42: managers still can't file or change claims (until WC-4)
  @IsTest
  static void managerCannotFileOrChangeClaims() {
    User manager = createManager();
    User agent = createAgent();
    Asset pump = TestDataFactory.createPumpWithWarranty(
      Date.newInstance(2024, 4, 1),
      Date.newInstance(2027, 3, 31)
    );
    Claim__c agentClaim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    System.runAs(agent) {
      Database.insert(agentClaim, AccessLevel.USER_MODE);
    }

    Test.startTest();
    System.runAs(manager) {
      try {
        Database.insert(
          TestDataFactory.newClaim(pump.Id, FAILURE_DATE),
          AccessLevel.USER_MODE
        );
        Assert.fail('A claims manager should not file a claim');
      } catch (TypeException e) {
        assertObjectPermissionDenied(e, 'INSERT', 'Claim__c');
      }
      try {
        Database.update(
          new Claim__c(Id = agentClaim.Id, Claim_Amount__c = 10),
          AccessLevel.USER_MODE
        );
        Assert.fail('A claims manager should not change a claim');
      } catch (TypeException e) {
        assertObjectPermissionDenied(e, 'UPDATE', 'Claim__c');
      }
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Claim__c],
      'Only the agent\'s claim exists'
    );
    Assert.isNull(
      [SELECT Claim_Amount__c FROM Claim__c WHERE Id = :agentClaim.Id]
      .Claim_Amount__c,
      'The claim should be unchanged'
    );
  }
}
