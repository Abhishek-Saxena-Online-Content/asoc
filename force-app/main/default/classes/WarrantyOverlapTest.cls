/**
 * WC-1 overlap check (plan 4.3), owned by the record-triggered Flow Warranty_AfterSave_Validate.
 * These tests pass only once that Flow is active: a Draft Flow does not run. The status code the
 * Flow's Custom Error produces is not documented in what was read, so the tests assert the failure
 * and the spec's message, and the observed status code is recorded after the first run in the org.
 * Since WC-3 only a claims manager changes a warranty's pump or dates, so the update tests run
 * their update as one; the insert tests are unchanged.
 */
@IsTest
private with sharing class WarrantyOverlapTest {
  private static final String OVERLAP_MESSAGE = 'This warranty\'s dates overlap another warranty for the same pump.';
  private static final Date JAN_1 = Date.newInstance(2026, 1, 1);
  private static final Date DEC_31 = Date.newInstance(2026, 12, 31);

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

  private static void assertOverlapRefused(DmlException e) {
    Assert.areEqual(
      OVERLAP_MESSAGE,
      e.getDmlMessage(0),
      'Unexpected failure: ' + e.getMessage()
    );
  }

  // WC-3: holds Correct_Warranty_Details, which the pump and date rules let through.
  private static User createManager() {
    return TestDataFactory.createUser(
      'Claims_Manager',
      'Claims_Manager_Group',
      null
    );
  }

  private static Integer countWarranties(Id pumpId) {
    return [SELECT COUNT() FROM Warranty__c WHERE Pump__c = :pumpId];
  }

  // Criterion 7
  @IsTest
  static void refusesNewWarrantyInsideExisting() {
    Asset pump = createPump();
    createWarranty(pump.Id, JAN_1, DEC_31);
    Warranty__c inside = TestDataFactory.newWarranty(
      pump.Id,
      Date.newInstance(2026, 6, 1),
      Date.newInstance(2026, 6, 30)
    );

    Test.startTest();
    try {
      insert inside;
      Assert.fail(
        'Expected the overlap check to refuse a warranty inside an existing one'
      );
    } catch (DmlException e) {
      assertOverlapRefused(e);
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      countWarranties(pump.Id),
      'Only the existing warranty should be stored'
    );
  }

  // Criterion 8: starting on the day another ends overlaps
  @IsTest
  static void refusesStartOnExistingEndDate() {
    Asset pump = createPump();
    createWarranty(pump.Id, JAN_1, DEC_31);
    Warranty__c touching = TestDataFactory.newWarranty(
      pump.Id,
      DEC_31,
      Date.newInstance(2027, 6, 30)
    );

    Test.startTest();
    try {
      insert touching;
      Assert.fail(
        'Expected the overlap check to refuse a warranty starting on the existing end date'
      );
    } catch (DmlException e) {
      assertOverlapRefused(e);
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      countWarranties(pump.Id),
      'Only the existing warranty should be stored'
    );
  }

  // Criterion 8: ending on the day another starts overlaps
  @IsTest
  static void refusesEndOnExistingStartDate() {
    Asset pump = createPump();
    createWarranty(pump.Id, JAN_1, DEC_31);
    Warranty__c touching = TestDataFactory.newWarranty(
      pump.Id,
      Date.newInstance(2025, 7, 1),
      JAN_1
    );

    Test.startTest();
    try {
      insert touching;
      Assert.fail(
        'Expected the overlap check to refuse a warranty ending on the existing start date'
      );
    } catch (DmlException e) {
      assertOverlapRefused(e);
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      countWarranties(pump.Id),
      'Only the existing warranty should be stored'
    );
  }

  // Criterion 8: starting the day after another ends does not overlap
  @IsTest
  static void acceptsStartDayAfterExistingEnds() {
    Asset pump = createPump();
    createWarranty(pump.Id, JAN_1, DEC_31);
    Warranty__c adjacent = TestDataFactory.newWarranty(
      pump.Id,
      DEC_31.addDays(1),
      Date.newInstance(2027, 12, 31)
    );

    Test.startTest();
    insert adjacent;
    Test.stopTest();

    Assert.areEqual(
      2,
      countWarranties(pump.Id),
      'Both adjacent warranties should be stored'
    );
  }

  // Criterion 9
  @IsTest
  static void allowsSameDatesOnDifferentPumps() {
    List<Asset> pumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(1),
      2
    );
    createWarranty(pumps[0].Id, JAN_1, DEC_31);
    Warranty__c sameDates = TestDataFactory.newWarranty(
      pumps[1].Id,
      JAN_1,
      DEC_31
    );

    Test.startTest();
    insert sameDates;
    Test.stopTest();

    Assert.areEqual(
      1,
      countWarranties(pumps[0].Id),
      'The first pump should keep its warranty'
    );
    Assert.areEqual(
      1,
      countWarranties(pumps[1].Id),
      'The second pump should have its warranty'
    );
  }

  // Criterion 10: date change
  @IsTest
  static void refusesDateChangeIntoOverlap() {
    User manager = createManager();
    Asset pump = createPump();
    Warranty__c first = createWarranty(pump.Id, JAN_1, DEC_31);
    createWarranty(pump.Id, DEC_31.addDays(1), Date.newInstance(2027, 12, 31));
    Warranty__c change = new Warranty__c(
      Id = first.Id,
      End_Date__c = Date.newInstance(2027, 1, 31)
    );

    Test.startTest();
    System.runAs(manager) {
      try {
        update change;
        Assert.fail(
          'Expected the overlap check to refuse extending into the next warranty'
        );
      } catch (DmlException e) {
        assertOverlapRefused(e);
      }
    }
    Test.stopTest();

    Assert.areEqual(
      DEC_31,
      [SELECT End_Date__c FROM Warranty__c WHERE Id = :first.Id].End_Date__c,
      'The end date should be unchanged'
    );
  }

  // Criterion 10: pump change
  @IsTest
  static void refusesPumpChangeIntoOverlap() {
    User manager = createManager();
    List<Asset> pumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(1),
      2
    );
    createWarranty(pumps[0].Id, JAN_1, DEC_31);
    Warranty__c other = createWarranty(pumps[1].Id, JAN_1, DEC_31);
    Warranty__c change = new Warranty__c(Id = other.Id, Pump__c = pumps[0].Id);

    Test.startTest();
    System.runAs(manager) {
      try {
        update change;
        Assert.fail(
          'Expected the overlap check to refuse moving a warranty onto a pump with an overlapping one'
        );
      } catch (DmlException e) {
        assertOverlapRefused(e);
      }
    }
    Test.stopTest();

    Assert.areEqual(
      pumps[1].Id,
      [SELECT Pump__c FROM Warranty__c WHERE Id = :other.Id].Pump__c,
      'The pump should be unchanged'
    );
  }

  // Criterion 11: a warranty is never compared with itself
  @IsTest
  static void allowsDateChangeWithoutSelfConflict() {
    User manager = createManager();
    Asset pump = createPump();
    Warranty__c warranty = createWarranty(pump.Id, JAN_1, DEC_31);
    Date newEnd = Date.newInstance(2027, 6, 30);
    Warranty__c change = new Warranty__c(
      Id = warranty.Id,
      End_Date__c = newEnd
    );

    Test.startTest();
    System.runAs(manager) {
      update change;
    }
    Test.stopTest();

    Assert.areEqual(
      newEnd,
      [SELECT End_Date__c FROM Warranty__c WHERE Id = :warranty.Id].End_Date__c,
      'The only warranty on a pump should take a new end date'
    );
  }

  // Criterion 11: an edit that changes neither pump nor dates is not refused
  @IsTest
  static void allowsUpdateWithoutPumpOrDateChange() {
    Asset pump = createPump();
    Warranty__c warranty = createWarranty(pump.Id, JAN_1, DEC_31);
    Warranty__c unchanged = [
      SELECT Id, Pump__c, Start_Date__c, End_Date__c
      FROM Warranty__c
      WHERE Id = :warranty.Id
    ];

    Test.startTest();
    update unchanged;
    Test.stopTest();

    Warranty__c stored = [
      SELECT Pump__c, Start_Date__c, End_Date__c
      FROM Warranty__c
      WHERE Id = :warranty.Id
    ];
    Assert.areEqual(pump.Id, stored.Pump__c, 'The pump should be unchanged');
    Assert.areEqual(
      JAN_1,
      stored.Start_Date__c,
      'The start date should be unchanged'
    );
    Assert.areEqual(
      DEC_31,
      stored.End_Date__c,
      'The end date should be unchanged'
    );
    Assert.areEqual(1, countWarranties(pump.Id), 'No warranty should be added');
  }

  // Criterion 13: 200 warranties, four adjacent per pump, in one insert
  @IsTest
  static void bulkInsertOf200WithoutOverlapsSucceeds() {
    List<Asset> pumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(5),
      10
    );
    List<Warranty__c> warranties = adjacentWarranties(pumps);

    Test.startTest();
    insert warranties;
    Test.stopTest();

    Assert.areEqual(
      200,
      [SELECT COUNT() FROM Warranty__c],
      'All 200 warranties should be saved'
    );
  }

  // Criterion 13: two warranties in the same insert overlap each other
  @IsTest
  static void bulkInsertWithOverlapInsideBatchIsRefused() {
    List<Asset> pumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(5),
      10
    );
    List<Warranty__c> warranties = adjacentWarranties(pumps);
    // The last warranty (2029, last pump) now starts on the end date of the one before it (2028).
    warranties[warranties.size() - 1].Start_Date__c = Date.newInstance(
      2028,
      12,
      31
    );

    Test.startTest();
    try {
      insert warranties;
      Assert.fail(
        'Expected the overlap check to refuse a save in which two new warranties overlap'
      );
    } catch (DmlException e) {
      assertOverlapRefused(e);
    }
    Test.stopTest();

    Assert.areEqual(
      0,
      [SELECT COUNT() FROM Warranty__c],
      'No warranty should be saved'
    );
  }

  // Four adjacent calendar-year warranties per pump, 2026 to 2029.
  private static List<Warranty__c> adjacentWarranties(List<Asset> pumps) {
    List<Warranty__c> warranties = new List<Warranty__c>();
    for (Asset pump : pumps) {
      for (Integer year = 2026; year <= 2029; year++) {
        warranties.add(
          TestDataFactory.newWarranty(
            pump.Id,
            Date.newInstance(year, 1, 1),
            Date.newInstance(year, 12, 31)
          )
        );
      }
    }
    Assert.areEqual(
      200,
      warranties.size(),
      'The bulk case needs 200 warranties'
    );
    return warranties;
  }
}
