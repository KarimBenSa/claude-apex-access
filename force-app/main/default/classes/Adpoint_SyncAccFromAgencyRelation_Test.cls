@isTest
private class Adpoint_SyncAccFromAgencyRelation_Test {

	static Integer adpIdIterator = 99999;

	static Account objAcctClient = AdPoint_Test_Helper.CreateAccount('test acct 1');
	static Account objAcctAgency = AdPoint_Test_Helper.CreateAccount('test acct 2');

	static void generateMapping() {
		insert new List<AdPoint_Field_Mapping__c>{
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'SF_Account_id__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Id',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apAccountName__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Name',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(// required for functionality
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apCustomerIsAgency__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'AdPoint_is_Agency__c',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(// required for functionality
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apAdpoint_Sync_Relationship__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Adpoint_Sync_Relationship__c',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apID__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'AdPoint_id__c',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(// required for functionality
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apActive__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Validated_Account__c',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'AdPoint_Stage_Account_Relationship__c',		
				AdPoint_Stage_Object_Field__c = 'Account_From_sfdc__c',
				SalesForce_Object__c = 'Client_Agency_Relationship__c',
				SalesForce_Object_Field__c = 'Client__c',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'AdPoint_Stage_Account_Relationship__c',		
				AdPoint_Stage_Object_Field__c = 'Account_To_sfdc__c',
				SalesForce_Object__c = 'Client_Agency_Relationship__c',
				SalesForce_Object_Field__c = 'Agency__c',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'AdPoint_Stage_Account_Relationship__c',		
				AdPoint_Stage_Object_Field__c = 'Type__c',
				SalesForce_Object__c = 'Client_Agency_Relationship__c',
				SalesForce_Object_Field__c = 'Self_Service_Relationships__c',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'AdPoint_Stage_Account_Relationship__c',		
				AdPoint_Stage_Object_Field__c = 'Description__c',
				SalesForce_Object__c = 'Client_Agency_Relationship__c',
				SalesForce_Object_Field__c = 'Description__c',
				Direction__c = 'Outbound'
			)
		};
	}

	private static  Client_Agency_Relationship__c CreateAccountsRelationship(Id clientId, Id agencyId, String typeOfRealtion) {
		return new Client_Agency_Relationship__c (
			Client__c = clientId,
			Agency__c = agencyId,
			Self_Service_Relationships__c = typeOfRealtion,
			Relationship_Status__c = 'Active',
			Agency_Role__c = 'Creative'
		);
	}

	static testMethod void positiveInsert() {
		
		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		generateMapping();

		String selfService = 'Invoicing Agency';
			
		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Agency' for 'SweetDeal Buyer'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency};
		system.debug(loggingLevel.ERROR, listAccts);
		insert listAccts;

		Test.startTest();

			//create Agency Relation
			insert CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);
			//realted Accounts snapshot for asserst
			Map<Id, Account> mapAccountsById = new Map<Id, Account>([SELECT Adpoint_Sync_Relationship__c, AdPoint_Sync_Due__c, Validated_Account__c, AdPoint_Never_Sync__c FROM Account WHERE Id IN :listAccts]);
			
