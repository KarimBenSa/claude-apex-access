/**
* This class contains unit tests for validating the behavior of AdPoint_Sync_Opportunity_Trigger trigger.
* @autor Jana Cechova
* Created: March 9, 2015
*/
@isTest(seeAllData = false)
private class AdPoint_Sync_Opportunity_Trigger_test {
		static list<Account> lstAccount = new list<Account>();
		static list<Contact> lstCont = new list<Contact>();
		static list <Opportunity>lstOpp = new list <Opportunity>();
		static Id oppRecordTypeId = AdPoint_Settings.OppRecordTypeId;
		
		static integer bulkSize = 12;
		static date thisDay = system.date.today();
		// Access synchUser's user 
		static User synchUser = Adpoint_Test_Helper.buildSyncUser();
		
		
/**
 * @see              
 * @param    
 * @return     void
 */
 
 /**
 * The purpose of this method is to create test data.
 */
	static void createTestData() {
			
			// Create and insert Custom Setting to Adpoint_Configuration__c 
			AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
											SF_org_name_sync_field__c = 'apExternalID2__c',
											Service_Account_Name__c = synchUser.Username, 
											Accounts_Per_Batch__c = bulkSize);
        	insert conf;
        	
			// Create new 2 Accounts 
			for(integer i = 0; i < 2; i++){
			lstAccount.add(new Account( 
						Name='Test Acc '+ i,
						Validated_Account__c = true,
						BillingCountry = 'Slovakia',
						BillingStreet = 'Sturova 27',
						BillingCity = 'Kosice',
						BillingPostalCode = '04001',
						Phone = '+421556804111',
						Segment__c = 'Assurance',
						Action_Calligram__c = 'Mise à jour'
						));
			}
			insert lstAccount;
			
			// Create new Contacts
			for(integer i = 0; i < 4; i++){
			lstCont.add(new Contact(
						AccountId = lstAccount[0].id,
						LastName='Test Acc '+ i,
						Email = 'jj@example.com',
						Title = 'title',
						Phone = '+3210227469',
						Salutation = 'jasnost',
						MailingCountry = 'Slovakia',
						REF_Function_MKT__c = 'Owner',
						AdPoint_Id__c = 'adp_id_'+ i
						));
			}
			lstCont[2].AccountId = lstAccount[1].id; //AS
			insert lstCont;
			
