/**
 * WC-1 record rules on Warranty__c (plan 4.2): auto-number name, required fields, the
 * End_Date_After_Start_Date validation rule, the Active formula and restrict delete on Pump.
 * These tests do not depend on Flow Warranty_AfterSave_Validate: every scenario uses one
 * warranty per pump, so they pass whether or not the Flow is active. Since WC-3 only a claims
 * manager changes a warranty's dates, so the update test runs as one.
 */
@IsTest
private with sharing class WarrantyTest {
  private static final String END_BEFORE_START_MESSAGE = 'End date must be on or after the start date.';
  private static final String BASE_PERMISSION_SET = 'Claims_Base';
  private static final Date START_DATE = Date.newInstance(2026, 1, 1);
  private static final Date END_DATE = Date.newInstance(2026, 12, 31);

  private static Asset createPump() {
    return TestDataFactory.createPumps(TestDataFactory.createAccounts(1), 1)[0];
  }

  private static Warranty__c createWarranty(
    Id pumpId,
    Date startDate,
    Date endDate
  ) {
    return TestDataFactory.createWarranties(
      new List<Warranty__c>{
        TestDataFactory.newWarranty(pumpId, startDate, endDate)
      }
    )[0];
  }

  private static void assertEndBeforeStartRefused(DmlException e) {
    Assert.areEqual(
      StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,
      e.getDmlType(0),
      'Unexpected failure: ' + e.getMessage()
    );
    Assert.areEqual(
      END_BEFORE_START_MESSAGE,
      e.getDmlMessage(0),
      'The validation rule should show the spec message'
    );
    Assert.isTrue(
      e.getDmlFields(0).contains(Warranty__c.End_Date__c),
      'The error should show on End Date, got ' + e.getDmlFields(0)
    );
  }

  // Criterion 1
  @IsTest
  static void insertGivesAutoNumberName() {
    Asset pump = createPump();
    Warranty__c warranty = TestDataFactory.newWarranty(
      pump.Id,
      START_DATE,
      END_DATE
    );

    Test.startTest();
    insert warranty;
    Test.stopTest();

    // Tests don't start the auto number at 1, so the pattern is checked, not WTY-00001.
    // {00000} is a minimum of five digits; tests may number past 99999.
    String name = [SELECT Name FROM Warranty__c WHERE Id = :warranty.Id].Name;
    Assert.isTrue(
      Pattern.matches('WTY-\\d{5,}', name),
      'Expected WTY- and at least five digits, got ' + name
    );
  }

  // Criterion 2
  @IsTest
  static void refusesMissingPumpStartOrEnd() {
    Asset pump = createPump();
    List<Warranty__c> warranties = new List<Warranty__c>{
      TestDataFactory.newWarranty(null, START_DATE, END_DATE),
      TestDataFactory.newWarranty(pump.Id, null, END_DATE),
      TestDataFactory.newWarranty(pump.Id, START_DATE, null)
    };
    List<String> missingFields = new List<String>{
      'Pump__c',
      'Start_Date__c',
      'End_Date__c'
    };

    Test.startTest();
    List<Database.SaveResult> results = Database.insert(warranties, false);
    Test.stopTest();

    for (Integer i = 0; i < results.size(); i++) {
      Assert.isFalse(
        results[i].isSuccess(),
        'A warranty without ' + missingFields[i] + ' should not be saved'
      );
      Database.Error error = results[i].getErrors()[0];
      Assert.areEqual(
        StatusCode.REQUIRED_FIELD_MISSING,
        error.getStatusCode(),
        'Unexpected failure without ' +
          missingFields[i] +
          ': ' +
          error.getMessage()
      );
      Assert.isTrue(
        error.getFields().contains(missingFields[i]),
        'The error should name ' +
          missingFields[i] +
          ', got ' +
          error.getFields()
      );
    }
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Warranty__c],
      'No warranty should be saved'
    );
  }

  // Criterion 3, on create
  @IsTest
  static void refusesEndBeforeStartOnCreate() {
    Asset pump = createPump();
    Warranty__c warranty = TestDataFactory.newWarranty(
      pump.Id,
      START_DATE,
      START_DATE.addDays(-1)
    );

    Test.startTest();
    try {
      insert warranty;
      Assert.fail(
        'Expected End_Date_After_Start_Date to refuse an end date before the start date'
      );
    } catch (DmlException e) {
      assertEndBeforeStartRefused(e);
    }
    Test.stopTest();

    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Warranty__c],
      'No warranty should be saved'
    );
  }

  // Criterion 3, on update (WC-3 criterion 32). Run as a claims manager, because WC-3's
  // End_Date_Changes_Only_By_Extension would otherwise refuse the change first.
  @IsTest
  static void refusesEndBeforeStartOnUpdate() {
    User manager = TestDataFactory.createUser(
      'Claims_Manager',
      'Claims_Manager_Group',
      null
    );
    Asset pump = createPump();
    Warranty__c warranty = createWarranty(pump.Id, START_DATE, END_DATE);
    Warranty__c change = new Warranty__c(
      Id = warranty.Id,
      End_Date__c = START_DATE.addDays(-1)
    );

    Test.startTest();
    System.runAs(manager) {
      try {
        update change;
        Assert.fail(
          'Expected End_Date_After_Start_Date to refuse moving the end date before the start date'
        );
      } catch (DmlException e) {
        assertEndBeforeStartRefused(e);
      }
    }
    Test.stopTest();

    Warranty__c stored = [
      SELECT Start_Date__c, End_Date__c
      FROM Warranty__c
      WHERE Id = :warranty.Id
    ];
    Assert.areEqual(
      START_DATE,
      stored.Start_Date__c,
      'Start date should be unchanged'
    );
    Assert.areEqual(
      END_DATE,
      stored.End_Date__c,
      'End date should be unchanged'
    );
  }

  // Criterion 4
  @IsTest
  static void acceptsEndEqualToStart() {
    Asset pump = createPump();
    Warranty__c warranty = TestDataFactory.newWarranty(
      pump.Id,
      START_DATE,
      START_DATE
    );

    Test.startTest();
    insert warranty;
    Test.stopTest();

    Warranty__c stored = [
      SELECT Start_Date__c, End_Date__c
      FROM Warranty__c
      WHERE Id = :warranty.Id
    ];
    Assert.areEqual(
      stored.Start_Date__c,
      stored.End_Date__c,
      'A one-day warranty should be saved with equal dates'
    );
  }

  // Criterion 5. Active is read as a Claims_Base user: the deploying admin has no access to
  // the new field, and no profile is changed to give it.
  @IsTest
  static void activeFollowsToday() {
    User reader = TestDataFactory.createUser(
      null,
      null,
      new List<String>{ BASE_PERMISSION_SET }
    );
    List<Asset> pumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(1),
      5
    );
    Date today = Date.today();
    List<Warranty__c> warranties = new List<Warranty__c>{
      TestDataFactory.newWarranty(pumps[0].Id, today, today.addDays(10)),
      TestDataFactory.newWarranty(pumps[1].Id, today.addDays(-10), today),
      TestDataFactory.newWarranty(
        pumps[2].Id,
        today.addDays(-10),
        today.addDays(10)
      ),
      TestDataFactory.newWarranty(
        pumps[3].Id,
        today.addDays(-10),
        today.addDays(-1)
      ),
      TestDataFactory.newWarranty(
        pumps[4].Id,
        today.addDays(1),
        today.addDays(10)
      )
    };
    List<String> cases = new List<String>{
      'starts today',
      'ends today',
      'spans today',
      'ended yesterday',
      'starts tomorrow'
    };
    List<Boolean> expected = new List<Boolean>{
      true,
      true,
      true,
      false,
      false
    };

    Test.startTest();
    insert warranties;
    Test.stopTest();

    Map<Id, Warranty__c> stored;
    System.runAs(reader) {
      stored = new Map<Id, Warranty__c>(
        [SELECT Id, Is_Active__c FROM Warranty__c WITH USER_MODE]
      );
    }
    for (Integer i = 0; i < warranties.size(); i++) {
      Assert.areEqual(
        expected[i],
        stored.get(warranties[i].Id).Is_Active__c,
        'Active is wrong for a warranty that ' + cases[i]
      );
    }
  }

  // Criterion 6
  @IsTest
  static void pumpWithWarrantyCannotBeDeleted() {
    List<Asset> pumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(1),
      2
    );
    Asset pumpWithWarranty = pumps[0];
    Asset pumpWithoutWarranty = pumps[1];
    createWarranty(pumpWithWarranty.Id, START_DATE, END_DATE);

    Test.startTest();
    Database.DeleteResult refused = Database.delete(pumpWithWarranty, false);
    Database.DeleteResult allowed = Database.delete(pumpWithoutWarranty, false);
    Test.stopTest();

    Assert.isFalse(
      refused.isSuccess(),
      'A pump with a warranty should not be deleted'
    );
    Assert.areEqual(
      StatusCode.DELETE_FAILED,
      refused.getErrors()[0].getStatusCode(),
      'Unexpected failure: ' + refused.getErrors()[0].getMessage()
    );
    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Asset WHERE Id = :pumpWithWarranty.Id],
      'The pump with a warranty should still exist'
    );
    Assert.isTrue(
      allowed.isSuccess(),
      'A pump without warranties should be deleted: ' + allowed.getErrors()
    );
  }
}
