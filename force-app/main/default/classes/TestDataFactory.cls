/**
 * Small shared helper for Apex tests (WC-1 plan 4.1): synthetic accounts, pumps (Assets),
 * warranties and test users. No framework. Tests create all their own data and never rely on
 * records already in the org.
 */
@IsTest
public with sharing class TestDataFactory {
  /** Profile for test users, so that all their access comes from the permission sets under test. */
  public static final String MINIMUM_ACCESS_PROFILE = 'Minimum Access - Salesforce';
  /** Used only if the minimum-access profile is missing (WC-1 criterion 30). */
  public static final String FALLBACK_PROFILE = 'Standard User';

  // Reserved example domain (RFC 2606): no real mailbox is ever addressed.
  private static final String EMAIL_DOMAIN = 'example.com';

  private static Integer usersCreated = 0;
  private static Id testProfileId;

  /**
   * Thrown when metadata a test depends on (profile, role, permission set or group) is missing.
   */
  public class FactoryException extends Exception {
  }

  /**
   * Inserts n accounts with synthetic, deterministic names.
   * @param n number of accounts to insert
   * @return the inserted accounts
   */
  public static List<Account> createAccounts(Integer n) {
    List<Account> accounts = new List<Account>();
    for (Integer i = 1; i <= n; i++) {
      accounts.add(
        new Account(
          Name = 'WC Test Customer ' + String.valueOf(i).leftPad(3, '0')
        )
      );
    }
    insert accounts;
    return accounts;
  }

  /**
   * Inserts perAccount pumps (Assets) for each account. An Asset needs an account or a contact.
   * @param accounts saved accounts that own the pumps
   * @param perAccount number of pumps for each account
   * @return the inserted pumps, in account order
   */
  public static List<Asset> createPumps(
    List<Account> accounts,
    Integer perAccount
  ) {
    List<Asset> pumps = new List<Asset>();
    for (Integer a = 0; a < accounts.size(); a++) {
      for (Integer p = 1; p <= perAccount; p++) {
        pumps.add(
          new Asset(
            Name = 'WC Test Pump ' + (a + 1) + '-' + p,
            AccountId = accounts[a].Id
          )
        );
      }
    }
    insert pumps;
    return pumps;
  }

  /**
   * Inserts one account, one pump and one warranty for it (WC-3 plan 4.2). Used by tests whose
   * claims must stay Draft: since WC-3, a claim for a pump with no warranty on its failure date
   * is rejected automatically.
   * @param startDate first day of cover
   * @param endDate last day of cover
   * @return the inserted pump
   */
  public static Asset createPumpWithWarranty(Date startDate, Date endDate) {
    Asset pump = createPumps(createAccounts(1), 1)[0];
    createWarranties(
      new List<Warranty__c>{ newWarranty(pump.Id, startDate, endDate) }
    );
    return pump;
  }

  /**
   * Returns an unsaved warranty.
   * @param pumpId the pump (Asset) the warranty covers
   * @param startDate first day of cover
   * @param endDate last day of cover
   * @return the unsaved warranty
   */
  public static Warranty__c newWarranty(
    Id pumpId,
    Date startDate,
    Date endDate
  ) {
    return new Warranty__c(
      Pump__c = pumpId,
      Start_Date__c = startDate,
      End_Date__c = endDate
    );
  }

  /**
   * Inserts the warranties and returns them.
   * @param warranties unsaved warranties
   * @return the same warranties, now with Ids
   */
  public static List<Warranty__c> createWarranties(
    List<Warranty__c> warranties
  ) {
    insert warranties;
    return warranties;
  }

  /**
   * Returns an unsaved claim with only Pump and Failure Date set. Status is left to its default.
   * @param pumpId the pump (Asset) the claim is for
   * @param failureDate the date the pump failed
   * @return the unsaved claim
   */
  public static Claim__c newClaim(Id pumpId, Date failureDate) {
    return new Claim__c(Pump__c = pumpId, Failure_Date__c = failureDate);
  }

  /**
   * Inserts the claims and returns them.
   * @param claims unsaved claims
   * @return the same claims, now with Ids
   */
  public static List<Claim__c> createClaims(List<Claim__c> claims) {
    insert claims;
    return claims;
  }

  /**
   * Inserts an active test user with the minimum-access profile, the given role (or none) and
   * the given permission set group and permission sets (either may be null). The user and the
   * assignments are inserted inside System.runAs of the running user, which keeps this setup
   * DML apart from the data DML in the calling test. Assignments made in a test are rolled back.
   * @param roleDeveloperName developer name of the user's role, or null for no role
   * @param permissionSetGroupName developer name of a permission set group to assign, or null
   * @param permissionSetNames API names of permission sets to assign, or null
   * @return the inserted user
   */
  public static User createUser(
    String roleDeveloperName,
    String permissionSetGroupName,
    List<String> permissionSetNames
  ) {
    usersCreated++;
    // Usernames are unique across all orgs, so the run-time org Id and time make them unique.
    String uniqueKey =
      usersCreated +
      '.' +
      System.now().getTime() +
      '.' +
      UserInfo.getOrganizationId();
    User user = new User(
      ProfileId = getTestProfileId(),
      UserRoleId = roleDeveloperName == null
        ? null
        : getRoleId(roleDeveloperName),
      FirstName = 'WC Test',
      LastName = 'User ' + usersCreated,
      Alias = 'wct' + usersCreated, // Alias allows at most 8 characters
      Email = 'wc.test.user' + usersCreated + '@' + EMAIL_DOMAIN,
      Username = 'wc.test.' + uniqueKey + '@' + EMAIL_DOMAIN,
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US',
      LocaleSidKey = 'en_US',
      TimeZoneSidKey = UserInfo.getTimeZone().getID()
    );

    System.runAs(new User(Id = UserInfo.getUserId())) {
      insert user;
      List<PermissionSetAssignment> assignments = new List<PermissionSetAssignment>();
      if (permissionSetGroupName != null) {
        Id groupId = getPermissionSetGroupId(permissionSetGroupName);
        // Makes sure the group's aggregated permissions are calculated before it is assigned.
        Test.calculatePermissionSetGroup(groupId);
        assignments.add(
          new PermissionSetAssignment(
            AssigneeId = user.Id,
            PermissionSetGroupId = groupId
          )
        );
      }
      if (permissionSetNames != null) {
        for (Id permissionSetId : getPermissionSetIds(permissionSetNames)) {
          assignments.add(
            new PermissionSetAssignment(
              AssigneeId = user.Id,
              PermissionSetId = permissionSetId
            )
          );
        }
      }
      insert assignments;
    }
    return user;
  }

  private static Id getTestProfileId() {
    if (testProfileId != null) {
      return testProfileId;
    }
    Id fallbackId;
    for (Profile profile : [
      SELECT Id, Name
      FROM Profile
      WHERE Name IN (:MINIMUM_ACCESS_PROFILE, :FALLBACK_PROFILE)
    ]) {
      if (profile.Name == MINIMUM_ACCESS_PROFILE) {
        testProfileId = profile.Id;
        return testProfileId;
      }
      fallbackId = profile.Id;
    }
    if (fallbackId == null) {
      throw new FactoryException(
        'Neither profile "' +
          MINIMUM_ACCESS_PROFILE +
          '" nor "' +
          FALLBACK_PROFILE +
          '" exists'
      );
    }
    testProfileId = fallbackId;
    return testProfileId;
  }

  private static Id getRoleId(String developerName) {
    List<UserRole> roles = [
      SELECT Id
      FROM UserRole
      WHERE DeveloperName = :developerName
    ];
    if (roles.isEmpty()) {
      throw new FactoryException(
        'No role with developer name ' + developerName
      );
    }
    return roles[0].Id;
  }

  private static Id getPermissionSetGroupId(String developerName) {
    List<PermissionSetGroup> groups = [
      SELECT Id
      FROM PermissionSetGroup
      WHERE DeveloperName = :developerName AND NamespacePrefix = NULL
    ];
    if (groups.isEmpty()) {
      throw new FactoryException(
        'No permission set group with developer name ' + developerName
      );
    }
    return groups[0].Id;
  }

  private static Set<Id> getPermissionSetIds(List<String> names) {
    Map<Id, PermissionSet> permissionSets = new Map<Id, PermissionSet>(
      [
        SELECT Id
        FROM PermissionSet
        WHERE
          Name IN :names
          AND NamespacePrefix = NULL
          AND IsOwnedByProfile = FALSE
      ]
    );
    if (permissionSets.size() != new Set<String>(names).size()) {
      throw new FactoryException('Not every permission set exists: ' + names);
    }
    return permissionSets.keySet();
  }
}