			//Create Opportunities
			for(integer i = 0; i<bulkSize; i++){
	            lstOpp.add(/*new Opportunity(
	                				name='Test Opp', 
        							closeDate = Date.today().addDays(30), 
        							stageName='Booking', 
        							AccountId = lstAccount[0].id,
        							Account_Contact__c = lstCont[0].id,
        							Probability = 100,
        							AdPoint_Sync_Due__c = true
        							
        							)*/
        							
        							new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = lstAccount[0].id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = 38040.00,
        								 Probability=100,
        								 Enterprise_Contact_Quote__c = lstCont[0].id,
        								 AdPoint_Sync_Due__c = true
        								 //AdPoint_Id__c='670',
        								 //Product__c = cliPr.id,
        								 //PO_Reference__c = '213'
        								 ));
	        }
			insert lstOpp;
			
	}//createTestData

	static void createFieldMapping(){
		AdPoint_Test_Helper.CreateFieldMappingData();
	}
	
	/**
	* The purpose of this unit test verify that trigger produces the correct, expected result.
	* Scenario:  
	*		1.	a)	Create 2 Accounts with Validated_Account__c = true.
	* 				Create 4 Contacs releated to create Accounts.
	* 				Create 202 Opportunities releated to Account and Contacs.
	*			b)	Synchronization under synchUser.
	*		2.	a)	Create new Opportunity, where AccountId = lstAccountID and Account_Contact__c = lstCont[2].id.
	*			b)	Update Opportunity, where lstOpp[50].AccountId = lstAccount[1].id.
	*			c) Synchronization under synchUser.
	*		3.	a) Create new Opportunity, where AccountId = lstAccountID1 (lstAccountID1 = lstAccount[1].id), Account_Contact__c = lstCont[2].id and AdPoint_Never_Sync__c = true.
	*			b) Synchronization under synchUser. 
	*		4.	a) Create new Opportunity, where AccountId = lstAccountID2 (lstAccountID2= lstAccount[0].id), Account_Contact__c = lstCont[2].id, AdAdPoint_Never_Sync__c is set to true so Adpoint_Sync_due__c should be set to false.
	*			b) Create new Opportunity, where AccountId = lstAccountID2 (lstAccountID2= lstAccount[0].id), Account_Contact__c = lstCont[2].id, AdAdPoint_Never_Sync__c is set to true so Adpoint_Sync_due__c should be set to false.
	*			c) Create clone Opportunity.
	* ---------------------------------------------------------------------------------------------------------------
	* Expectations:
	*		Trigger changed Adpoint_Sync_due__c on Accounts and Contacts from false to true, because Validated_Account__c = true on Accounts.
	*/
	static testMethod void positiveUnitTest() {
		createTestData();
		
		// Mapping test data
		createFieldMapping();
		/**  
		*		1a)	Create 2 Accounts with Validated_Account__c = true.
		* 			Create 4 Contacs releated to create Accounts.
		* 			Create 202 Opportunities releated to Account and Contacs.
		*/
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();
	
		// Check Accounts before synchronize
		for(Account updateAccount: [select Adpoint_Sync_due__c from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
		}
		
		// Check Contacts before synchronize
		for(Contact updateContact: [select Adpoint_Sync_due__c from Contact where id IN : lstCont]){
			system.assertEquals(true,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.');
		}
		
		// Check Opportunities before synchronize
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, AdPoint_Sync_Conditions__c from Opportunity where id IN : lstOpp]){
			system.assertEquals(true,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have false in Adpoint_Sync_due__c. '+updateOpportunity.AdPoint_Sync_Conditions__c);
		}
		
		AdpointIntegrationServices.OutboundSyncBatch osb;
		
		/* 1b)	Synchronization under synchUser. */   
		system.runAs(synchUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		// Check values in SyncBatch
		system.debug(Logginglevel.Error, osb);
		system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error.');
		system.assertEquals(2, osb.StagedAccounts.size(), 'Integration batch does not contains '+bulksize+' StagedAccounts.');
		system.assertEquals(4, osb.StagedContacts.size(), 'Integration batch does not contains '+bulksize+' StagedContacts.');
		system.assertEquals(bulkSize, osb.StagedOpportunities.size(), 'Integration batch does not contain 0 StagedOpportunities.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		// Mapping SFDCA Id  
		map<Id, String> mapSFDCAdpointId = new map<Id, String>();
		map<Id, String> mapSFDCAdpointContactId = new map<Id, String>();
		map<Id, String> mapSFDCAdpointOpportunityId = new map<Id, String>();
		for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
			osb.StagedAccounts[i].apID__c ='apID '+ i; // Accounts
			mapSFDCAdpointId.put(osb.StagedAccounts[i].SF_Account_Id__c, 'apID '+ i);
		}
		for(integer i = 0; i < osb.StagedOpportunities.size(); i++ ){
			osb.StagedOpportunities[i].apID__c ='apID '+ i; // Opportunity
			mapSFDCAdpointOpportunityId.put(osb.StagedOpportunities[i].SF_Opportunity_Id__c, 'apID '+ i);
		}
		// Synchronization under synUser where ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
		system.runAs(synchUser){
			AdpointIntegrationServices.ConfirmBatch(osb);
		}
		// Check Accounts after synchronize 
		for(Account updateAccount: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Account have true in Adpoint_Sync_due__c.');
		}
		// Check Contacts after synchronize
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){
			system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact have true in Adpoint_Sync_due__c.');
		}
		// Check Opportunities after synchronize
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id IN : lstOpp]){
			system.assertEquals(false,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have false in Adpoint_Sync_due__c.');
		}
		// Check IDs in Adpoint Stage Account
		for(Adpoint_Stage_Account__c objASA : [select Id, SF_Account_Id__c, apID__c from Adpoint_Stage_Account__c where SF_Account_Id__c IN : lstAccount]){
			system.assertEquals(mapSFDCAdpointId.get(objASA.SF_Account_Id__c), objASA.apID__c ,'Accounts Ids are not same in Adpoint Stage.');
		}
		
		// Check IDs in Sales Force	Accounts
		for(Account objASA : [select Id, Adpoint_Id__c from Account where id IN : lstAccount]){
			system.assertEquals(mapSFDCAdpointId.get(objASA.Id), objASA.Adpoint_Id__c ,'Accounts Ids are not same in Salesforce.');
		}
		
		// Check IDs in Adpoint Stage Opportunities
		for(AdPoint_Stage_Opportunity__c objASA : [select Id, SF_Opportunity_ID__c, apID__c from AdPoint_Stage_Opportunity__c where SF_Opportunity_Id__c IN : lstOpp]){
			system.assertEquals(mapSFDCAdpointOpportunityId.get(objASA.SF_Opportunity_ID__c), objASA.apID__c ,'Opportunities Ids are not same in Adpoint Stage Opportunity.');
		}
	
		// Check IDs in Sales Force	Opportunities
		for(Opportunity objASA : [select Id, Adpoint_Id__c from Opportunity where id IN : lstOpp]){
			system.assertEquals(mapSFDCAdpointOpportunityId.get(objASA.Id), objASA.Adpoint_Id__c ,' Opp Ids are not same in Salesforce.');
		}
		Test.stopTest();
	}
	
	static testMethod void positiveUnitTest3() {
		createTestData();
		
		// Mapping test data
		createFieldMapping();
		/**  
		*		1a)	Create 2 Accounts with Validated_Account__c = true.
		* 			Create 4 Contacs releated to create Accounts.
		* 			Create 202 Opportunities releated to Account and Contacs.
		*/
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();	
		
		/* 1b)	Synchronization under synchUser. */   
		AdpointIntegrationServices.OutboundSyncBatch osb;
		system.runAs(synchUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER CreatePendingSyncBatch: ' + limits.getQueries());
		
		// Mapping SFDCA Id  
		map<Id, String> mapSFDCAdpointId = new map<Id, String>();
		map<Id, String> mapSFDCAdpointContactId = new map<Id, String>();
		map<Id, String> mapSFDCAdpointOpportunityId = new map<Id, String>();
		// Synchronization under synUser where ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
		for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
			osb.StagedAccounts[i].apID__c ='apID '+ i; // Accounts
			mapSFDCAdpointId.put(osb.StagedAccounts[i].SF_Account_Id__c, 'apID '+ i);
		}
		for(integer i = 0; i < osb.StagedContacts.size(); i++ ){
			osb.StagedContacts[i].apID__c ='apID '+ i; // Contacts
			mapSFDCAdpointContactId.put(osb.StagedContacts[i].SF_Contact_Id__c, 'apID '+ i);
		}
		for(integer i = 0; i < osb.StagedOpportunities.size(); i++ ){
			osb.StagedOpportunities[i].apID__c ='apID '+ i; // Opportunity
			mapSFDCAdpointOpportunityId.put(osb.StagedOpportunities[i].SF_Opportunity_Id__c, 'apID '+ i);
		}
		system.runAs(synchUser){
			AdpointIntegrationServices.ConfirmBatch(osb);
		}

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER ConfirmBatch: ' + limits.getQueries());
		
		/* 2a)	Create new Opportunity, where AccountId = lstAccountID and Account_Contact__c = lstCont[2].id. */
		
		Opportunity oppko = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = lstAccount[1].id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = lstCont[2].id,
        								 AdPoint_Sync_Due__c = true
        								 //AdPoint_Id__c='670',
        								 //Product__c = cliPr.id,
        								 //PO_Reference__c = '213'
        								 );
		
		/*Opportunity oppko = new Opportunity(
	            				name='Test Opp', 
								closeDate = Date.today().addDays(30), 
								stageName='Booking', 
								AccountId = lstAccountID,
								Account_Contact__c = lstCont[2].id,
								Probability = 100,
								AdPoint_Sync_Due__c = true
								);*/
	    lstOpp.add(oppko);
		insert oppko;

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER insert Opportunities: ' + limits.getQueries());

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER update Opportunities: ' + limits.getQueries());
		
		for(Account updateAccount: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			if(updateAccount.id == lstAccount[1].id) { // Check Accounts before synchronize
				system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
			}
		} 
		
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){// Check Contacts before synchronize
			if(updateContact.id == lstCont[2].id){
				// PHO 20240517 - fin des maj de contact
				system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.');
			}
		}
		
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id =: oppko.id]){// Check Opportunities before synchronize
				system.assertEquals(true,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have false in Adpoint_Sync_due__c.');
		}
		
			
		/* 2c) Synchronization under synchUser. /
		system.runAs(synchUser){ // Synchronization under synchUser    
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER CreatePendingSyncBatch: ' + limits.getQueries());
		// Check values in SyncBatch
		system.debug(Logginglevel.Error, osb);
		system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error.');
		system.assertEquals(2, osb.StagedAccounts.size(), 'Integration batch does not contains StagedAccounts.');
		system.assertEquals(2, osb.StagedContacts.size(), 'Integration batch does not contains StagedContacts.');
		system.assertEquals(2, osb.StagedOpportunities.size(), 'Integration batch does not contain 0 StagedOpportunities.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
	
		// Check Accounts after synchronize
		for(Account updateAccount1: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			if(updateAccount1.id == lstAccount[1].id) {
				system.assertEquals(false,updateAccount1.Adpoint_Sync_due__c,'Account have true in Adpoint_Sync_due__c.');
			}
		}
		 
		// Check Contacts after synchronize
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){
				system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.');
		}
		
		// Check Opportunities after synchronize
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id IN : s3]){
			system.assertEquals(false,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have true in Adpoint_Sync_due__c.');
		}
		
		// Mapping SFDCA Id  
		map<Id, String> mapSFDCAdpointIds = new map<Id, String>();
		map<Id, String> mapSFDCAdpointContactIds = new map<Id, String>();
		map<Id, String> mapSFDCAdpointOpportunityIds = new map<Id, String>();
		for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
			osb.StagedAccounts[i].apID__c ='apID '+ i; // Accounts
			mapSFDCAdpointIds.put(osb.StagedAccounts[i].SF_Account_Id__c, 'apID '+ i);
		}
		for(integer i = 0; i < osb.StagedContacts.size(); i++ ){
			osb.StagedContacts[i].apID__c ='apID '+ i; // Contacts
			mapSFDCAdpointContactIds.put(osb.StagedContacts[i].SF_Contact_Id__c, 'apID '+ i);
		}
		for(integer i = 0; i < osb.StagedOpportunities.size(); i++ ){
			osb.StagedOpportunities[i].apID__c ='apID '+ i; // Opportunity
			mapSFDCAdpointOpportunityIds.put(osb.StagedOpportunities[i].SF_Opportunity_Id__c, 'apID '+ i);
		}
				
		system.runAs(synchUser){
			AdpointIntegrationServices.ConfirmBatch(osb);
		}

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER ConfirmBatch: ' + limits.getQueries());

		// Check IDs in Sales Force	Opportunities
		for(Opportunity objASA : [select Id, Adpoint_Id__c from Opportunity where id IN : lstOpp ORDER BY Id]){ //AS added ORDER BY; s3 exchanged for lstOpp
			system.debug(loggingLevel.ERROR,mapSFDCAdpointOpportunityIds.get(objASA.Id) + ' ' + objASA.Adpoint_Id__c);
			system.assertEquals(mapSFDCAdpointOpportunityId.get(objASA.Id), objASA.Adpoint_Id__c ,'Opportunity Id is not same in Salesforce');
		}
		
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() StopTest:' + limits.getQueries());	
		
		
		/* 3a) Create new Opportunity, where AccountId = lstAccountID1 (lstAccountID1 = lstAccount[1].id), Account_Contact__c = lstCont[2].id and AdPoint_Never_Sync__c = true. / 
		//AdPoint_Never_Sync__c is set to true so Adpoint_Sync_due__c should be set to false
		ID lstAccountID1 = lstAccount[1].id;
		
		Opportunity oppko1 = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = lstAccountID1,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = lstCont[2].id,
        								 AdPoint_Never_Sync__c = true
        								 //AdPoint_Id__c='670',
        								 //Product__c = cliPr.id,
        								 //PO_Reference__c = '213'
        								 );
		
		/*Opportunity oppko1 = new Opportunity(
	            				name='Test Opp', 
								closeDate = Date.today().addDays(30), 
								stageName='Booking', 
								Probability = 100,
								AccountId = lstAccountID1,
								Account_Contact__c = lstCont[2].id,
								AdPoint_Never_Sync__c = true);/
		insert oppko1;
		Test.stopTest();			
		Set<string> s4 = new Set<string>{oppko1.id};

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER insert Opportunity: ' + limits.getQueries());
		
		// Check Accounts before synchronize
		for(Account updateAccount1: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			if(updateAccount1.id == lstAccount[1].id) {
				system.assertEquals(true,updateAccount1.Adpoint_Sync_due__c,'Account has false in Adpoint_Sync_due__c.');
			} 
		}	 	
		// Check Contacts before synchronize
		//AS changed loop
		/*List<Contact> listContactToAssert = [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont ORDER BY Id];
		for (Integer i=0;i<4;i++) {
			if (i==2) {
				system.assertEquals(true,listContactToAssert[i].Adpoint_Sync_due__c,'Contact has false in Adpoint_Sync_due__c.');
			} else {
				system.assertEquals(false,listContactToAssert[i].Adpoint_Sync_due__c,'Contact has true in Adpoint_Sync_due__c.');
			}
		}/
		
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){
				system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact has true in Adpoint_Sync_due__c.'); //AS changed false to true - contact is updated, too
		}
		
		// Check Opportunities before synchronize
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id IN : s4]){
			system.assertEquals(false,updateOpportunity.Adpoint_Sync_due__c,'Opportunity has true in Adpoint_Sync_due__c.'); //AS changed false to true
		}
		 
		/* 3b) Synchronization under synchUser.   /  
		system.runAs(synchUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER CreatePendingSyncBatch: ' + limits.getQueries());
		
		// Check values in SyncBatch
		system.debug(Logginglevel.Error, osb);
		system.debug(Logginglevel.Error, osb);
		system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error.');
		system.assertEquals(1, osb.StagedAccounts.size(), 'Integration batch does not contains StagedAccounts.');
		system.assertEquals(0, osb.StagedContacts.size(), 'Integration batch does not contains StagedContacts.'); //AS changed 0 to 1
		system.assertEquals(0, osb.StagedOpportunities.size(), 'Integration batch does not contain 0 StagedOpportunities.'); //AS changed 0 to 1
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
		// Check Accounts after synchronize
		for(Account updateAccount1: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			if(updateAccount1.id == lstAccount[1].id) {
				system.assertEquals(false,updateAccount1.Adpoint_Sync_due__c,'Account have true in Adpoint_Sync_due__c.');
			}
		}
		
		// Check Contacts after synchronize
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){
				system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.');
		}
		
		// Check Opportunities after synchronize
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id IN : s4]){
			system.assertEquals(false,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have true in Adpoint_Sync_due__c.');
		}
		
		/* 4a) Create new Opportunity, where AccountId = lstAccountID2 (lstAccountID2= lstAccount[0].id), Account_Contact__c = lstCont[2].id, AdAdPoint_Never_Sync__c is set to true so Adpoint_Sync_due__c should be set to false. /
		list <Opportunity>lstOpp1 = new list <Opportunity>();
		ID lstAccountID2= lstAccount[0].id;
		
		Opportunity oppko2 = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = lstAccountID2,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(30),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = lstCont[3].id, //AS changed 2 to 3
        								 AdPoint_Sync_Due__c = true,
        								 AdPoint_Id__c='8659',
        								 //Product__c = cliPr.id,
        								 PO_Reference__c = '90',
        								 Adpoint_Default_Order_Id__c = '235'
        								 );
		
		/*Opportunity oppko2 = new Opportunity(
	            				name='Test Opp', 
								closeDate = Date.today().addDays(30), 
								stageName='Booking', 
								Probability = 100,
								AccountId = lstAccountID2,
								Account_Contact__c = lstCont[2].id,
								AdPoint_Id__c ='8659',
	    						PO_Reference__c ='90',
	        					Adpoint_Default_Order_Id__c = '235'
								);/
		insert oppko2;	

		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() AFTER insert Opportunity: ' + limits.getQueries());					
		 
		/* 4b) Create new Opportunity, where AccountId = lstAccountID2 (lstAccountID2= lstAccount[0].id), Account_Contact__c = lstCont[2].id, AdAdPoint_Never_Sync__c is set to true so Adpoint_Sync_due__c should be set to false. /
		
		Opportunity oppko3 = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = lstAccountID2,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(30),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = lstCont[3].id,
        								 //AdPoint_Sync_Due__c = true,
        								 AdPoint_Id__c='8977',
        								 //Product__c = cliPr.id,
        								 PO_Reference__c = '90',
        								 Adpoint_Default_Order_Id__c = '237'
        								 );
		
		/*Opportunity oppko3 = new Opportunity(
	            				name='Test Opp', 
								closeDate = Date.today().addDays(30), 
								stageName='Booking',
								Probability = 100, 
								AccountId = lstAccountID2,
								Account_Contact__c = lstCont[2].id,
								AdPoint_Id__c ='8977',
	    						PO_Reference__c ='90',
	        					Adpoint_Default_Order_Id__c = '237'
								);/
				
				
		//todo add to list new Opportunity
		lstOpp1.add(oppko3);
		
		/* 4c) Create clone Opportunity. /
		Opportunity clonedOpp = oppko2.clone(false, true, false, false);
		clonedOpp.Adpoint_WF_SF_ID__c = oppko2.id;
		
		// add to list clonedOpp;
		lstOpp1.add(clonedOpp);
		
		// insert new list
		insert lstOpp1;

		Set<string> s5 = new Set<string>{oppko3.id,clonedOpp.id };
				
		for(Opportunity updateOpportunity: [select AdPoint_Id__c, PO_Reference__c, Adpoint_Default_Order_Id__c,  id 
											from Opportunity where id IN : s5]){
				if(updateOpportunity.id == oppko3.id){
					system.assertNotEquals(null,updateOpportunity.AdPoint_Id__c,'');
					system.assertNotEquals(null,updateOpportunity.PO_Reference__c,'');
					system.assertNotEquals(null,updateOpportunity.Adpoint_Default_Order_Id__c,'');
						
				}else if (updateOpportunity.id == clonedOpp.id){
					system.assertEquals(null,updateOpportunity.AdPoint_Id__c,'');
					system.assertNotEquals(null,updateOpportunity.PO_Reference__c,'');
					system.assertEquals(null,updateOpportunity.Adpoint_Default_Order_Id__c,'');
				}
			}
		system.debug(loggingLevel.Error,'SOQL positiveUnitTest() END TEST:' + limits.getQueries());*/
	}	
	
	
	/**
	* The purpose of this unit test verify that trigger produces the correct, expected result.
	* Scenario:  
	*		1.	a)	Create 2 Accounts with Validated_Account__c = true.
	* 				Create 4 Contacs releated to create Accounts.
	* 				Create 202 Opportunities releated to Account and Contacs.
	*			b)	Synchronization under synchUser.
	*		2.	a)	Create new Opportunity, where AccountId = lstAccountID and Account_Contact__c = lstCont[2].id.
	*			b)	Update Opportunity, where lstOpp[50].AccountId = lstAccount[1].id.
	*			c) Synchronization under synchUser.
	*		3.	a) Create new Opportunity, where AccountId = lstAccountID1 (lstAccountID1 = lstAccount[1].id), Account_Contact__c = lstCont[2].id and AdPoint_Never_Sync__c = true.
	*			b) Synchronization under synchUser. 
	*		4.	a) Create new Opportunity, where AccountId = lstAccountID2 (lstAccountID2= lstAccount[0].id), Account_Contact__c = lstCont[2].id, AdAdPoint_Never_Sync__c is set to true so Adpoint_Sync_due__c should be set to false.
	*			b) Create new Opportunity, where AccountId = lstAccountID2 (lstAccountID2= lstAccount[0].id), Account_Contact__c = lstCont[2].id, AdAdPoint_Never_Sync__c is set to true so Adpoint_Sync_due__c should be set to false.
	*			c) Create clone Opportunity.
	* ---------------------------------------------------------------------------------------------------------------
	* Expectations:
	*		Trigger changed Adpoint_Sync_due__c on Accounts and Contacts from false to true, because Validated_Account__c = true on Accounts.
	*/
	static testMethod void positiveUnitTest2() {
		createTestData();
		
		// Mapping test data
		createFieldMapping();
		/**  
		*		1a)	Create 2 Accounts with Validated_Account__c = true.
		* 			Create 4 Contacs releated to create Accounts.
		* 			Create 202 Opportunities releated to Account and Contacs.
		*/
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest2() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();
	
		// Check Accounts before synchronize
		for(Account updateAccount: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
		}
		
		// Check Contacts before synchronize
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){
			system.assertEquals(true,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.');
		}
		
		// Check Opportunities before synchronize
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id IN : lstOpp]){
			system.assertEquals(true,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have false in Adpoint_Sync_due__c.');
		}
		
		AdpointIntegrationServices.OutboundSyncBatch osb;
		
		/* 1b)	Synchronization under synchUser. */   
		system.runAs(synchUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		/* 2a)	Create new Opportunity, where AccountId = lstAccount[1].id and Account_Contact__c = lstCont[2].id. */
		
		Opportunity oppko = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = lstAccount[1].id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(30),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = lstCont[2].id,
        								 AdPoint_Sync_Due__c = true
        								 //AdPoint_Id__c='8659',
        								 //Product__c = cliPr.id,
        								 //PO_Reference__c = '90',
        								 //Adpoint_Default_Order_Id__c = '237'
        								 );
		
		/*Opportunity oppko = new Opportunity(
	            				name='Test Opp', 
								closeDate = Date.today().addDays(30), 
								stageName='Booking', 
								AccountId = lstAccountID,
								Account_Contact__c = lstCont[2].id,
								Probability = 100,
								AdPoint_Sync_Due__c = true
								);*/
	    lstOpp.add(oppko);
		insert oppko;
		
		Set<string> s3 = new Set<string>{oppko.id};
		for(Account updateAccount: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			if(updateAccount.id == lstAccount[1].id) { // Check Accounts before synchronize
				system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
			} 
		}
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name,AdPoint_Sync_Conditions__c from Contact where id IN : lstCont]){// Check Contacts before synchronize
			if(updateContact.id == lstCont[2].id){
				// PHO 20240517 - fin des maj de contact
				system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.'+updateContact.Id);
			}
		}
		
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id =: oppko.id]){// Check Opportunities before synchronize
			system.assertEquals(true,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have false in Adpoint_Sync_due__c.');
		}
		
			
		/* 2c) Synchronization under synchUser. */
		system.runAs(synchUser){ // Synchronization under synchUser    
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}
		// Check values in SyncBatch
		system.debug(Logginglevel.Error, osb);
		system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error.');
		system.assertEquals(1, osb.StagedAccounts.size(), 'Integration batch does not contains StagedAccounts.');
		system.assertEquals(0, osb.StagedContacts.size(), 'Integration batch does not contains StagedContacts.');
		system.assertEquals(1, osb.StagedOpportunities.size(), 'Integration batch does not contain 0 StagedOpportunities.'); // TODO SCHM 12.2.2018 - was 2
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
	
		// Check Accounts after synchronize
		for(Account updateAccount1: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			if(updateAccount1.id == lstAccount[1].id) {
				system.assertEquals(false,updateAccount1.Adpoint_Sync_due__c,'Account have true in Adpoint_Sync_due__c.');
			}
		}
		 
		// Check Contacts after synchronize
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){
				system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.');
		}
		
		// Check Opportunities after synchronize
		for(Opportunity updateOpportunity: [select Adpoint_Sync_due__c, id, Account.Name from Opportunity where id IN : s3]){
			system.assertEquals(false,updateOpportunity.Adpoint_Sync_due__c,'Opportunity have true in Adpoint_Sync_due__c.');
		}
		
		// Mapping SFDCA Id  
		map<Id, String> mapSFDCAdpointIds = new map<Id, String>();
		map<Id, String> mapSFDCAdpointContactIds = new map<Id, String>();
		map<Id, String> mapSFDCAdpointOpportunityIds = new map<Id, String>();
		for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
			osb.StagedAccounts[i].apID__c ='apID '+ i; // Accounts
			mapSFDCAdpointIds.put(osb.StagedAccounts[i].SF_Account_Id__c, 'apID '+ i);
		}
		for(integer i = 0; i < osb.StagedContacts.size(); i++ ){
			osb.StagedContacts[i].apID__c ='apID '+ i; // Contacts
			mapSFDCAdpointContactIds.put(osb.StagedContacts[i].SF_Contact_Id__c, 'apID '+ i);
		}
		for(integer i = 0; i < osb.StagedOpportunities.size(); i++ ){
			osb.StagedOpportunities[i].apID__c ='apID '+ i; // Opportunity
			mapSFDCAdpointOpportunityIds.put(osb.StagedOpportunities[i].SF_Opportunity_Id__c, 'apID '+ i);
		}
				
		system.runAs(synchUser){
			AdpointIntegrationServices.ConfirmBatch(osb);
		}

		// Check IDs in Sales Force	Opportunities
		for(Opportunity objASA : [select Id, Adpoint_Id__c from Opportunity where id IN : lstOpp]){
			system.assertEquals(mapSFDCAdpointOpportunityIds.get(objASA.Id), objASA.Adpoint_Id__c ,'Opportunity Id is not same in Salesforce');
		}
		
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest2() StopTest:' + limits.getQueries());	
		Test.stopTest();
		
		
		system.debug(loggingLevel.Error,'SOQL positiveUnitTest2() END TEST:' + limits.getQueries());
	}
}