/**
 * WC-1 sharing, permissions and app (plan 4.4). Permission tests use user-mode DML and SOQL
 * inside System.runAs, because runAs alone does not enforce object or field permissions.
 * Test users, their roles and their permission set assignments are test data and are rolled back.
 * These tests do not depend on Flow Warranty_AfterSave_Validate: no scenario creates an overlap.
 * WC-3 rule 8: only a claims manager changes a warranty's pump or dates once it is created.
 */
@IsTest
private with sharing class WarrantyAccessTest {
  private static final String SERVICE_HEAD = 'Service_Head';
  private static final String CLAIMS_MANAGER = 'Claims_Manager';
  private static final String FINANCE_CONTROLLER = 'Finance_Controller';
  private static final String SERVICE_AGENT = 'Service_Agent';
  private static final String AGENT_GROUP = 'Claims_Agent_Group';
  private static final String MANAGER_GROUP = 'Claims_Manager_Group';
  private static final String END_DATE_MESSAGE = 'The end date changes only when an extension is accepted. Ask a claims manager to correct a mistake.';
  private static final String BASE_PERMISSION_SET = 'Claims_Base';
  private static final String AGENT_PERMISSION_SET = 'Claims_Agent';
  private static final Date JAN_1 = Date.newInstance(2026, 1, 1);
  private static final Date DEC_31 = Date.newInstance(2026, 12, 31);
  private static final Date NEW_END = Date.newInstance(2027, 1, 31);

  // Agent persona, or one of the two fixtures that prove the sharing rule and the hierarchy.
  private static User createAgentInRole(String roleDeveloperName) {
    return TestDataFactory.createUser(roleDeveloperName, AGENT_GROUP, null);
  }

  // Reader persona: no role, Claims_Base only.
  private static User createReader() {
    return TestDataFactory.createUser(
      null,
      null,
      new List<String>{ BASE_PERMISSION_SET }
    );
  }

  private static Asset createPump() {
    return TestDataFactory.createPumps(TestDataFactory.createAccounts(1), 1)[0];
  }

  // Owned by ownerId, or by the running user when ownerId is null.
  private static Warranty__c createWarranty(Id pumpId, Id ownerId) {
    Warranty__c warranty = TestDataFactory.newWarranty(pumpId, JAN_1, DEC_31);
    if (ownerId != null) {
      warranty.OwnerId = ownerId;
    }
    return TestDataFactory.createWarranties(
      new List<Warranty__c>{ warranty }
    )[0];
  }

  private static Date storedEndDate(Id warrantyId) {
    return [SELECT End_Date__c FROM Warranty__c WHERE Id = :warrantyId]
    .End_Date__c;
  }

  private static Id permissionSetId(String name) {
    return [
      SELECT Id
      FROM PermissionSet
      WHERE Name = :name AND NamespacePrefix = NULL AND IsOwnedByProfile = FALSE
    ]
    .Id;
  }

  // Record access: the user has the object permission but no edit access to this record.
  private static void assertRecordAccessDenied(DmlException e) {
    Assert.areEqual(
      StatusCode.INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY,
      e.getDmlType(0),
      'Expected a record access denial, got: ' + e.getMessage()
    );
  }

  // Object permission: user-mode DML without the object permission throws a TypeException,
  // not a DmlException (seen in deployment validation, 2026-12-08).
  private static void assertObjectPermissionDenied(
    TypeException e,
    String operation
  ) {
    Assert.areEqual(
      'DML operation ' + operation + ' not allowed on Warranty__c',
      e.getMessage(),
      'Expected the missing ' + operation + ' permission to stop the change'
    );
  }

  // Criterion 14
  @IsTest
  static void sharingDefaults() {
    EntityDefinition warranty = [
      SELECT InternalSharingModel, ExternalSharingModel
      FROM EntityDefinition
      WHERE QualifiedApiName = 'Warranty__c'
    ];

    Assert.areEqual(
      'Read',
      warranty.InternalSharingModel,
      'Internal sharing should be Public Read Only'
    );
    Assert.areEqual(
      'Private',
      warranty.ExternalSharingModel,
      'External sharing should be Private'
    );
  }

  // Criteria 14 and 16: Grant Access Using Hierarchies. Since WC-3 the manager holds
  // Claims_Manager_Group, whose custom permission lets the date change past the WC-3 rules.
  @IsTest
  static void managerEditsThroughHierarchy() {
    User agent = createAgentInRole(SERVICE_AGENT);
    User manager = TestDataFactory.createUser(
      CLAIMS_MANAGER,
      MANAGER_GROUP,
      null
    );
    // Owned by an agent, below the manager. The sharing default is Read and the rule shares with
    // Service Agent only, so the manager can edit it only through the role hierarchy.
    Warranty__c warranty = createWarranty(createPump().Id, agent.Id);
    Warranty__c change = new Warranty__c(
      Id = warranty.Id,
      End_Date__c = NEW_END
    );

    Test.startTest();
    System.runAs(manager) {
      Database.update(change, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Assert.areEqual(
      NEW_END,
      storedEndDate(warranty.Id),
      'A Claims Manager should edit a warranty owned by an agent below them'
    );
  }

  // Criterion 15
  @IsTest
  static void roleHierarchyMatchesDesign() {
    Map<String, UserRole> rolesByName = new Map<String, UserRole>();
    Map<Id, String> namesById = new Map<Id, String>();
    for (UserRole role : [
      SELECT Id, DeveloperName, ParentRoleId
      FROM UserRole
      WHERE
        DeveloperName IN (
          :SERVICE_HEAD,
          :CLAIMS_MANAGER,
          :FINANCE_CONTROLLER,
          :SERVICE_AGENT
        )
    ]) {
      rolesByName.put(role.DeveloperName, role);
      namesById.put(role.Id, role.DeveloperName);
    }

    Assert.areEqual(
      4,
      rolesByName.size(),
      'All four roles should exist, found ' + rolesByName.keySet()
    );
    Assert.isNull(
      rolesByName.get(SERVICE_HEAD).ParentRoleId,
      'Service Head should be at the top'
    );
    Assert.areEqual(
      SERVICE_HEAD,
      namesById.get((Id) rolesByName.get(CLAIMS_MANAGER).ParentRoleId),
      'Claims Manager should be under Service Head'
    );
    Assert.areEqual(
      SERVICE_HEAD,
      namesById.get((Id) rolesByName.get(FINANCE_CONTROLLER).ParentRoleId),
      'Finance Controller should be under Service Head'
    );
    Assert.areEqual(
      CLAIMS_MANAGER,
      namesById.get((Id) rolesByName.get(SERVICE_AGENT).ParentRoleId),
      'Service Agent should be under Claims Manager'
    );
  }

  // Criteria 1 and 17
  @IsTest
  static void agentCreatesWarranty() {
    User agent = createAgentInRole(SERVICE_AGENT);
    Warranty__c warranty = TestDataFactory.newWarranty(
      createPump().Id,
      JAN_1,
      DEC_31
    );

    Test.startTest();
    System.runAs(agent) {
      Database.insert(warranty, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Warranty__c stored = [
      SELECT Name, OwnerId
      FROM Warranty__c
      WHERE Id = :warranty.Id
    ];
    // {00000} is a minimum of five digits; tests may number past 99999.
    Assert.isTrue(
      Pattern.matches('WTY-\\d{5,}', stored.Name),
      'Expected WTY- and at least five digits, got ' + stored.Name
    );
    Assert.areEqual(
      agent.Id,
      stored.OwnerId,
      'The agent should own the warranty they created'
    );
  }

  // Criteria 16 and 17; WC-3 criterion 30. The sharing rule still gives the agent edit access to
  // another user's warranty: the change is refused by WC-3's end-date rule, not by record access.
  @IsTest
  static void agentEditsWarrantyOwnedByAnotherUser() {
    User agent = createAgentInRole(SERVICE_AGENT);
    Warranty__c warranty = createWarranty(createPump().Id, null);
    Warranty__c change = new Warranty__c(
      Id = warranty.Id,
      End_Date__c = NEW_END
    );

    Test.startTest();
    System.runAs(agent) {
      try {
        Database.update(change, AccessLevel.USER_MODE);
        Assert.fail(
          'Since WC-3 an agent should not change a warranty\'s end date'
        );
      } catch (DmlException e) {
        Assert.areEqual(
          StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,
          e.getDmlType(0),
          'Expected the end-date rule, not a record access denial: ' +
          e.getMessage()
        );
        Assert.areEqual(
          END_DATE_MESSAGE,
          e.getDmlMessage(0),
          'The rule should show the spec message'
        );
      }
    }
    Test.stopTest();

    Warranty__c stored = [
      SELECT OwnerId, End_Date__c
      FROM Warranty__c
      WHERE Id = :warranty.Id
    ];
    Assert.areEqual(
      UserInfo.getUserId(),
      stored.OwnerId,
      'The warranty should still be owned by the user who created it'
    );
    Assert.areEqual(
      DEC_31,
      stored.End_Date__c,
      'The end date should be unchanged'
    );
  }

  // Criterion 16: the rule is for the Service Agent role only
  @IsTest
  static void otherRoleCannotEditOthersWarranty() {
    User otherRole = createAgentInRole(FINANCE_CONTROLLER);
    Warranty__c warranty = createWarranty(createPump().Id, null);
    Warranty__c change = new Warranty__c(
      Id = warranty.Id,
      End_Date__c = NEW_END
    );

    Test.startTest();
    System.runAs(otherRole) {
      try {
        Database.update(change, AccessLevel.USER_MODE);
        Assert.fail(
          'A Finance Controller with the agent permissions should not edit another user\'s warranty'
        );
      } catch (DmlException e) {
        assertRecordAccessDenied(e);
      }
    }
    Test.stopTest();

    Assert.areEqual(
      DEC_31,
      storedEndDate(warranty.Id),
      'The end date should be unchanged'
    );
  }

  // Criterion 20
  @IsTest
  static void agentCannotDeleteWarranty() {
    User agent = createAgentInRole(SERVICE_AGENT);
    // Owned by the agent, so record access is not what stops the delete: the missing Delete permission is.
    Warranty__c warranty = createWarranty(createPump().Id, agent.Id);

    Test.startTest();
    System.runAs(agent) {
      try {
        Database.delete(warranty, AccessLevel.USER_MODE);
        Assert.fail('An agent should not delete a warranty');
      } catch (TypeException e) {
        assertObjectPermissionDenied(e, 'DELETE');
      }
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Warranty__c WHERE Id = :warranty.Id],
      'The warranty should still exist'
    );
  }

  // Criteria 18 and 19
  @IsTest
  static void readerReadsWarrantiesIncludingActive() {
    User reader = createReader();
    Account customer = TestDataFactory.createAccounts(1)[0];
    Asset pump = TestDataFactory.createPumps(
      new List<Account>{ customer },
      1
    )[0];
    Date today = Date.today();
    Warranty__c warranty = TestDataFactory.createWarranties(
      new List<Warranty__c>{
        TestDataFactory.newWarranty(
          pump.Id,
          today.addDays(-1),
          today.addDays(1)
        )
      }
    )[0];
    List<Warranty__c> warranties;
    List<Account> accounts;
    List<Asset> pumps;

    Test.startTest();
    System.runAs(reader) {
      warranties = [
        SELECT Id, Name, Pump__c, Start_Date__c, End_Date__c, Is_Active__c
        FROM Warranty__c
        WHERE Id = :warranty.Id
        WITH USER_MODE
      ];
      accounts = [
        SELECT Id, Name
        FROM Account
        WHERE Id = :customer.Id
        WITH USER_MODE
      ];
      pumps = [SELECT Id, Name FROM Asset WHERE Id = :pump.Id WITH USER_MODE];
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      warranties.size(),
      'The reader should read a warranty created by another user'
    );
    Assert.isTrue(
      warranties[0].Is_Active__c,
      'The reader should read Active, ticked for a warranty spanning today'
    );
    Assert.areEqual(1, accounts.size(), 'The reader should read the account');
    Assert.areEqual(1, pumps.size(), 'The reader should read the pump');
  }

  // Criterion 18
  @IsTest
  static void readerCannotCreateOrEdit() {
    User reader = createReader();
    Asset pump = createPump();
    Warranty__c existing = createWarranty(pump.Id, null);
    Warranty__c newWarranty = TestDataFactory.newWarranty(
      pump.Id,
      Date.newInstance(2027, 1, 1),
      Date.newInstance(2027, 12, 31)
    );
    Warranty__c change = new Warranty__c(
      Id = existing.Id,
      End_Date__c = NEW_END
    );

    Test.startTest();
    System.runAs(reader) {
      try {
        Database.insert(newWarranty, AccessLevel.USER_MODE);
        Assert.fail('A reader should not create a warranty');
      } catch (TypeException e) {
        assertObjectPermissionDenied(e, 'INSERT');
      }
      try {
        Database.update(change, AccessLevel.USER_MODE);
        Assert.fail('A reader should not edit a warranty');
      } catch (TypeException e) {
        assertObjectPermissionDenied(e, 'UPDATE');
      }
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Warranty__c WHERE Pump__c = :pump.Id],
      'No warranty should be added'
    );
    Assert.areEqual(
      DEC_31,
      storedEndDate(existing.Id),
      'The end date should be unchanged'
    );
  }

  // Criteria 19 and 24 (the Warranties tab exists and Claims_Base makes it Visible)
  @IsTest
  static void baseGrantsAppTabAndRead() {
    Id baseId = permissionSetId(BASE_PERMISSION_SET);
    List<String> readObjects = new List<String>{
      'Account',
      'Asset',
      'Warranty__c'
    };

    Map<String, ObjectPermissions> objectsByName = new Map<String, ObjectPermissions>();
    for (ObjectPermissions permissions : [
      SELECT
        SobjectType,
        PermissionsRead,
        PermissionsCreate,
        PermissionsEdit,
        PermissionsDelete,
        PermissionsViewAllRecords,
        PermissionsModifyAllRecords
      FROM ObjectPermissions
      WHERE ParentId = :baseId AND SobjectType IN :readObjects
    ]) {
      objectsByName.put(permissions.SobjectType, permissions);
    }
    for (String objectName : readObjects) {
      ObjectPermissions permissions = objectsByName.get(objectName);
      Assert.isNotNull(
        permissions,
        'Claims_Base should grant access to ' + objectName
      );
      Assert.isTrue(
        permissions.PermissionsRead,
        'Claims_Base should grant Read on ' + objectName
      );
      Assert.isFalse(
        permissions.PermissionsCreate ||
          permissions.PermissionsEdit ||
          permissions.PermissionsDelete ||
          permissions.PermissionsViewAllRecords ||
          permissions.PermissionsModifyAllRecords,
        'Claims_Base should grant only Read on ' + objectName
      );
    }

    List<FieldPermissions> warrantyFields = [
      SELECT Field, PermissionsRead, PermissionsEdit
      FROM FieldPermissions
      WHERE ParentId = :baseId AND SobjectType = 'Warranty__c'
    ];
    Assert.areEqual(
      1,
      warrantyFields.size(),
      'Claims_Base should hold one Warranty field permission, found ' +
      warrantyFields
    );
    Assert.areEqual(
      'Warranty__c.Is_Active__c',
      warrantyFields[0].Field,
      'Unexpected field'
    );
    Assert.isTrue(
      warrantyFields[0].PermissionsRead,
      'Active should be readable'
    );
    Assert.isFalse(
      warrantyFields[0].PermissionsEdit,
      'Active should not be editable'
    );

    List<PermissionSetTabSetting> tabs = [
      SELECT Visibility
      FROM PermissionSetTabSetting
      WHERE ParentId = :baseId AND Name = 'Warranty__c'
    ];
    Assert.areEqual(
      1,
      tabs.size(),
      'Claims_Base should set the Warranties tab'
    );
    Assert.areEqual(
      'DefaultOn',
      tabs[0].Visibility,
      'The Warranties tab should be Visible'
    );

    // AppDefinition lists only the apps the running user can open, so it can't identify the app
    // here. Claims_Base must grant exactly one app (TabSet); that it is Warranty Claims is checked
    // with a read-only org query after deploy (plan 4.5).
    Assert.areEqual(
      1,
      [
        SELECT COUNT()
        FROM SetupEntityAccess
        WHERE ParentId = :baseId AND SetupEntityType = 'TabSet'
      ],
      'Claims_Base should make exactly one app visible'
    );
  }

  // Criterion 20
  @IsTest
  static void noDeleteViewAllOrModifyAllOnWarranty() {
    Id agentId = permissionSetId(AGENT_PERMISSION_SET);
    ObjectPermissions agent = [
      SELECT
        PermissionsRead,
        PermissionsCreate,
        PermissionsEdit,
        PermissionsDelete,
        PermissionsViewAllRecords,
        PermissionsModifyAllRecords
      FROM ObjectPermissions
      WHERE ParentId = :agentId AND SobjectType = 'Warranty__c'
    ];
    Assert.isTrue(
      agent.PermissionsCreate,
      'Claims_Agent should grant Create on Warranty'
    );
    Assert.isTrue(
      agent.PermissionsEdit,
      'Claims_Agent should grant Edit on Warranty'
    );
    Assert.isFalse(
      agent.PermissionsDelete,
      'Claims_Agent should not grant Delete on Warranty'
    );
    Assert.isFalse(
      agent.PermissionsViewAllRecords,
      'Claims_Agent should not grant View All'
    );
    Assert.isFalse(
      agent.PermissionsModifyAllRecords,
      'Claims_Agent should not grant Modify All'
    );

    List<String> broadGrants = new List<String>();
    for (ObjectPermissions permissions : [
      SELECT Parent.Name
      FROM ObjectPermissions
      WHERE
        SobjectType = 'Warranty__c'
        AND Parent.IsOwnedByProfile = FALSE
        AND (PermissionsDelete = TRUE
        OR PermissionsViewAllRecords = TRUE
        OR PermissionsModifyAllRecords = TRUE)
    ]) {
      broadGrants.add(permissions.Parent.Name);
    }
    Assert.isTrue(
      broadGrants.isEmpty(),
      'No permission set should grant Delete, View All or Modify All on Warranty, found ' +
      broadGrants
    );
  }

  // Criterion 21
  @IsTest
  static void groupContainsBaseAndAgent() {
    Set<String> names = new Set<String>();
    for (PermissionSetGroupComponent component : [
      SELECT PermissionSet.Name
      FROM PermissionSetGroupComponent
      WHERE PermissionSetGroup.DeveloperName = :AGENT_GROUP
    ]) {
      names.add(component.PermissionSet.Name);
    }

    Assert.areEqual(
      new Set<String>{ BASE_PERMISSION_SET, AGENT_PERMISSION_SET },
      names,
      'Claims_Agent_Group should contain exactly Claims_Base and Claims_Agent'
    );
  }

  // Criterion 22
  @IsTest
  static void requiredFieldsHaveNoFieldPermissions() {
    List<FieldPermissions> rows = [
      SELECT Parent.Name, Field
      FROM FieldPermissions
      WHERE
        SobjectType = 'Warranty__c'
        AND Field IN (
          'Warranty__c.Pump__c',
          'Warranty__c.Start_Date__c',
          'Warranty__c.End_Date__c'
        )
    ];

    Assert.isTrue(
      rows.isEmpty(),
      'Required fields take no field permissions, found ' + rows
    );
  }

  // Criterion 30
  @IsTest
  static void testUsersHaveMinimumAccessProfile() {
    User agent = createAgentInRole(SERVICE_AGENT);
    User reader = createReader();

    List<User> users = [
      SELECT Profile.Name
      FROM User
      WHERE Id IN (:agent.Id, :reader.Id)
    ];

    Assert.areEqual(2, users.size(), 'Both test users should exist');
    for (User user : users) {
      Assert.areEqual(
        TestDataFactory.MINIMUM_ACCESS_PROFILE,
        user.Profile.Name,
        'Test users should have the minimum-access profile'
      );
    }
  }
}
