/**
 * WC-2 rule 8 on file links (plan 4.3; decision record 0004): only someone who can edit a claim
 * adds or removes its photos, and files on other records are not affected. Links are inserted and
 * deleted in user mode inside System.runAs. Claims owned by the agent are created inside
 * System.runAs(agent), so the owner and the role hierarchy are real. Files are synthetic.
 * Since WC-3 a claim for a pump with no warranty on its failure date is rejected automatically, so
 * the setup pump, which every claim here is for, has a warranty 01/04/2024 to 31/03/2027 and its
 * claims stay Draft. The other pumps only carry files.
 */
@IsTest
private with sharing class ClaimFileRulesTest {
  private static final String SERVICE_HEAD = 'Service_Head';
  private static final String CLAIMS_MANAGER = 'Claims_Manager';
  private static final String SERVICE_AGENT = 'Service_Agent';
  private static final String AGENT_GROUP = 'Claims_Agent_Group';
  private static final String BASE_PERMISSION_SET = 'Claims_Base';
  private static final String REFUSAL = 'Only someone who can edit this claim can add or remove its photos.';
  private static final Date FAILURE_DATE = Date.newInstance(2026, 12, 2);
  private static final String SETUP_PUMP = 'WC Test Pump 1-1';

  // Personas are created in this order in setup; TestDataFactory numbers its users from 1.
  private static final Integer AGENT = 1;
  private static final Integer MANAGER = 2;
  private static final Integer HEAD = 3;
  private static final Integer READER = 4;

  @TestSetup
  static void setup() {
    User agent = TestDataFactory.createUser(SERVICE_AGENT, AGENT_GROUP, null);
    TestDataFactory.createUser(
      CLAIMS_MANAGER,
      null,
      new List<String>{ BASE_PERMISSION_SET }
    );
    TestDataFactory.createUser(
      SERVICE_HEAD,
      null,
      new List<String>{ BASE_PERMISSION_SET }
    );
    TestDataFactory.createUser(
      null,
      null,
      new List<String>{ BASE_PERMISSION_SET }
    );
    Asset pump = TestDataFactory.createPumpWithWarranty(
      Date.newInstance(2024, 4, 1),
      Date.newInstance(2027, 3, 31)
    );
    System.runAs(agent) {
      Claim__c claim = TestDataFactory.newClaim(pump.Id, FAILURE_DATE);
      insert claim;
      insert newFile('agent.jpg', claim.Id);
    }
  }

  // The user TestDataFactory created as number n in setup. Usernames start 'wc.test.<n>.'.
  private static User persona(Integer n) {
    String prefix = 'wc.test.' + n + '.%';
    return [
      SELECT Id
      FROM User
      WHERE Username LIKE :prefix AND FirstName = 'WC Test'
      ORDER BY CreatedDate DESC
      LIMIT 1
    ];
  }

  private static Claim__c setupClaim() {
    return [
      SELECT Id, Pump__c, Failure_Date__c, Status__c, OwnerId
      FROM Claim__c
      WHERE Pump__r.Name = :SETUP_PUMP
      LIMIT 1
    ];
  }

  private static ContentVersion newFile(String fileName, Id firstLocationId) {
    return new ContentVersion(
      Title = fileName,
      PathOnClient = fileName,
      VersionData = Blob.valueOf('synthetic test file ' + fileName),
      FirstPublishLocationId = firstLocationId
    );
  }

  // Uploads a file to the running user's own library and returns its document Id.
  private static Id uploadOwnFile(String fileName) {
    ContentVersion version = newFile(fileName, null);
    Database.insert(version, AccessLevel.USER_MODE);
    return [
      SELECT ContentDocumentId
      FROM ContentVersion
      WHERE Id = :version.Id
    ]
    .ContentDocumentId;
  }

  private static ContentDocumentLink newLink(Id documentId, Id entityId) {
    return new ContentDocumentLink(
      ContentDocumentId = documentId,
      LinkedEntityId = entityId,
      ShareType = 'V'
    );
  }

  private static List<ContentDocumentLink> claimLinks(Id claimId) {
    return [
      SELECT Id, ContentDocumentId
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :claimId
    ];
  }

  private static String firstError(List<Database.Error> errors) {
    return errors.isEmpty() ? null : errors[0].getMessage();
  }

  // Criterion 45
  @IsTest
  static void managerRefusedWithMessage() {
    User manager = persona(MANAGER);
    Claim__c claim = setupClaim();
    ContentDocumentLink agentLink = claimLinks(claim.Id)[0];
    Database.SaveResult added;
    Database.DeleteResult removed;

    Test.startTest();
    System.runAs(manager) {
      Id documentId = uploadOwnFile('manager.jpg');
      added = Database.insert(
        newLink(documentId, claim.Id),
        false,
        AccessLevel.USER_MODE
      );
      removed = Database.delete(
        new ContentDocumentLink(Id = agentLink.Id),
        false,
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    Assert.isFalse(added.isSuccess(), 'The manager should not add a file');
    Assert.areEqual(
      REFUSAL,
      firstError(added.getErrors()),
      'Adding should be refused with the spec message'
    );
    Assert.isFalse(removed.isSuccess(), 'The manager should not remove a file');
    Assert.areEqual(
      REFUSAL,
      firstError(removed.getErrors()),
      'Removing should be refused with the spec message'
    );
    List<ContentDocumentLink> links = claimLinks(claim.Id);
    Assert.areEqual(1, links.size(), 'Only the agent\'s file should be linked');
    Assert.areEqual(
      agentLink.Id,
      links[0].Id,
      'The agent\'s link should remain'
    );
  }

  // Criterion 47
  @IsTest
  static void serviceHeadCannotAddOrRemovePhotos() {
    User head = persona(HEAD);
    Claim__c claim = setupClaim();
    ContentDocumentLink agentLink = claimLinks(claim.Id)[0];
    Database.SaveResult uploaded;
    Database.SaveResult added;
    Database.DeleteResult removed;

    Test.startTest();
    System.runAs(head) {
      uploaded = Database.insert(
        newFile('head-upload.jpg', claim.Id),
        false,
        AccessLevel.USER_MODE
      );
      Id documentId = uploadOwnFile('head-link.jpg');
      added = Database.insert(
        newLink(documentId, claim.Id),
        false,
        AccessLevel.USER_MODE
      );
      removed = Database.delete(
        new ContentDocumentLink(Id = agentLink.Id),
        false,
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    Assert.isFalse(
      uploaded.isSuccess(),
      'The service head should not upload a file to the claim'
    );
    Assert.areEqual(
      REFUSAL,
      firstError(uploaded.getErrors()),
      'The upload should be refused with the spec message'
    );
    Assert.areEqual(
      REFUSAL,
      firstError(added.getErrors()),
      'Adding should be refused with the spec message'
    );
    Assert.areEqual(
      REFUSAL,
      firstError(removed.getErrors()),
      'Removing should be refused with the spec message'
    );
    List<ContentDocumentLink> links = claimLinks(claim.Id);
    Assert.areEqual(1, links.size(), 'Only the agent\'s file should be linked');
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM ContentVersion WHERE Title = 'head-upload.jpg'],
      'The refused upload should leave no file behind'
    );
  }

  // Criterion 47: several photos at once
  @IsTest
  static void managerUploadOfSeveralFilesRefused() {
    User manager = persona(MANAGER);
    Claim__c claim = setupClaim();
    List<ContentVersion> files = new List<ContentVersion>{
      newFile('manager-1.jpg', claim.Id),
      newFile('manager-2.jpg', claim.Id),
      newFile('manager-3.pdf', claim.Id)
    };
    String refusal;

    Test.startTest();
    System.runAs(manager) {
      try {
        Database.insert(files, AccessLevel.USER_MODE);
      } catch (DmlException e) {
        refusal = e.getDmlMessage(0);
      }
    }
    Test.stopTest();

    Assert.areEqual(
      REFUSAL,
      refusal,
      'The upload of several files should be refused with the spec message'
    );
    Assert.areEqual(
      0,
      [SELECT COUNT() FROM ContentDocument WHERE OwnerId = :manager.Id],
      'No file of the manager\'s should remain'
    );
    Assert.areEqual(
      1,
      claimLinks(claim.Id).size(),
      'Only the agent\'s file should be linked'
    );
  }

  // Criteria 47 and 48, bulk: 200 links in one insert, mixing claims and pumps
  @IsTest
  static void bulkLinksMixedClaimsAndOtherRecords() {
    User agent = persona(AGENT);
    User manager = persona(MANAGER);
    Asset pump = [SELECT Id FROM Asset WHERE Name = :SETUP_PUMP];
    List<Asset> otherPumps = TestDataFactory.createPumps(
      TestDataFactory.createAccounts(1),
      50
    );
    List<Claim__c> claims = new List<Claim__c>();
    for (Integer i = 0; i < 150; i++) {
      claims.add(TestDataFactory.newClaim(pump.Id, FAILURE_DATE));
    }
    System.runAs(agent) {
      TestDataFactory.createClaims(claims);
    }
    List<Database.SaveResult> results;

    Test.startTest();
    System.runAs(manager) {
      Id documentId = uploadOwnFile('manager-bulk.pdf');
      List<ContentDocumentLink> links = new List<ContentDocumentLink>();
      for (Claim__c claim : claims) {
        links.add(newLink(documentId, claim.Id));
      }
      for (Asset other : otherPumps) {
        links.add(newLink(documentId, other.Id));
      }
      results = Database.insert(links, false, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Integer claimRefusals = 0;
    Integer pumpSaves = 0;
    for (Integer i = 0; i < results.size(); i++) {
      Boolean isClaim = i < claims.size();
      if (isClaim && firstError(results[i].getErrors()) == REFUSAL) {
        claimRefusals++;
      }
      if (!isClaim && results[i].isSuccess()) {
        pumpSaves++;
      }
    }
    Assert.areEqual(
      150,
      claimRefusals,
      'Every claim link should be refused with the spec message'
    );
    Assert.areEqual(50, pumpSaves, 'Every pump link should be saved');
  }

  // Criterion 25, bulk: the owner links one file to 200 of their claims
  @IsTest
  static void agentLinksFileTo200OwnClaims() {
    User agent = persona(AGENT);
    Asset pump = [SELECT Id FROM Asset WHERE Name = :SETUP_PUMP];
    List<Claim__c> claims = new List<Claim__c>();
    for (Integer i = 0; i < 200; i++) {
      claims.add(TestDataFactory.newClaim(pump.Id, FAILURE_DATE));
    }
    System.runAs(agent) {
      TestDataFactory.createClaims(claims);
    }
    Id documentId;
    List<Database.SaveResult> results;

    Test.startTest();
    System.runAs(agent) {
      documentId = uploadOwnFile('agent-bulk.pdf');
      List<ContentDocumentLink> links = new List<ContentDocumentLink>();
      for (Claim__c claim : claims) {
        links.add(newLink(documentId, claim.Id));
      }
      results = Database.insert(links, false, AccessLevel.USER_MODE);
    }
    Test.stopTest();

    Integer saved = 0;
    for (Database.SaveResult result : results) {
      if (result.isSuccess()) {
        saved++;
      }
    }
    Assert.areEqual(
      200,
      saved,
      'Every link to the agent\'s claims should save'
    );
    Assert.areEqual(
      200,
      [
        SELECT COUNT()
        FROM ContentDocumentLink
        WHERE ContentDocumentId = :documentId AND LinkedEntityId IN :claims
      ],
      'The file should be linked to all 200 claims'
    );
  }

  // Criterion 44
  @IsTest
  static void agentUnlinksFileFromOwnClaim() {
    User agent = persona(AGENT);
    Claim__c claim = setupClaim();
    ContentDocumentLink agentLink = claimLinks(claim.Id)[0];
    Database.DeleteResult removed;

    Test.startTest();
    System.runAs(agent) {
      removed = Database.delete(
        new ContentDocumentLink(Id = agentLink.Id),
        false,
        AccessLevel.USER_MODE
      );
    }
    Test.stopTest();

    Assert.isTrue(
      removed.isSuccess(),
      'The agent should remove their file: ' + removed.getErrors()
    );
    Assert.areEqual(0, claimLinks(claim.Id).size(), 'No file should be linked');
    Claim__c after = setupClaim();
    Assert.areEqual(claim.Pump__c, after.Pump__c, 'Pump should be unchanged');
    Assert.areEqual(
      claim.Failure_Date__c,
      after.Failure_Date__c,
      'Failure date should be unchanged'
    );
    Assert.areEqual(
      claim.Status__c,
      after.Status__c,
      'Status should be unchanged'
    );
  }

  // Decision record 0004: administrators can edit every claim, so they pass
  @IsTest
  static void administratorAddsAndRemovesLinks() {
    Claim__c claim = setupClaim();
    Database.SaveResult added;
    Database.DeleteResult removed;

    Test.startTest();
    Id documentId = uploadOwnFile('admin.pdf');
    ContentDocumentLink link = newLink(documentId, claim.Id);
    added = Database.insert(link, false, AccessLevel.USER_MODE);
    removed = Database.delete(
      new ContentDocumentLink(Id = link.Id),
      false,
      AccessLevel.USER_MODE
    );
    Test.stopTest();

    Assert.isTrue(
      added.isSuccess(),
      'The administrator should add a file: ' + added.getErrors()
    );
    Assert.isTrue(
      removed.isSuccess(),
      'The administrator should remove the file: ' + removed.getErrors()
    );
    Assert.areEqual(
      1,
      claimLinks(claim.Id).size(),
      'Only the agent\'s file should remain linked'
    );
  }

  // Criterion 48: files on other records are not affected
  @IsTest
  static void filesOnOtherRecordsUnaffected() {
    Asset pump = [SELECT Id FROM Asset WHERE Name = :SETUP_PUMP];
    Map<String, User> users = new Map<String, User>{
      'reader' => persona(READER),
      'manager' => persona(MANAGER)
    };
    Map<String, String> outcomes = new Map<String, String>();

    Test.startTest();
    for (String name : users.keySet()) {
      System.runAs(users.get(name)) {
        Id documentId = uploadOwnFile(name + '-pump.jpg');
        ContentDocumentLink link = newLink(documentId, pump.Id);
        Database.SaveResult added = Database.insert(
          link,
          false,
          AccessLevel.USER_MODE
        );
        Database.DeleteResult removed = added.isSuccess()
          ? Database.delete(
              new ContentDocumentLink(Id = link.Id),
              false,
              AccessLevel.USER_MODE
            )
          : null;
        outcomes.put(
          name,
          'added: ' +
            added.isSuccess() +
            ' ' +
            added.getErrors() +
            '; removed: ' +
            (removed != null && removed.isSuccess())
        );
      }
    }
    Test.stopTest();

    for (String name : outcomes.keySet()) {
      Assert.areEqual(
        'added: true (); removed: true',
        outcomes.get(name),
        'The ' + name + ' should add and remove a file on a pump'
      );
    }
  }

  // Decision record 0004: empty input does nothing and runs no query
  @IsTest
  static void refuseWithoutEditAccessIgnoresEmptyInput() {
    Test.startTest();
    Integer before = Limits.getQueries();
    ClaimFileRules.refuseWithoutEditAccess(new List<ContentDocumentLink>());
    ClaimFileRules.refuseWithoutEditAccess(null);
    Integer used = Limits.getQueries() - before;
    Test.stopTest();

    Assert.areEqual(0, used, 'Empty input should run no query');
  }
}
