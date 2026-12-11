/**
 * WC-2 Flow Claim_BeforeSave_SetWarranty (plan 4.3 and 4.6): entry on create and on a Pump or
 * Failure Date change, exclusion on other edits, both branches, a pump with no warranties, bulk
 * of 200 across pumps and a repeated run without change. These tests pass only while the Flow is
 * active (plan step 8). Status is never set, so the picklist default is what the entry condition
 * sees. Since WC-3, Flow Claim_BeforeSave_AutoReject runs after it in the same save: a claim with
 * no warranty, or that failed after its warranty ended, is Rejected; the warranty this Flow sets
 * is unchanged.
 *
 * Fixture: P1 with warranties 01/04/2022-31/03/2024 and 01/04/2024-31/03/2027; P2 with none;
 * P3 with one warranty 01/04/2022-31/03/2024; P4 with one warranty 01/01/2026-31/12/2027.
 */
@IsTest
private with sharing class ClaimWarrantyTest {
  private static final Date D_2026_12_02 = Date.newInstance(2026, 12, 2);
  private static final Date D_2024_04_01 = Date.newInstance(2024, 4, 1);
  private static final Date D_2024_03_31 = Date.newInstance(2024, 3, 31);
  private static final Date D_2022_03_15 = Date.newInstance(2022, 3, 15);
  private static final Date D_2024_06_01 = Date.newInstance(2024, 6, 1);
  private static final Date D_2023_01_10 = Date.newInstance(2023, 1, 10);
  private static final List<Date> BULK_DATES = new List<Date>{
    D_2026_12_02,
    D_2024_04_01,
    D_2024_03_31,
    D_2022_03_15,
    D_2024_06_01
  };

  private static Map<String, Asset> pumps;
  private static Map<String, Id> warranties;
  private static Map<Id, Date> endDates;

  @TestSetup
  static void createFixture() {
    List<Asset> created = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(1),
      4
    );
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
          created[2].Id,
          Date.newInstance(2022, 4, 1),
          Date.newInstance(2024, 3, 31)
        ),
        TestDataFactory.newWarranty(
          created[3].Id,
          Date.newInstance(2026, 1, 1),
          Date.newInstance(2027, 12, 31)
        )
      }
    );
  }

  // Loads the fixture: pumps by P1 to P4, warranties by P1-2022, P1-2024, P3-2022, P4-2026.
  private static void loadFixture() {
    pumps = new Map<String, Asset>();
    Map<Id, String> keysByPumpId = new Map<Id, String>();
    Integer i = 1;
    for (Asset pump : [
      SELECT Id, Name
      FROM Asset
      WHERE Name LIKE 'WC Test Pump %'
      ORDER BY Name
    ]) {
      String key = 'P' + i++;
      pumps.put(key, pump);
      keysByPumpId.put(pump.Id, key);
    }
    warranties = new Map<String, Id>();
    endDates = new Map<Id, Date>();
    for (Warranty__c warranty : [
      SELECT Id, Pump__c, Start_Date__c, End_Date__c
      FROM Warranty__c
    ]) {
      endDates.put(warranty.Id, warranty.End_Date__c);
      warranties.put(
        keysByPumpId.get(warranty.Pump__c) +
          '-' +
          warranty.Start_Date__c.year(),
        warranty.Id
      );
    }
  }

  // The warranty criteria 14 to 19 give each pump and failure date in the fixture.
  private static Id expectedWarranty(String pumpKey, Date failureDate) {
    if (pumpKey == 'P1') {
      if (failureDate >= D_2024_04_01) {
        return warranties.get('P1-2024');
      }
      return failureDate >= Date.newInstance(2022, 4, 1)
        ? warranties.get('P1-2022')
        : null;
    }
    if (pumpKey == 'P3') {
      return failureDate >= Date.newInstance(2022, 4, 1)
        ? warranties.get('P3-2022')
        : null;
    }
    if (pumpKey == 'P4') {
      return failureDate >= Date.newInstance(2026, 1, 1)
        ? warranties.get('P4-2026')
        : null;
    }
    return null;
  }

  // WC-3 rule 1 for the fixture, none of whose pumps is excluded: Rejected with no warranty or a
  // failure after its end date, otherwise Draft.
  private static String expectedStatus(Id warranty, Date failureDate) {
    return warranty == null ||
      failureDate > endDates.get(warranty)
      ? 'Rejected'
      : 'Draft';
  }

  private static Claim__c fileClaim(String pumpKey, Date failureDate) {
    return TestDataFactory.createClaims(
      new List<Claim__c>{
        TestDataFactory.newClaim(pumps.get(pumpKey).Id, failureDate)
      }
    )[0];
  }

  private static Claim__c stored(Id claimId) {
    return [
      SELECT Warranty__c, Status__c, Pump__c
      FROM Claim__c
      WHERE Id = :claimId
    ];
  }

  private static Id insertOneAndGetWarranty(String pumpKey, Date failureDate) {
    Claim__c claim = TestDataFactory.newClaim(
      pumps.get(pumpKey).Id,
      failureDate
    );
    Test.startTest();
    insert claim;
    Test.stopTest();
    return stored(claim.Id).Warranty__c;
  }

  // Criterion 14
  @IsTest
  static void picksLatestStartOnOrBeforeFailure() {
    loadFixture();
    Assert.areEqual(
      warranties.get('P1-2024'),
      insertOneAndGetWarranty('P1', D_2026_12_02),
      'Failure on 02/12/2026 should get the 2024 to 2027 warranty'
    );
  }

  // Criterion 15
  @IsTest
  static void startDayPicksNewWarranty() {
    loadFixture();
    Assert.areEqual(
      warranties.get('P1-2024'),
      insertOneAndGetWarranty('P1', D_2024_04_01),
      'Failure on the start day of the second warranty should get it'
    );
  }

  // Criterion 16
  @IsTest
  static void lastDayKeepsOldWarranty() {
    loadFixture();
    Assert.areEqual(
      warranties.get('P1-2022'),
      insertOneAndGetWarranty('P1', D_2024_03_31),
      'Failure on the last day of the first warranty should get it'
    );
  }

  // Criterion 17
  @IsTest
  static void beforeAnyWarrantyLeavesBlank() {
    loadFixture();
    Claim__c claim = TestDataFactory.newClaim(pumps.get('P1').Id, D_2022_03_15);

    Test.startTest();
    insert claim;
    Test.stopTest();

    Claim__c result = stored(claim.Id);
    Assert.isNull(
      result.Warranty__c,
      'Failure before any warranty should leave it blank'
    );
    Assert.areEqual(
      'Rejected',
      result.Status__c,
      'Since WC-3 a claim with no warranty is Rejected'
    );
  }

  // Criterion 18
  @IsTest
  static void pumpWithoutWarrantiesLeavesBlank() {
    loadFixture();
    Claim__c claim = TestDataFactory.newClaim(pumps.get('P2').Id, D_2026_12_02);

    Test.startTest();
    insert claim;
    Test.stopTest();

    Claim__c result = stored(claim.Id);
    Assert.isNull(
      result.Warranty__c,
      'A pump with no warranties should leave it blank'
    );
    Assert.areEqual(
      'Rejected',
      result.Status__c,
      'Since WC-3 a claim with no warranty is Rejected'
    );
  }

  // Criterion 19
  @IsTest
  static void endedWarrantyIsStillAssigned() {
    loadFixture();
    Assert.areEqual(
      warranties.get('P3-2022'),
      insertOneAndGetWarranty('P3', D_2024_06_01),
      'An ended warranty is still the claim\'s warranty'
    );
  }

  // Criterion 20
  @IsTest
  static void failureDateChangeRecalculates() {
    loadFixture();
    Claim__c claim = fileClaim('P1', D_2026_12_02);
    Assert.areEqual(
      warranties.get('P1-2024'),
      stored(claim.Id).Warranty__c,
      'Setup: the claim should start with the 2024 warranty'
    );

    Test.startTest();
    update new Claim__c(Id = claim.Id, Failure_Date__c = D_2023_01_10);
    Id afterFirstChange = stored(claim.Id).Warranty__c;
    update new Claim__c(Id = claim.Id, Failure_Date__c = D_2022_03_15);
    Test.stopTest();

    Assert.areEqual(
      warranties.get('P1-2022'),
      afterFirstChange,
      'A failure date of 10/01/2023 should get the 2022 warranty'
    );
    Assert.isNull(
      stored(claim.Id).Warranty__c,
      'A failure date before any warranty should clear it'
    );
  }

  // Criterion 43
  @IsTest
  static void pumpChangeRecalculates() {
    loadFixture();
    Claim__c claim = fileClaim('P1', D_2026_12_02);

    Test.startTest();
    update new Claim__c(Id = claim.Id, Pump__c = pumps.get('P4').Id);
    Claim__c afterMove = stored(claim.Id);
    update new Claim__c(Id = claim.Id, Pump__c = pumps.get('P2').Id);
    Test.stopTest();

    Assert.areEqual(
      pumps.get('P4').Id,
      afterMove.Pump__c,
      'The pump should change'
    );
    Assert.areEqual(
      warranties.get('P4-2026'),
      afterMove.Warranty__c,
      'The warranty should be the new pump\'s'
    );
    Assert.isNull(
      stored(claim.Id).Warranty__c,
      'A pump with no warranty on the failure date should clear it'
    );
  }

  // Criterion 23. Since WC-3 the claim must stay Draft to be checked again, so it is on P3 with the
  // P3-2022 warranty; a claim with no warranty would be rejected on insert and never re-checked.
  @IsTest
  static void newWarrantyDoesNotChangeExistingClaims() {
    loadFixture();
    Claim__c claim = fileClaim('P3', D_2023_01_10);
    Warranty__c added = TestDataFactory.newWarranty(
      pumps.get('P3').Id,
      Date.newInstance(2026, 1, 1),
      Date.newInstance(2026, 12, 31)
    );

    Test.startTest();
    insert added;
    Id afterNewWarranty = stored(claim.Id).Warranty__c;
    update new Claim__c(
      Id = claim.Id,
      Failure_Description__c = 'Customer called again.'
    );
    Id afterOtherEdit = stored(claim.Id).Warranty__c;
    update new Claim__c(
      Id = claim.Id,
      Failure_Date__c = Date.newInstance(2026, 12, 3)
    );
    Test.stopTest();

    Assert.areEqual(
      warranties.get('P3-2022'),
      afterNewWarranty,
      'A new warranty should not change an existing claim'
    );
    Assert.areEqual(
      warranties.get('P3-2022'),
      afterOtherEdit,
      'Editing What Happened should not recalculate the warranty'
    );
    Assert.areEqual(
      added.Id,
      stored(claim.Id).Warranty__c,
      'Changing the failure date should pick up the new warranty'
    );
  }

  private static List<Claim__c> bulkClaims() {
    List<String> keys = new List<String>{ 'P1', 'P2', 'P3', 'P4' };
    List<Claim__c> claims = new List<Claim__c>();
    for (Integer i = 0; i < 200; i++) {
      claims.add(
        TestDataFactory.newClaim(
          pumps.get(keys[Math.mod(i, 4)]).Id,
          BULK_DATES[Math.mod(i / 4, BULK_DATES.size())]
        )
      );
    }
    return claims;
  }

  private static void assertBulkWarranties(Set<Id> claimIds) {
    Map<Id, String> keysByPumpId = new Map<Id, String>();
    for (String key : pumps.keySet()) {
      keysByPumpId.put(pumps.get(key).Id, key);
    }
    List<Claim__c> results = [
      SELECT Pump__c, Failure_Date__c, Warranty__c, Status__c
      FROM Claim__c
      WHERE Id IN :claimIds
    ];
    Assert.areEqual(200, results.size(), 'All 200 claims should be saved');
    Integer withWarranty = 0;
    for (Claim__c claim : results) {
      Id expected = expectedWarranty(
        keysByPumpId.get(claim.Pump__c),
        claim.Failure_Date__c
      );
      Assert.areEqual(
        expected,
        claim.Warranty__c,
        'Wrong warranty for ' +
          keysByPumpId.get(claim.Pump__c) +
          ' on ' +
          claim.Failure_Date__c
      );
      Assert.areEqual(
        expectedStatus(expected, claim.Failure_Date__c),
        claim.Status__c,
        'Wrong status for ' +
          keysByPumpId.get(claim.Pump__c) +
          ' on ' +
          claim.Failure_Date__c
      );
      if (claim.Warranty__c != null) {
        withWarranty++;
      }
    }
    Assert.isTrue(
      withWarranty > 0 && withWarranty < 200,
      'The batch should mix claims with and without a warranty, got ' +
      withWarranty
    );
  }

  // Criterion 24
  @IsTest
  static void bulkInsertOf200AcrossPumps() {
    loadFixture();
    List<Claim__c> claims = bulkClaims();

    Test.startTest();
    insert claims;
    Test.stopTest();

    assertBulkWarranties(new Map<Id, Claim__c>(claims).keySet());
  }

  // Criteria 23 and 24: a repeated run with no relevant change keeps every warranty
  @IsTest
  static void bulkUpdateWithoutRelevantChangeKeepsWarranty() {
    loadFixture();
    List<Claim__c> claims = TestDataFactory.createClaims(bulkClaims());
    List<Claim__c> changes = new List<Claim__c>();
    for (Claim__c claim : claims) {
      changes.add(
        new Claim__c(Id = claim.Id, Failure_Description__c = 'Updated.')
      );
    }

    Test.startTest();
    update changes;
    Test.stopTest();

    assertBulkWarranties(new Map<Id, Claim__c>(claims).keySet());
  }
}
