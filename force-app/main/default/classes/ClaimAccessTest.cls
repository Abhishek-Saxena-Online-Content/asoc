/**
 * WC-2 sharing, permissions and files on Claim__c (plan 4.3). Permission tests use user-mode DML
 * and SOQL inside System.runAs, because runAs alone does not enforce object or field permissions.
 * Claims owned by the agent are created inside System.runAs(agent), so the owner and the role
 * hierarchy are real. Test users, roles and assignments are test data and are rolled back.
 * Since WC-3 a claim for a pump with no warranty on its failure date is rejected automatically, so
 * these tests' pumps have a warranty, 01/04/2024 to 31/03/2027, and their claims stay Draft.
 */
@IsTest
private with sharing class ClaimAccessTest {
  private static final String SERVICE_HEAD = 'Service_Head';
  private static final String CLAIMS_MANAGER = 'Claims_Manager';
  private static final String SERVICE_AGENT = 'Service_Agent';
  private static final String AGENT_GROUP = 'Claims_Agent_Group';
  private static final String MANAGER_GROUP = 'Claims_Manager_Group';
  private static final String MANAGER_PERMISSION_SET = 'Claims_Manager';
  private static final String BASE_PERMISSION_SET = 'Claims_Base';
  private static final String AGENT_PERMISSION_SET = 'Claims_Agent';
  private static final String REASSIGN_PERMISSION_SET = 'Claims_Reassign';
  private static final String REASSIGN_PERMISSION = 'Reassign_Claims';
  private static final String OWNER_FIXED_MESSAGE = 'A claim stays with the agent who filed it.';
  private static final Date FAILURE_DATE = Date.newInstance(2026, 12, 2);

  private static User createAgent() {
    return TestDataFactory.createUser(SERVICE_AGENT, AGENT_GROUP, null);
  }

  // Claims_Base only, in a role above the agents, or with no role for the reader.
  private static User createBaseUser(String roleDeveloperName) {
    return TestDataFactory.createUser(
      roleDeveloperName,
      null,
      new List<String>{ BASE_PERMISSION_SET }
    );
  }

  // A pump with a warranty covering FAILURE_DATE, so its claims stay Draft (WC-3).
  private static Asset createPump() {
    return TestDataFactory.createPumpWithWarranty(
      Date.newInstance(2024, 4, 1),
      Date.newInstance(2027, 3, 31)
    );
  }

  private static Claim__c fileClaimAs(User agent, Id pumpId) {
    Claim__c claim = TestDataFactory.newClaim(pumpId, FAILURE_DATE);
    System.runAs(agent) {
      insert claim;
    }
    return claim;
  }

  private static Claim__c stored(Id claimId) {
    return [
      SELECT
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

  private static Integer visibleClaims(User user, Id claimId) {
    Integer found;
    System.runAs(user) {
      found = [SELECT Id FROM Claim__c WHERE Id = :claimId WITH USER_MODE]
        .size();
    }
    return found;
  }

  private static Id permissionSetId(String name) {
    return [
      SELECT Id
      FROM PermissionSet
      WHERE Name = :name AND NamespacePrefix = NULL AND IsOwnedByProfile = FALSE
    ]
    .Id;
  }

  // Object permission: user-mode DML without it throws a TypeException (WC-1).
  private static void assertObjectPermissionDenied(
    TypeException e,
    String operation
  ) {
    Assert.areEqual(
      'DML operation ' + operation + ' not allowed on Claim__c',
      e.getMessage(),
      'Expected the missing ' + operation + ' permission to stop the change'
    );
  }

  private static ContentVersion newPhoto(Id claimId, String fileName) {
    return new ContentVersion(
      Title = fileName,
      PathOnClient = fileName,
      VersionData = Blob.valueOf('synthetic test file ' + fileName),
      FirstPublishLocationId = claimId
    );
  }

  private static Integer linkCount(Id claimId) {
    return [
      SELECT COUNT()
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :claimId
    ];
  }

  // Criteria 32 to 34
  @IsTest
  static void sharingDefaults() {
    EntityDefinition claim = [
      SELECT InternalSharingModel, ExternalSharingModel
      FROM EntityDefinition
      WHERE QualifiedApiName = 'Claim__c'
    ];

    Assert.areEqual(
      'Private',
      claim.InternalSharingModel,
      'Internal sharing should be Private'
    );
    Assert.areEqual(
      'Private',
      claim.ExternalSharingModel,
      'External sharing should be Private'
    );
  }

  // Criteria 3 and 31
  @IsTest
  static void agentFilesClaimForPump() {
    User agent = createAgent();
    Asset pump = createPump();
    Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);

    Test.startTest();
    System.runAs(agent) {
      Database.insert(claim, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Claim__c result = stored(claim.Id);
    Assert.areEqual(agent.Id, result.OwnerId, 'The agent should own it');
    Assert.areEqual('Draft', result.Status__c, 'The claim should be Draft');
    Assert.areEqual(pump.Id, result.Pump__c, 'The pump should be as given');
  }

  // Criterion 31
  @IsTest
  static void agentEditsOwnDraftClaim() {
    User agent = createAgent();
    List<Asset> pumps = new List<Asset>{ createPump(), createPump() };
    Claim__c claim = fileClaimAs(agent, pumps[0].Id);
    Date newDate = Date.newInstance(2026, 11, 30);
    Claim__c change = new Claim__c(
      Id = claim.Id,
      Pump__c = pumps[1].Id,
      Failure_Date__c = newDate,
      Failure_Description__c = 'Seal leaking.',
      Claim_Amount__c = 1500
    );

    Test.startTest();
    System.runAs(agent) {
      Database.update(change, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Claim__c result = stored(claim.Id);
    Assert.areEqual(pumps[1].Id, result.Pump__c, 'Pump should change');
    Assert.areEqual(newDate, result.Failure_Date__c, 'Date should change');
    Assert.areEqual(
      'Seal leaking.',
      result.Failure_Description__c,
      'What Happened should change'
    );
    Assert.areEqual(1500, result.Claim_Amount__c, 'Amount should change');
  }

  // Criteria 21 and 30
  @IsTest
  static void agentCannotEditWarrantyOrStatus() {
    User agent = createAgent();
    Asset pump = createPump();
    Claim__c claim = fileClaimAs(agent, pump.Id);
    Id claimWarranty = stored(claim.Id).Warranty__c;
    // A later warranty for the same pump, after the first ends, so it doesn't overlap.
    Warranty__c warranty = TestDataFactory.createWarranties(
      new List<Warranty__c>{
        TestDataFactory.newWarranty(
          pump.Id,
          Date.newInstance(2027, 4, 1),
          Date.newInstance(2028, 3, 31)
        )
      }
    )[0];
    String warrantyError;
    String statusError;

    Test.startTest();
    System.runAs(agent) {
      // The exception type is recorded at first run (plan 4.3), so any exception counts as a refusal.
      try {
        Database.update(
          new Claim__c(Id = claim.Id, Warranty__c = warranty.Id),
          AccessLevel.USER_MODE
        );
      } catch (Exception e) {
        warrantyError = e.getTypeName() + ': ' + e.getMessage();
      }
      try {
        Database.update(
          new Claim__c(Id = claim.Id, Status__c = 'Submitted'),
          AccessLevel.USER_MODE
        );
      } catch (Exception e) {
        statusError = e.getTypeName() + ': ' + e.getMessage();
      }
    }
    Test.stopTest();

    Assert.isNotNull(warrantyError, 'An agent should not set the warranty');
    Assert.isNotNull(statusError, 'An agent should not set the status');
    Claim__c result = stored(claim.Id);
    Assert.isNotNull(
      claimWarranty,
      'Setup: the claim should have the 2024 warranty'
    );
    Assert.areEqual(
      claimWarranty,
      result.Warranty__c,
      'The warranty should be unchanged'
    );
    Assert.areEqual(
      'Draft',
      result.Status__c,
      'The status should be unchanged'
    );
  }

  // Criterion 32
  @IsTest
  static void otherAgentCannotSeeClaim() {
    User agent = createAgent();
    User otherAgent = createAgent();
    Claim__c claim = fileClaimAs(agent, createPump().Id);
    List<Claim__c> found;

    Test.startTest();
    System.runAs(otherAgent) {
      found = [SELECT Id FROM Claim__c WHERE Id = :claim.Id WITH USER_MODE];
      try {
        Database.update(
          new Claim__c(Id = claim.Id, Claim_Amount__c = 10),
          AccessLevel.USER_MODE
        );
        Assert.fail('Another agent should not change the claim');
      } catch (DmlException e) {
        Assert.areEqual(
          StatusCode.INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY,
          e.getDmlType(0),
          'Expected a record access denial, got: ' + e.getMessage()
        );
      }
    }
    Test.stopTest();

    Assert.isTrue(found.isEmpty(), 'Another agent should not see the claim');
    Assert.isNull(
      stored(claim.Id).Claim_Amount__c,
      'The amount should be unchanged'
    );
  }

  // Criterion 33: Grant Access Using Hierarchies on the new object
  @IsTest
  static void managerSeesTeamClaims() {
    User agent = createAgent();
    User manager = createBaseUser(CLAIMS_MANAGER);
    Claim__c claim = fileClaimAs(agent, createPump().Id);

    Test.startTest();
    Integer found = visibleClaims(manager, claim.Id);
    Test.stopTest();

    Assert.areEqual(1, found, 'The manager should see the agent\'s claim');
  }

  // Criterion 34
  @IsTest
  static void serviceHeadSeesAllClaims() {
    User agent = createAgent();
    User head = createBaseUser(SERVICE_HEAD);
    Claim__c claim = fileClaimAs(agent, createPump().Id);

    Test.startTest();
    Integer found = visibleClaims(head, claim.Id);
    Test.stopTest();

    Assert.areEqual(1, found, 'The service head should see the claim');
  }

  // Criterion 13
  @IsTest
  static void readerCannotCreateClaim() {
    User reader = createBaseUser(null);
    Claim__c claim = TestDataFactory.newClaim(createPump().Id, FAILURE_DATE);

    Test.startTest();
    System.runAs(reader) {
      try {
        Database.insert(claim, AccessLevel.USER_MODE);
        Assert.fail('A reader should not create a claim');
      } catch (TypeException e) {
        assertObjectPermissionDenied(e, 'INSERT');
      }
    }
    Test.stopTest();

    Assert.areEqual(0, [SELECT COUNT() FROM Claim__c], 'Nothing saved');
  }

  // Criterion 13; rule 10
  @IsTest
  static void managerCannotFileClaim() {
    User manager = createBaseUser(CLAIMS_MANAGER);
    Claim__c claim = TestDataFactory.newClaim(createPump().Id, FAILURE_DATE);

    Test.startTest();
    System.runAs(manager) {
      try {
        Database.insert(claim, AccessLevel.USER_MODE);
        Assert.fail('A claims manager should not file a claim');
      } catch (TypeException e) {
        assertObjectPermissionDenied(e, 'INSERT');
      }
    }
    Test.stopTest();

    Assert.areEqual(0, [SELECT COUNT() FROM Claim__c], 'Nothing saved');
  }

  // Criterion 35: everyone is refused; only those who can edit the claim see the message (P17)
  @IsTest
  static void noOneButReassignHoldersHandsOverClaim() {
    User agent = createAgent();
    User otherAgent = createAgent();
    User manager = createBaseUser(CLAIMS_MANAGER);
    User head = createBaseUser(SERVICE_HEAD);
    Claim__c claim = fileClaimAs(agent, createPump().Id);
    Claim__c handOver = new Claim__c(Id = claim.Id, OwnerId = otherAgent.Id);

    Test.startTest();
    System.runAs(agent) {
      try {
        Database.update(handOver, AccessLevel.USER_MODE);
        Assert.fail('The owner should not hand the claim over');
      } catch (DmlException e) {
        Assert.areEqual(
          StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,
          e.getDmlType(0),
          'Unexpected failure: ' + e.getMessage()
        );
        Assert.areEqual(
          OWNER_FIXED_MESSAGE,
          e.getDmlMessage(0),
          'The owner should see the spec message'
        );
      }
    }
    System.runAs(otherAgent) {
      try {
        Database.update(
          new Claim__c(Id = claim.Id, OwnerId = otherAgent.Id),
          AccessLevel.USER_MODE
        );
        Assert.fail('Another agent should not take the claim');
      } catch (DmlException e) {
        Assert.areEqual(
          StatusCode.INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY,
          e.getDmlType(0),
          'Expected a record access denial, got: ' + e.getMessage()
        );
      }
    }
    for (User reader : new List<User>{ manager, head }) {
      System.runAs(reader) {
        try {
          Database.update(handOver, AccessLevel.USER_MODE);
          Assert.fail('A manager or the service head should not hand it over');
        } catch (TypeException e) {
          assertObjectPermissionDenied(e, 'UPDATE');
        }
      }
    }
    Test.stopTest();

    Assert.areEqual(
      agent.Id,
      stored(claim.Id).OwnerId,
      'The owner should still be the agent who filed it'
    );
  }

  // Criterion 35: Claims_Reassign grants Reassign_Claims and nothing else
  @IsTest
  static void reassignPermissionSetGrantsOnlyTheCustomPermission() {
    Id reassignId = permissionSetId(REASSIGN_PERMISSION_SET);
    Id customPermissionId = [
      SELECT Id
      FROM CustomPermission
      WHERE DeveloperName = :REASSIGN_PERMISSION AND NamespacePrefix = NULL
    ]
    .Id;

    List<SetupEntityAccess> grants = [
      SELECT SetupEntityId, SetupEntityType
      FROM SetupEntityAccess
      WHERE ParentId = :reassignId
    ];
    Assert.areEqual(
      1,
      grants.size(),
      'Claims_Reassign should grant one setup entity, found ' + grants
    );
    Assert.areEqual(
      customPermissionId,
      grants[0].SetupEntityId,
      'Claims_Reassign should grant Reassign_Claims'
    );
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM ObjectPermissions WHERE ParentId = :reassignId],
      'Claims_Reassign should grant no object access'
    );
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM FieldPermissions WHERE ParentId = :reassignId],
      'Claims_Reassign should grant no field access'
    );
    Assert.areEqual(
      0,
      [
        SELECT COUNT()
        FROM PermissionSetTabSetting
        WHERE ParentId = :reassignId
      ],
      'Claims_Reassign should set no tab'
    );

    List<String> holders = new List<String>();
    for (SetupEntityAccess access : [
      SELECT Parent.Name
      FROM SetupEntityAccess
      WHERE
        SetupEntityId = :customPermissionId
        AND Parent.IsOwnedByProfile = FALSE
    ]) {
      holders.add(access.Parent.Name);
    }
    Assert.areEqual(
      new List<String>{ REASSIGN_PERMISSION_SET },
      holders,
      'Only Claims_Reassign should grant Reassign_Claims'
    );
  }

  // Criterion 36
  @IsTest
  static void noOneButAdministratorsDeletesClaims() {
    User agent = createAgent();
    User manager = createBaseUser(CLAIMS_MANAGER);
    User head = createBaseUser(SERVICE_HEAD);
    Claim__c claim = fileClaimAs(agent, createPump().Id);

    Test.startTest();
    for (User user : new List<User>{ agent, manager, head }) {
      System.runAs(user) {
        try {
          Database.delete(new Claim__c(Id = claim.Id), AccessLevel.USER_MODE);
          Assert.fail('Only administrators should delete claims');
        } catch (TypeException e) {
          assertObjectPermissionDenied(e, 'DELETE');
        }
      }
    }
    Test.stopTest();

    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Claim__c WHERE Id = :claim.Id],
      'The claim should still exist'
    );
    List<String> broadGrants = new List<String>();
    for (ObjectPermissions permissions : [
      SELECT Parent.Name
      FROM ObjectPermissions
      WHERE
        SobjectType = 'Claim__c'
        AND Parent.IsOwnedByProfile = FALSE
        AND (PermissionsDelete = TRUE
        OR PermissionsViewAllRecords = TRUE
        OR PermissionsModifyAllRecords = TRUE)
    ]) {
      broadGrants.add(permissions.Parent.Name);
    }
    Assert.isTrue(
      broadGrants.isEmpty(),
      'No permission set should grant Delete, View All or Modify All on Claim, found ' +
      broadGrants
    );
  }

  // Criteria 21, 30, 36 and 40
  @IsTest
  static void basePermissionsOnClaim() {
    Id baseId = permissionSetId(BASE_PERMISSION_SET);
    Id agentId = permissionSetId(AGENT_PERMISSION_SET);

    ObjectPermissions base = [
      SELECT
        PermissionsRead,
        PermissionsCreate,
        PermissionsEdit,
        PermissionsDelete,
        PermissionsViewAllRecords,
        PermissionsModifyAllRecords
      FROM ObjectPermissions
      WHERE ParentId = :baseId AND SobjectType = 'Claim__c'
    ];
    Assert.isTrue(base.PermissionsRead, 'Claims_Base should grant Read');
    Assert.isFalse(
      base.PermissionsCreate ||
        base.PermissionsEdit ||
        base.PermissionsDelete ||
        base.PermissionsViewAllRecords ||
        base.PermissionsModifyAllRecords,
      'Claims_Base should grant only Read on Claim'
    );

    ObjectPermissions agent = [
      SELECT
        PermissionsRead,
        PermissionsCreate,
        PermissionsEdit,
        PermissionsDelete,
        PermissionsViewAllRecords,
        PermissionsModifyAllRecords
      FROM ObjectPermissions
      WHERE ParentId = :agentId AND SobjectType = 'Claim__c'
    ];
    Assert.isTrue(
      agent.PermissionsCreate && agent.PermissionsRead && agent.PermissionsEdit,
      'Claims_Agent should grant Create, Read and Edit on Claim'
    );
    Assert.isFalse(
      agent.PermissionsDelete ||
        agent.PermissionsViewAllRecords ||
        agent.PermissionsModifyAllRecords,
      'Claims_Agent should not grant Delete, View All or Modify All on Claim'
    );

    Map<String, FieldPermissions> baseFields = new Map<String, FieldPermissions>();
    for (FieldPermissions field : [
      SELECT Field, PermissionsRead, PermissionsEdit
      FROM FieldPermissions
      WHERE ParentId = :baseId AND SobjectType = 'Claim__c'
    ]) {
      baseFields.put(field.Field, field);
    }
    Assert.areEqual(
      new Set<String>{
        'Claim__c.Warranty__c',
        'Claim__c.Status__c',
        'Claim__c.Failure_Description__c',
        'Claim__c.Claim_Amount__c',
        'Claim__c.Rejection_Reason__c',
        'Claim__c.Auto_Rejected__c'
      },
      baseFields.keySet(),
      'Claims_Base should hold the six non-required Claim fields'
    );
    for (FieldPermissions field : baseFields.values()) {
      Assert.isTrue(field.PermissionsRead, field.Field + ' should be readable');
      Assert.isFalse(
        field.PermissionsEdit,
        field.Field + ' should be read-only in Claims_Base'
      );
    }

    Map<String, FieldPermissions> agentFields = new Map<String, FieldPermissions>();
    for (FieldPermissions field : [
      SELECT Field, PermissionsEdit
      FROM FieldPermissions
      WHERE ParentId = :agentId AND SobjectType = 'Claim__c'
    ]) {
      agentFields.put(field.Field, field);
    }
    Assert.areEqual(
      new Set<String>{
        'Claim__c.Failure_Description__c',
        'Claim__c.Claim_Amount__c'
      },
      agentFields.keySet(),
      'Claims_Agent should hold only What Happened and Claim Amount'
    );
    for (FieldPermissions field : agentFields.values()) {
      Assert.isTrue(field.PermissionsEdit, field.Field + ' should be editable');
    }

    Assert.areEqual(
      0,
      [
        SELECT COUNT()
        FROM FieldPermissions
        WHERE
          SobjectType = 'Claim__c'
          AND Field IN ('Claim__c.Pump__c', 'Claim__c.Failure_Date__c')
      ],
      'Required fields take no field permissions'
    );

    List<PermissionSetTabSetting> tabs = [
      SELECT Visibility
      FROM PermissionSetTabSetting
      WHERE ParentId = :baseId AND Name = 'Claim__c'
    ];
    Assert.areEqual(1, tabs.size(), 'Claims_Base should set the Claims tab');
    Assert.areEqual(
      'DefaultOn',
      tabs[0].Visibility,
      'The Claims tab should be Visible'
    );
  }

  // Criterion 37
  @IsTest
  static void agentReadsClaimWarranty() {
    User agent = createAgent();
    Asset pump = createPump();
    Warranty__c warranty = [
      SELECT Id
      FROM Warranty__c
      WHERE Pump__c = :pump.Id
    ];
    // Set directly by the administrator, so the test doesn't need the Flow; the Flow would pick
    // the same warranty. Agents can't set Warranty (criterion 21), so the claim is created with
    // the agent as owner; Owner_Fixed doesn't fire on create.
    Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
    claim.Warranty__c = warranty.Id;
    claim.OwnerId = agent.Id;
    insert claim;
    List<Claim__c> found;

    Test.startTest();
    System.runAs(agent) {
      found = [
        SELECT Warranty__r.Name
        FROM Claim__c
        WHERE Id = :claim.Id
        WITH USER_MODE
      ];
    }
    Test.stopTest();

    Assert.areEqual(1, found.size(), 'The agent should see their claim');
    Assert.isNotNull(
      found[0].Warranty__r?.Name,
      'The agent should read the claim\'s warranty'
    );
  }

  // Criteria 25 and 26
  @IsTest
  static void agentAddsPhotosOfAnyType() {
    User agent = createAgent();
    Claim__c claim = fileClaimAs(agent, createPump().Id);

    Test.startTest();
    System.runAs(agent) {
      Database.insert(
        new List<ContentVersion>{
          newPhoto(claim.Id, 'pump.jpg'),
          newPhoto(claim.Id, 'report.pdf')
        },
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    Assert.areEqual(
      2,
      linkCount(claim.Id),
      'Both files should be linked to the claim'
    );
  }

  private static Claim__c claimWithAgentPhoto(User agent) {
    Claim__c claim = fileClaimAs(agent, createPump().Id);
    System.runAs(agent) {
      insert newPhoto(claim.Id, 'pump.jpg');
    }
    return claim;
  }

  private static Id documentOf(Id claimId) {
    return [
      SELECT ContentDocumentId
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :claimId
    ]
    .ContentDocumentId;
  }

  // Criteria 28 and 33
  @IsTest
  static void photosFollowClaimVisibility() {
    User agent = createAgent();
    User otherAgent = createAgent();
    User manager = createBaseUser(CLAIMS_MANAGER);
    User head = createBaseUser(SERVICE_HEAD);
    Claim__c claim = claimWithAgentPhoto(agent);
    Id documentId = documentOf(claim.Id);
    Map<String, Integer> linksSeen = new Map<String, Integer>();
    Integer versionsSeenByOther;

    Test.startTest();
    Map<String, User> users = new Map<String, User>{
      'manager' => manager,
      'service head' => head,
      'other agent' => otherAgent
    };
    for (String name : users.keySet()) {
      System.runAs(users.get(name)) {
        linksSeen.put(
          name,
          [
              SELECT Id
              FROM ContentDocumentLink
              WHERE LinkedEntityId = :claim.Id
              WITH USER_MODE
            ]
            .size()
        );
        if (name == 'other agent') {
          versionsSeenByOther = [
              SELECT Id
              FROM ContentVersion
              WHERE ContentDocumentId = :documentId
              WITH USER_MODE
            ]
            .size();
        }
      }
    }
    Test.stopTest();

    Assert.areEqual(1, linksSeen.get('manager'), 'The manager sees the file');
    Assert.areEqual(
      1,
      linksSeen.get('service head'),
      'The service head sees the file'
    );
    Assert.areEqual(
      0,
      linksSeen.get('other agent'),
      'Another agent should not see the file'
    );
    Assert.areEqual(
      0,
      versionsSeenByOther,
      'Another agent should not read the file'
    );
  }

  // Criterion 44
  @IsTest
  static void agentRemovesOwnPhoto() {
    User agent = createAgent();
    Claim__c claim = claimWithAgentPhoto(agent);
    Claim__c before = stored(claim.Id);
    Id documentId = documentOf(claim.Id);

    Test.startTest();
    System.runAs(agent) {
      Database.delete(
        new ContentDocument(Id = documentId),
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    Assert.areEqual(0, linkCount(claim.Id), 'The file should be gone');
    Assert.areEqual(
      before,
      stored(claim.Id),
      'The claim should otherwise be unchanged'
    );
  }

  // Criterion 45 (plan 3.7): a pass is required before deploy
  @IsTest
  static void managerCannotAddOrRemovePhotos() {
    User agent = createAgent();
    User manager = createBaseUser(CLAIMS_MANAGER);
    Claim__c claim = claimWithAgentPhoto(agent);
    Id documentId = documentOf(claim.Id);
    Id linkId = [
      SELECT Id
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :claim.Id
    ]
    .Id;
    String addError;
    String removeError;
    String unlinkError;

    Test.startTest();
    System.runAs(manager) {
      // Any exception counts as a refusal; the type is recorded at first run.
      try {
        Database.insert(
          newPhoto(claim.Id, 'manager.jpg'),
          AccessLevel.USER_MODE
        );
      } catch (Exception e) {
        addError = e.getTypeName() + ': ' + e.getMessage();
      }
      try {
        Database.delete(
          new ContentDocument(Id = documentId),
          AccessLevel.USER_MODE
        );
      } catch (Exception e) {
        removeError = e.getTypeName() + ': ' + e.getMessage();
      }
      try {
        Database.delete(
          new ContentDocumentLink(Id = linkId),
          AccessLevel.USER_MODE
        );
      } catch (Exception e) {
        unlinkError = e.getTypeName() + ': ' + e.getMessage();
      }
    }
    Test.stopTest();

    // Every outcome is collected before asserting, so one failure doesn't hide the others.
    Integer links = linkCount(claim.Id);
    Integer documents = [
      SELECT COUNT()
      FROM ContentDocument
      WHERE Id = :documentId
    ];
    String outcome =
      'add refused: ' +
      (addError != null) +
      '; delete refused: ' +
      (removeError != null) +
      '; unlink refused: ' +
      (unlinkError != null) +
      '; links on the claim: ' +
      links +
      '; agent\'s file exists: ' +
      (documents == 1);
    Assert.isTrue(
      addError != null &&
        removeError != null &&
        unlinkError != null &&
        links == 1 &&
        documents == 1,
      'The manager should not add, delete or unlink a file. Outcome: ' + outcome
    );
  }

  // F1 (plan 4.3, row 24): every persona can open the Lightning app, and only Claims_Base grants it
  @IsTest
  static void everyPersonaGetsLightningExperience() {
    Map<String, User> personas = new Map<String, User>{
      'agent' => createAgent(),
      'manager' => TestDataFactory.createUser(
        CLAIMS_MANAGER,
        MANAGER_GROUP,
        null
      ),
      'service head' => createBaseUser(SERVICE_HEAD),
      'reader' => createBaseUser(null)
    };

    Test.startTest();
    Map<Id, Integer> grantsByUser = new Map<Id, Integer>();
    for (AggregateResult row : [
      SELECT AssigneeId, COUNT(Id) grants
      FROM PermissionSetAssignment
      WHERE
        AssigneeId IN :personas.values()
        AND PermissionSet.PermissionsLightningExperienceUser = TRUE
      GROUP BY AssigneeId
    ]) {
      grantsByUser.put((Id) row.get('AssigneeId'), (Integer) row.get('grants'));
    }
    Map<String, Boolean> lightningBySet = new Map<String, Boolean>();
    for (PermissionSet permissionSet : [
      SELECT Name, PermissionsLightningExperienceUser
      FROM PermissionSet
      WHERE
        Name IN :new List<String>{
          BASE_PERMISSION_SET,
          AGENT_PERMISSION_SET,
          REASSIGN_PERMISSION_SET,
          MANAGER_PERMISSION_SET
        }
        AND NamespacePrefix = NULL
        AND IsOwnedByProfile = FALSE
    ]) {
      lightningBySet.put(
        permissionSet.Name,
        permissionSet.PermissionsLightningExperienceUser
      );
    }
    Test.stopTest();

    for (String persona : personas.keySet()) {
      Assert.isTrue(
        grantsByUser.containsKey(personas.get(persona).Id),
        'The ' + persona + ' should hold Lightning Experience User'
      );
    }
    Assert.isTrue(
      lightningBySet.get(BASE_PERMISSION_SET),
      'Claims_Base should grant Lightning Experience User'
    );
    Assert.isFalse(
      lightningBySet.get(AGENT_PERMISSION_SET),
      'Claims_Agent should not grant Lightning Experience User: Claims_Base owns app access'
    );
    Assert.isFalse(
      lightningBySet.get(REASSIGN_PERMISSION_SET),
      'Claims_Reassign should not grant Lightning Experience User'
    );
    Assert.isFalse(
      lightningBySet.get(MANAGER_PERMISSION_SET),
      'Claims_Manager should not grant Lightning Experience User: Claims_Base owns app access'
    );
  }
}