			//inicialize synchronisation
			AdpointIntegrationServices.OutboundSyncBatch osb;
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if Account was populated corectly
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Client Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Client Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).Validated_Account__c, 'Wrong value in Validated_Account__c of Client Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctClient.Id).AdPoint_Never_Sync__c, 'Wrong value in AdPoint_Never_Sync__c of Agency Account.');
		
		system.assertEquals(true, mapAccountsById.get(objAcctAgency.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Agency Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctAgency.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Agency Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctAgency.Id).Validated_Account__c, 'Wrong value in Validated_Account__c of Agency Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctAgency.Id).AdPoint_Never_Sync__c, 'Wrong value in AdPoint_Never_Sync__c of Agency Account.');

		//Assert if Realted Agency was created
		system.assertEquals(1, [SELECT count() FROM Client_Agency_Relationship__c WHERE Client__c = :objAcctClient.Id AND Agency__c = :objAcctAgency.Id AND Self_Service_Relationships__c = :selfService AND Relationship_Status__c = 'Active'], 'Realted Agencies was not created');

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(2, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c objstageAcct : osb.StagedAccounts) {
			mapStageAccountsById.put(objstageAcct.SF_Account_Id__c, objstageAcct);
		}

		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert AdPoint_Stage_Account_Relationship__c options
		AdPoint_Stage_Account_Relationship__c objStageAccountRelation = [SELECT Account_From_sfdc__c, Account_To_sfdc__c, Type__c
																		 FROM AdPoint_Stage_Account_Relationship__c 
																		 WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id][0];
		system.assertEquals(objAcctClient.Id, objStageAccountRelation.Account_From_sfdc__c, 'Wrong Client Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(objAcctAgency.Id, objStageAccountRelation.Account_To_sfdc__c, 'Wrong Agency Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(selfService, objStageAccountRelation.Type__c, 'Wrong value in Type__c of AdPoint_Stage_Account_Relationship__c.');
	}

	static testMethod void positiveInsertWithoutAdpointId() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		generateMapping();

		String selfService = 'Invoicing Agency';
			
		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Agency' for 'SweetDeal Buyer'

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency};
		insert listAccts;

		Test.startTest();

			//create Agency Relation
			insert CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);

						//inicialize synchronisation
			AdpointIntegrationServices.OutboundSyncBatch osb;
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if Realted Agency was created
		system.assertEquals(1, [SELECT count() FROM Client_Agency_Relationship__c WHERE Client__c = :objAcctClient.Id AND Agency__c = :objAcctAgency.Id AND Self_Service_Relationships__c = :selfService AND Relationship_Status__c = 'Active'], 'Realted Agencies was not created');

		system.assertEquals(0,[SELECT count() FROM AdPoint_Stage_Account_Relationship__c WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id]);

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(2, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');

		//Assert if Account was populated corectly
		Map<Id, Account> mapAccountsById = new Map<Id, Account>([SELECT Adpoint_Sync_Relationship__c, AdPoint_Sync_Due__c, Validated_Account__c, AdPoint_Never_Sync__c FROM Account WHERE Id IN :listAccts]);

		system.assertEquals(false, mapAccountsById.get(objAcctAgency.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Agency Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctAgency.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Agency Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctAgency.Id).Validated_Account__c, 'Wrong value in Validated_Account__c of Agency Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctAgency.Id).AdPoint_Never_Sync__c, 'Wrong value in AdPoint_Never_Sync__c of Agency Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Client Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Client Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).Validated_Account__c, 'Wrong value in Validated_Account__c of Client Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctClient.Id).AdPoint_Never_Sync__c, 'Wrong value in AdPoint_Never_Sync__c of Client Account.');
	}

	static testMethod void positiveInsertMix() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		generateMapping();

		String selfService = 'Invoicing Agency';
			
		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Agency' for 'SweetDeal Buyer'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctProspectiveClient = AdPoint_Test_Helper.CreateAccount('test acct prospective client');
		objAcctProspectiveClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Client' for 'Business Account'
		objAcctProspectiveClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctProspectiveAgency = AdPoint_Test_Helper.CreateAccount('test acct prospective agency');
		objAcctProspectiveAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Agency' for 'SweetDeal Buyer'
		objAcctProspectiveAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctOther = AdPoint_Test_Helper.CreateAccount('test acct other');
		objAcctOther.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Other' for 'Child Accounts'
		objAcctOther.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency,objAcctProspectiveClient,objAcctProspectiveAgency,objAcctOther};
		insert listAccts;

		Test.startTest();

			//create Agency Relation
			List<Client_Agency_Relationship__c> listAgencyRealtions = new List<Client_Agency_Relationship__c>{
				CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, 'Invoicing Agency'),
				CreateAccountsRelationship(objAcctClient.Id, objAcctProspectiveAgency.Id, 'Client'),
				CreateAccountsRelationship(objAcctClient.Id, objAcctOther.Id, 'Other'),
				CreateAccountsRelationship(objAcctOther.Id, objAcctAgency.Id, 'Invoicing Agency'),
				CreateAccountsRelationship(objAcctOther.Id, objAcctProspectiveAgency.Id, 'Client'),
				CreateAccountsRelationship(objAcctProspectiveClient.Id, objAcctAgency.Id, 'Invoicing Agency'),
				CreateAccountsRelationship(objAcctProspectiveClient.Id, objAcctProspectiveAgency.Id, 'Client'),
				CreateAccountsRelationship(objAcctProspectiveClient.Id, objAcctOther.Id, 'Other')
			};
			listAgencyRealtions[0].Relationship_Status__c = 'Inactive';
			insert listAgencyRealtions;

			//prepared Self_Service_Relationships__c for assert
			Map<String, String> mapTypeByAccountsId = new Map<String, String>();
			for (Client_Agency_Relationship__c tmp : listAgencyRealtions) {
				mapTypeByAccountsId.put(String.valueOf(tmp.Client__c)+String.valueOf(tmp.Agency__c), tmp.Self_Service_Relationships__c);
			}
			//realted Accounts snapshot for asserst
			Map<Id, Account> mapAccountsById = new Map<Id, Account>([SELECT Adpoint_Sync_Relationship__c, AdPoint_Sync_Due__c FROM Account WHERE Id IN :listAccts]);
			
			//inicialize synchronisation
			AdpointIntegrationServices.OutboundSyncBatch osb;
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if Account was populated corectly
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Client Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Client Account.');
		
		system.assertEquals(true, mapAccountsById.get(objAcctOther.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Agency Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctOther.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Agency Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClient.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Agency Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClient.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Agency Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveAgency.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Agency Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctProspectiveAgency.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Agency Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctAgency.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c of Agency Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctAgency.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c of Agency Account.');


		//Assert if Realted Agency was created
		system.assertEquals(listAgencyRealtions.size(), [SELECT count() FROM Client_Agency_Relationship__c WHERE Client__c IN :listAccts AND Agency__c IN :listAccts AND Self_Service_Relationships__c != null], 'Realted Agencies was not created');

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(5, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c tmp : osb.StagedAccounts) {
			mapStageAccountsById.put(tmp.SF_Account_Id__c, tmp);
		}

		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		system.assertEquals(true, mapStageAccountsById.get(objAcctOther.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctOther.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		system.assertEquals(true, mapStageAccountsById.get(objAcctProspectiveClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctProspectiveClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		system.assertEquals(false, mapStageAccountsById.get(objAcctProspectiveAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctProspectiveAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert AdPoint_Stage_Account_Relationship__c options
		List<AdPoint_Stage_Account_Relationship__c> listStageAccountRelation = [SELECT Account_From_sfdc__c, Account_To_sfdc__c, Type__c
																		 FROM AdPoint_Stage_Account_Relationship__c 
																		 WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id];
		Map<String, String> mapTrueByStageRelationsAccountsId = new Map<String, String>();
		for (AdPoint_Stage_Account_Relationship__c tmp : listStageAccountRelation) {
			mapTrueByStageRelationsAccountsId.put(String.valueOf(tmp.Account_From_sfdc__c)+String.valueOf(tmp.Account_To_sfdc__c), tmp.Type__c);
		}

		system.assertEquals(listAgencyRealtions.size()-1, mapTrueByStageRelationsAccountsId.size(), 'Wrong number of created Staged Account Relationship');

		String tmpKey;
		for (Integer i = 1; i < listAgencyRealtions.size(); i++) {
			tmpKey = String.valueOf(listAgencyRealtions[i].Client__c)+String.valueOf(listAgencyRealtions[i].Agency__c);
			system.assertEquals(mapTypeByAccountsId.get(tmpKey), mapTrueByStageRelationsAccountsId.get(tmpKey), 'Wrong value in Type__c of AdPoint_Stage_Account_Relationship__c or AdPoint_Stage_Account_Relationship__c for Client_Agency_Relationship__c not exist.');
		}
	}
	
	static testMethod void positiveUpdateSelfService() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		AdpointIntegrationServices.OutboundSyncBatch osb;

		generateMapping();

		String selfService = 'Agency';

		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Agency' for 'SweetDeal Buyer'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency};
		insert listAccts;

		Client_Agency_Relationship__c objAcctsRelation = CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);
		insert objAcctsRelation;

		//inicialize synchronisation
		system.runAs(syncUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		Test.startTest();

			selfService = 'Other';
			objAcctsRelation.Self_Service_Relationships__c = selfService;
			objAcctsRelation.Description__c = 'test decription'; 
			update objAcctsRelation;
			
			//inicialize synchronisation
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(2, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c objstageAcct : osb.StagedAccounts) {
			mapStageAccountsById.put(objstageAcct.SF_Account_Id__c, objstageAcct);
		}

		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert AdPoint_Stage_Account_Relationship__c options
		AdPoint_Stage_Account_Relationship__c objStageAccountRelation = [SELECT Account_From_sfdc__c, Account_To_sfdc__c, Type__c, Description__c
																		 FROM AdPoint_Stage_Account_Relationship__c 
																		 WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id][0];
		system.assertEquals(objAcctsRelation.Description__c, objStageAccountRelation.Description__c, 'Wrong Decription in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(objAcctClient.Id, objStageAccountRelation.Account_From_sfdc__c, 'Wrong Client Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(objAcctAgency.Id, objStageAccountRelation.Account_To_sfdc__c, 'Wrong Agency Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(selfService, objStageAccountRelation.Type__c, 'Wrong value in Type__c of AdPoint_Stage_Account_Relationship__c.');

	}

	static testMethod void positiveUpdateAgency() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		AdpointIntegrationServices.OutboundSyncBatch osb;

		generateMapping();

		String selfService = 'Invoicing Agency';

		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Agency' for 'SweetDeal Buyer'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctAgencyToUpdate = AdPoint_Test_Helper.CreateAccount('test acct agency to update');
		objAcctAgencyToUpdate.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Agency' for 'Business Account'
		objAcctAgencyToUpdate.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency,objAcctAgencyToUpdate};
		insert listAccts;

		Client_Agency_Relationship__c objAcctsRelation = CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);
		insert objAcctsRelation;

		//inicialize synchronisation
		system.runAs(syncUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		Test.startTest();

			objAcctsRelation.Agency__c = objAcctAgencyToUpdate.Id;
			update objAcctsRelation;
			
			//inicialize synchronisation
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(3, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c objstageAcct : osb.StagedAccounts) {
			mapStageAccountsById.put(objstageAcct.SF_Account_Id__c, objstageAcct);
		}

		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgencyToUpdate.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgencyToUpdate.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert AdPoint_Stage_Account_Relationship__c options
		AdPoint_Stage_Account_Relationship__c objStageAccountRelation = [SELECT Account_From_sfdc__c, Account_To_sfdc__c, Type__c, AdPoint_Integration_Batch__c
																		 FROM AdPoint_Stage_Account_Relationship__c 
																		 WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id][0];
		system.assertEquals(objAcctClient.Id, objStageAccountRelation.Account_From_sfdc__c, 'Wrong Client Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(objAcctAgencyToUpdate.Id, objStageAccountRelation.Account_To_sfdc__c, 'Wrong Agency Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(selfService, objStageAccountRelation.Type__c, 'Wrong value in Type__c of AdPoint_Stage_Account_Relationship__c.');

	}

	static testMethod void positiveUpdateClient() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		AdpointIntegrationServices.OutboundSyncBatch osb;

		generateMapping();

		String selfService = 'Invoicing Agency';

		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Agency' for 'SweetDeal Buyer'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctClientToUpdate = AdPoint_Test_Helper.CreateAccount('test acct client to update');
		objAcctClientToUpdate.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctClientToUpdate.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency,objAcctClientToUpdate};
		insert listAccts;

		Client_Agency_Relationship__c objAcctsRelation = CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);
		insert objAcctsRelation;

		//inicialize synchronisation
		system.runAs(syncUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		Test.startTest();

			objAcctsRelation.Client__c = objAcctClientToUpdate.Id;
			update objAcctsRelation;
			
			//inicialize synchronisation
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(3, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c objstageAcct : osb.StagedAccounts) {
			mapStageAccountsById.put(objstageAcct.SF_Account_Id__c, objstageAcct);
		}

		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert Agency Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClientToUpdate.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClientToUpdate.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		//Assert AdPoint_Stage_Account_Relationship__c options
		AdPoint_Stage_Account_Relationship__c objStageAccountRelation = [SELECT Account_From_sfdc__c, Account_To_sfdc__c, Type__c, AdPoint_Integration_Batch__c
																		 FROM AdPoint_Stage_Account_Relationship__c 
																		 WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id][0];
		system.assertEquals(objAcctClientToUpdate.Id, objStageAccountRelation.Account_From_sfdc__c, 'Wrong Client Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(objAcctAgency.Id, objStageAccountRelation.Account_To_sfdc__c, 'Wrong Agency Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(selfService, objStageAccountRelation.Type__c, 'Wrong value in Type__c of AdPoint_Stage_Account_Relationship__c.');

	}

	static testMethod void positiveUpdateOthers() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		AdpointIntegrationServices.OutboundSyncBatch osb;

		generateMapping();

		String selfService = 'Invoicing Agency';

		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Agency' for 'SweetDeal Buyer'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctClientOtherToUpdate = AdPoint_Test_Helper.CreateAccount('test acct client to update');
		objAcctClientOtherToUpdate.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctClientOtherToUpdate.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctAgencyOtherToUpdate = AdPoint_Test_Helper.CreateAccount('test acct agency to update');
		objAcctAgencyOtherToUpdate.Agency__c = true;
		objAcctAgencyOtherToUpdate.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctAgencyOtherToUpdate.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency,objAcctClientOtherToUpdate,objAcctAgencyOtherToUpdate};
		insert listAccts;

		Client_Agency_Relationship__c objAcctsRelation = CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);
		insert objAcctsRelation;

		//inicialize synchronisation
		system.runAs(syncUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		Test.startTest();

			objAcctsRelation.Client__c = objAcctClientOtherToUpdate.Id;
			objAcctsRelation.Agency__c = objAcctAgencyOtherToUpdate.Id;
			update objAcctsRelation;
			
			//inicialize synchronisation
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(4, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c objstageAcct : osb.StagedAccounts) {
			mapStageAccountsById.put(objstageAcct.SF_Account_Id__c, objstageAcct);
		}

		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClientOtherToUpdate.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClientOtherToUpdate.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgencyOtherToUpdate.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(true, mapStageAccountsById.get(objAcctAgencyOtherToUpdate.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		//Assert AdPoint_Stage_Account_Relationship__c options
		AdPoint_Stage_Account_Relationship__c objStageAccountRelation = [SELECT Account_From_sfdc__c, Account_To_sfdc__c, Type__c, AdPoint_Integration_Batch__c
																		 FROM AdPoint_Stage_Account_Relationship__c 
																		 WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id][0];
		system.assertEquals(objAcctClientOtherToUpdate.Id, objStageAccountRelation.Account_From_sfdc__c, 'Wrong Client Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(objAcctAgencyOtherToUpdate.Id, objStageAccountRelation.Account_To_sfdc__c, 'Wrong Agency Account in AdPoint_Stage_Account_Relationship__c.');
		system.assertEquals(selfService, objStageAccountRelation.Type__c, 'Wrong value in Type__c of AdPoint_Stage_Account_Relationship__c.');

	}

	static testMethod void positiveUpdateMix() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		AdpointIntegrationServices.OutboundSyncBatch osb;

		generateMapping();

		String selfService = 'Invoicing Agency';
		String description = 'test';
		
		Id acctRecordTypeProspectiveClient = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Client' for 'Business Account'
		Id acctRecordTypeProspectiveAgency = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Agency' for 'SweetDeal Buyer'
		Id acctRecordTypeOther = AdPoint_Settings.OtherAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Other' for 'Child Accounts'

		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Agency' for 'SweetDeal Buyer'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctProspectiveClient = AdPoint_Test_Helper.CreateAccount('test acct prospective client');
		objAcctProspectiveClient.RecordTypeId = acctRecordTypeProspectiveClient;
		objAcctProspectiveClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctProspectiveClient1 = AdPoint_Test_Helper.CreateAccount('test acct prospective client');
		objAcctProspectiveClient1.RecordTypeId = acctRecordTypeProspectiveClient;
		objAcctProspectiveClient1.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctProspectiveClientToUpdate = AdPoint_Test_Helper.CreateAccount('test acct prospective update client');
		objAcctProspectiveClientToUpdate.RecordTypeId = acctRecordTypeProspectiveClient;
		objAcctProspectiveClientToUpdate.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctProspectiveAgency = AdPoint_Test_Helper.CreateAccount('test acct prospective agency');
		objAcctProspectiveAgency.RecordTypeId = acctRecordTypeProspectiveAgency;
		objAcctProspectiveAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctProspectiveAgencyToUpdate = AdPoint_Test_Helper.CreateAccount('test acct prospective update agency');
		objAcctProspectiveAgencyToUpdate.RecordTypeId = acctRecordTypeProspectiveAgency;
		objAcctProspectiveAgencyToUpdate.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctOther = AdPoint_Test_Helper.CreateAccount('test acct other');
		objAcctOther.RecordTypeId = acctRecordTypeOther;
		objAcctOther.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctOther1 = AdPoint_Test_Helper.CreateAccount('test acct other');
		objAcctOther1.RecordTypeId = acctRecordTypeOther;
		objAcctOther1.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		Account objAcctOther2 = AdPoint_Test_Helper.CreateAccount('test acct other');
		objAcctOther2.RecordTypeId = acctRecordTypeOther;
		objAcctOther2.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{
			objAcctClient,
			objAcctAgency,
			objAcctProspectiveClient,
			objAcctProspectiveClient1,
			objAcctProspectiveClientToUpdate,
			objAcctProspectiveAgency,
			objAcctProspectiveAgencyToUpdate,
			objAcctOther,
			objAcctOther1,
			objAcctOther2
		};
		insert listAccts;

		//create Agency Relation
		List<Client_Agency_Relationship__c> listAgencyRealtions = new List<Client_Agency_Relationship__c>{
			CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, 'Invoicing Agency'),
			CreateAccountsRelationship(objAcctClient.Id, objAcctProspectiveAgency.Id, 'Invoicing Agency'),
			CreateAccountsRelationship(objAcctClient.Id, objAcctOther.Id, 'Other'),
			CreateAccountsRelationship(objAcctProspectiveClient.Id, objAcctAgency.Id, 'Invoicing Agency'),
			CreateAccountsRelationship(objAcctProspectiveClient1.Id, objAcctProspectiveAgency.Id, 'Client'),
			CreateAccountsRelationship(objAcctOther1.Id, objAcctAgency.Id, 'Client'),
			CreateAccountsRelationship(objAcctOther1.Id, objAcctProspectiveAgency.Id, 'Other'),
			CreateAccountsRelationship(objAcctOther1.Id, objAcctOther2.Id, 'Agency'),
			CreateAccountsRelationship(objAcctOther.Id, objAcctAgency.Id, 'Invoicing Agency'),
			CreateAccountsRelationship(objAcctOther.Id, objAcctProspectiveAgency.Id, 'Client'),
			CreateAccountsRelationship(objAcctOther.Id, objAcctOther2.Id, 'Other')
		};
		insert listAgencyRealtions;

		//inicialize synchronisation
		system.runAs(syncUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		Test.startTest();

			listAgencyRealtions[0].Relationship_Status__c = 'Inactive';
			listAgencyRealtions[1].Client__c = objAcctProspectiveClientToUpdate.Id;
			listAgencyRealtions[3].Agency__c = objAcctProspectiveAgencyToUpdate.Id;
			listAgencyRealtions[4].Self_Service_Relationships__c = 'Invoicing Agency';
			listAgencyRealtions[6].Description__c = description;
			listAgencyRealtions[7].Client__c = objAcctProspectiveClientToUpdate.Id;
			listAgencyRealtions[7].Agency__c = objAcctProspectiveAgencyToUpdate.Id;
			listAgencyRealtions[9].Description__c = description;
			listAgencyRealtions[10].Agency_Role__c = 'PR';

			update listAgencyRealtions;

			//realted Accounts snapshot for asserst
			Map<Id, Account> mapAccountsById = new Map<Id, Account>([SELECT Adpoint_Sync_Relationship__c, AdPoint_Sync_Due__c FROM Account WHERE Id IN :listAccts]);

			//prepared Self_Service_Relationships__c for assert
			Map<String, Client_Agency_Relationship__c> mapTypeByAccountsId = new Map<String, Client_Agency_Relationship__c>();
			for (Client_Agency_Relationship__c tmp : listAgencyRealtions) {
				mapTypeByAccountsId.put(String.valueOf(tmp.Client__c)+String.valueOf(tmp.Agency__c), tmp);
			}
			
			//inicialize synchronisation
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if Account was populated corectly
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctClient.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctAgency.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctAgency.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');
		
		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClient.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClient.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClient1.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClient1.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClientToUpdate.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveClientToUpdate.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveAgency.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctProspectiveAgency.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctProspectiveAgencyToUpdate.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctProspectiveAgencyToUpdate.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(false, mapAccountsById.get(objAcctOther.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctOther.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctOther1.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(true, mapAccountsById.get(objAcctOther1.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');

		system.assertEquals(true, mapAccountsById.get(objAcctOther2.Id).AdPoint_Sync_Due__c, 'Wrong value in AdPoint_Sync_Due__c in Account.');
		system.assertEquals(false, mapAccountsById.get(objAcctOther2.Id).Adpoint_Sync_Relationship__c, 'Wrong value in Adpoint_Sync_Relationship__c in Account.');



		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(9, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains expected StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c tmp : osb.StagedAccounts) {
			mapStageAccountsById.put(tmp.SF_Account_Id__c, tmp);
		}

		//Assert Client Accounts options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		system.assertEquals(true, mapStageAccountsById.get(objAcctProspectiveClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctProspectiveClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		//system.assertEquals(true, mapStageAccountsById.get(objAcctProspectiveClient1.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(false, mapStageAccountsById.get(objAcctProspectiveClient1.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		system.assertEquals(true, mapStageAccountsById.get(objAcctOther1.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctOther1.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		system.assertEquals(false, mapStageAccountsById.get(objAcctOther2.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctOther2.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		system.assertEquals(true, mapStageAccountsById.get(objAcctProspectiveClientToUpdate.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctProspectiveClientToUpdate.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		system.assertEquals(false, mapStageAccountsById.get(objAcctProspectiveAgencyToUpdate.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctProspectiveAgencyToUpdate.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert Agency Accounts options
		//system.assertEquals(false, mapStageAccountsById.get(objAcctOther.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(false, mapStageAccountsById.get(objAcctOther.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');

		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		system.assertEquals(false, mapStageAccountsById.get(objAcctProspectiveAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctProspectiveAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated



		//Assert AdPoint_Stage_Account_Relationship__c options
		List<AdPoint_Stage_Account_Relationship__c> listStageAccountRelation = [SELECT Account_From_sfdc__c, Account_To_sfdc__c, Type__c, Description__c
																		 FROM AdPoint_Stage_Account_Relationship__c 
																		 WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id];
		Map<String, AdPoint_Stage_Account_Relationship__c> mapTrueByStageRelationsAccountsId = new Map<String, AdPoint_Stage_Account_Relationship__c>();
		system.debug(LoggingLevel.ERROR, osb.StagedAccounts);
		for (AdPoint_Stage_Account_Relationship__c tmp : listStageAccountRelation) {
			mapTrueByStageRelationsAccountsId.put(String.valueOf(tmp.Account_From_sfdc__c)+String.valueOf(tmp.Account_To_sfdc__c), tmp);
		}

		system.assertEquals(listAgencyRealtions.size()-4, mapTrueByStageRelationsAccountsId.size(), 'Wrong number of created Staged Account Relationship');

		String tmpKey;
		for (Integer i = 1; i < listAgencyRealtions.size()-3; i++) {
			tmpKey = String.valueOf(listAgencyRealtions[i].Client__c)+String.valueOf(listAgencyRealtions[i].Agency__c);
			system.assertEquals(mapTypeByAccountsId.get(tmpKey).Self_Service_Relationships__c, mapTrueByStageRelationsAccountsId.get(tmpKey).Type__c, 'Wrong value in Type__c of AdPoint_Stage_Account_Relationship__c or AdPoint_Stage_Account_Relationship__c for Client_Agency_Relationship__c not exist.');
			system.assertEquals(mapTypeByAccountsId.get(tmpKey).Description__c, mapTrueByStageRelationsAccountsId.get(tmpKey).Description__c, 'Wrong value in Description__c of AdPoint_Stage_Account_Relationship__c or AdPoint_Stage_Account_Relationship__c for Client_Agency_Relationship__c not exist.');
		}
	}

	static testMethod void positiveDeleteRealtion() {

		User syncUser = AdPoint_Test_Helper.buildSyncUserAndSetting();

		AdpointIntegrationServices.OutboundSyncBatch osb;

		generateMapping();

		String selfService = 'Agency';

		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Client' for 'Business Account'
		objAcctClient.Adpoint_Id__c = String.valueOf(adpIdIterator--);
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Agency' for 'Business Account'
		objAcctAgency.Adpoint_Id__c = String.valueOf(adpIdIterator--);

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency};
		insert listAccts;

		Client_Agency_Relationship__c objAcctsRelation = CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);
		insert objAcctsRelation;

		//inicialize synchronisation
		system.runAs(syncUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		Test.startTest();

			delete objAcctsRelation;
			
			//inicialize synchronisation
			system.runAs(syncUser){
				osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			}

		Test.stopTest();

		//Assert if OutboundSyncBatch was created
		system.assertEquals(true, osb.Result.success, osb.Result);
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+[SELECT Error_Info__c FROM AdPoint_Integration_Error__c]);
		system.assertEquals(2, osb.StagedBatchHeader.Total_Accounts_In_Batch__c, 'Integration batch does not contains two StagedAccounts.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		//Map for Accounts asserting
		Map<Id, Adpoint_Stage_Account__c> mapStageAccountsById = new Map<Id, Adpoint_Stage_Account__c>();
		for (Adpoint_Stage_Account__c objstageAcct : osb.StagedAccounts) {
			mapStageAccountsById.put(objstageAcct.SF_Account_Id__c, objstageAcct);
		}

		//Assert Client Account options
		system.assertEquals(true, mapStageAccountsById.get(objAcctClient.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		system.assertEquals(false, mapStageAccountsById.get(objAcctClient.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.');
		
		//Assert Agency Account options
		system.assertEquals(false, mapStageAccountsById.get(objAcctAgency.Id).apAdpoint_Sync_Relationship__c, 'Wrong value in the SapAdpoint Sync Relationship.');
		//system.assertEquals(true, mapStageAccountsById.get(objAcctAgency.Id).apCustomerIsAgency__c, 'Wrong value in the apCustomerIsAgency__c.'); //uncomment when AdPoint_Is_Agency__c formula is updated

		//Assert AdPoint_Stage_Account_Relationship__c options
		Integer numOfStageAcctRealtion = [SELECT count()
											FROM AdPoint_Stage_Account_Relationship__c 
											WHERE AdPoint_Integration_Batch__c = :osb.StagedBatchHeader.Id];
		system.assertEquals(0, numOfStageAcctRealtion, 'AdPoint_Integration_Batch__c was created.');
	}

	static testMethod void codeCoverage() {

		String selfService = 'Invoicing Agency';

		objAcctClient.RecordTypeId = AdPoint_Settings.AccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Client' for 'Business Account'
		objAcctAgency.RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId; //2016-Oct-07	Alzbeta Sarnikova: changed 'Prospective Agency' for 'SweetDeal Buyer'

		List<Account> listAccts = new List<Account>{objAcctClient,objAcctAgency};
		insert listAccts;

		Client_Agency_Relationship__c objAcctsRelation = CreateAccountsRelationship(objAcctClient.Id, objAcctAgency.Id, selfService);
		insert objAcctsRelation;

		Test.startTest();

			objAcctsRelation.Agency_Role__c = 'Planning';
			update objAcctsRelation;

		Test.stopTest();
	}
}