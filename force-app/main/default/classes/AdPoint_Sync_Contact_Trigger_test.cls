/**
* This class contains unit tests for validating the behavior of AdPoint_Sync_Contact_Trigger trigger.
* @autor Jana Cechova
* Created: March 9,2015
*/
@isTest(seeAllData = false)
private class AdPoint_Sync_Contact_Trigger_test {
		static list<Account> lstAccount = new list<Account>();
		static list<Contact> lstCont = new list<Contact>();
		static integer bulkSize = 202;
		static date thisDay = system.date.today();
		// Access synchUser's user 
		static User synchUser = Adpoint_Test_Helper.buildSyncUser();
		
/**
 * The purpose of this method is to create test data.
 * @see              
 * @param     
 * @return     
 */
		/*@testSetup*/ 
		static void createTestData() {
			
			// Create and insert Custom Setting to Adpoint_Configuration__c 
			AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
											Service_Account_Name__c = synchUser.Username, 
											SF_org_name_sync_field__c = 'apExternalID2__c', //2016-Oct-10	Alzbeta Sarnikova: added line in custom settings
											Accounts_Per_Batch__c = bulkSize);
        	insert conf;
        	
			// Create new 2 Accounts 
			for(integer i = 0; i < 2; i++){
			lstAccount.add(new Account(
						Name='Test Acc '+ i,
						Validated_Account__c = true
						));
			}
			insert lstAccount;
			
			// Create new Contacts
			for(integer i = 0; i < bulkSize; i++){
			lstCont.add(new Contact(
						AccountId = lstAccount[0].id,
						LastName = 'Test Acc '+ i,
						FirstName = 'FirstName',
						Salutation = 'Mr.',
						//Title = 'title',
						//Phone = '+3210227469',
						Email = 'jj'+ i + '@example.com' //2016-Oct-07	Alzbeta Sarnikova: added value of i
						));
			}
			insert lstCont;
			
	}//createTestData

	static void createFieldMapping(){
		insert new List<AdPoint_Field_Mapping__c>{
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apExternalID1__c',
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
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',		
				AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
				SalesForce_Object__c = 'Contact',
				SalesForce_Object_Field__c = 'AccountId',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',		
				AdPoint_Stage_Object_Field__c = 'apLastname__c',
				SalesForce_Object__c = 'Contact',
				SalesForce_Object_Field__c = 'LastName',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',		
				AdPoint_Stage_Object_Field__c = 'apFirstname__c',
				SalesForce_Object__c = 'Contact',
				SalesForce_Object_Field__c = 'FirstName',
				Direction__c = 'Outbound'
			)
		};
	 	//AdPoint_Test_Helper.CreateFieldMappingData();
	}
	
	/**
	* The purpose of this unit test verify that trigger produces the correct, expected result.
	* Scenario:  
	*		1.	a)	Create 2 Accounts with Validated_Account__c = true.
	* 				Create 202 Contacs releated to create Accounts.
	*			b)	Synchronization under synchUser.
	*		2.	a) 	Create new Contact, where AccountId = lstAccountID(lstAccountID = lstAccount[0].id).
	*			b) 	Update existing Conact, where lstCont[20].AccountId = lstAccount[1].id.
	* Expectations: Trigger changed Adpoint_Sync_due__c on this Contacts from false to true.
	*			c)	Synchronization under synchUser.
	*		3.	a)	Create new Contact where, AccountId = lstAccountID1(lstAccountID1 = lstAccount[0].id) and Adpoint_Temporary_Not_sync__c = true. If Adpoint_Temporary_Not_sync__c = true, synchronaziation never run and Adpoint_Sync_due__c = false.
	*			b) Synchronization under synchUser.
	* ---------------------------------------------------------------------------------------------------------------
	* Expectations:
	*		Trigger changed Adpoint_Sync_due__c on Accounts and Contacts from false to true, because Validated_Account__c = true on Accounts.
	*/
	static testMethod void positiveUnitTest() {

		//Change 12.3.2018 due to CPU limits
		bulksize = 2;
		
		createTestData();
		
		// Mapping test data
		createFieldMapping();
		
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();
			
		/** 
		* 1.a)	Create 2 Accounts with Validated_Account__c = true.
		*		Create 202 Contacs releated to create Accounts.
		*/
		// Check Accounts before synchronize
		for(Account updateAccount: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
		}
			
		// Check Contacts before synchronize
		for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : lstCont]){
			system.assertEquals(true,updateContact.Adpoint_Sync_due__c,'Contact have false in Adpoint_Sync_due__c.');
		}
			
		AdpointIntegrationServices.OutboundSyncBatch osb;
			
		/* 1.b)	Synchronization under synchUser.  */  
		system.runAs(synchUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}

		// Check values in SyncBatch
		system.debug(Logginglevel.Error, osb);
		system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error.');
		system.assertEquals(2, osb.StagedAccounts.size(), 'Integration batch does not contains StagedAccounts.');
		system.assertEquals(bulkSize, osb.StagedContacts.size(), 'Integration batch does not contains StagedContacts.');
		system.assertEquals(0, osb.StagedOpportunities.size(), 'Integration batch does not contain 0 StagedOpportunities.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		
			
		// Mapping SFDCA Id 
		map<Id, String> mapSFDCAdpointId = new map<Id, String>();
		map<Id, String> mapSFDCAdpointContactId = new map<Id, String>();
		for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
			osb.StagedAccounts[i].apID__c ='apID '+ string.valueOf(i); // Accounts
			mapSFDCAdpointId.put(osb.StagedAccounts[i].SF_Account_Id__c, 'apID '+ string.valueOf(i));
		}
		for(integer i = 0; i < osb.StagedContacts.size(); i++ ){
			osb.StagedContacts[i].apID__c ='apID '+ string.valueOf(i); // Contacts
			mapSFDCAdpointContactId.put(osb.StagedContacts[i].SF_Contact_Id__c, 'apID '+ string.valueOf(i));
		}
			
		// ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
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

		// Check IDs in Adpoint Stage Account
		for(Adpoint_Stage_Account__c objASA : [select Id, SF_Account_Id__c, apID__c from Adpoint_Stage_Account__c where SF_Account_Id__c IN : lstAccount]){
			system.assertEquals(mapSFDCAdpointId.get(objASA.SF_Account_Id__c), objASA.apID__c ,'Ids are not same in Adpoint Stage Account');
		}
		
		// Check IDs in Sales Force	Accounts
		for(Account objASA : [select Id, Adpoint_Id__c from Account where id IN : lstAccount]){
			system.assertEquals(mapSFDCAdpointId.get(objASA.Id), objASA.Adpoint_Id__c ,'Ids are not same in Salesforce');
		}
		
		// Check IDs in Adpoint Stage Contacts
		for(Adpoint_Stage_Contact__c objASA : [select Id, SF_Contact_Id__c, apID__c from Adpoint_Stage_Contact__c where SF_Contact_Id__c IN : lstCont]){
			system.assertEquals(mapSFDCAdpointContactId.get(objASA.SF_Contact_Id__c), objASA.apID__c ,'Ids are not same in Adpoint Stage Contact');
		}
		
		// Check IDs in Sales Force	Contacs
		for(Contact objASA : [select Id, Adpoint_Id__c from Contact where id IN : lstCont]){
			system.assertEquals(mapSFDCAdpointContactId.get(objASA.Id), objASA.Adpoint_Id__c ,'Ids are not same in Salesforce');
		}
		
		
		system.debug(loggingLevel.Error, '	SOQL positiveUnitTest() StopTest:' + limits.getQueries());	
		Test.stopTest();
		
		system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() END TEST:' + limits.getQueries());
	} // positiveUnitTest()
		
	/**
	 * The purpose of this test method is to cover specific piece of code and assert some nuances in AdPoint_FieldHelper functionality 
	 */
	static testMethod void CodeCoverage() {
		// Create new Account
		for(integer i = 0; i < 1; i++){
		lstAccount.add(new Account(
					Name='Test Acc '+ string.valueOf(i),
					Validated_Account__c = true
					));
		}
		insert lstAccount;
		
		// Create new Contacts
		for(integer i = 0; i < bulkSize; i++){
		lstCont.add(new Contact(
					AccountId = lstAccount[0].id,
					LastName='Test Acc '+ string.valueOf(i),
					Email = 'jj'+ String.ValueOf(i) + '@example.com' //2016-Oct-07	Alzbeta Sarnikova: added value of i
					));
		}
			
		for(integer i = 0; i < bulkSize; i++){
			lstCont[i].MailingStreet = 'MailingStreet.'+string.valueOf(i)+'\n MailingStreet.'+string.valueOf(i)+'\n MailingStreet.'+string.valueOf(i);
			lstCont[i].OtherStreet = 'OtherStreet.'+string.valueOf(i)+'\n OtherStreet.'+string.valueOf(i)+'\n OtherStreet.'+string.valueOf(i);
		}
		
		lstCont[0].MailingStreet = null;
		lstCont[0].OtherStreet = null;
		
		lstCont[1].MailingStreet = '\n';
		lstCont[1].OtherStreet = '\n';
		
		lstCont[2].MailingStreet = '';
		lstCont[2].OtherStreet = '';
		
		system.Test.startTest();
        	insert lstCont;
        system.Test.stopTest();
	        
        list<Contact> contactToAssert = [SELECT Id, Name, Adpoint_Address1_Line1__c, Adpoint_Address1_Line2__c, AdPoint_Address1_Line3__c,
        													 AdPoint_Address2_Line1__c, AdPoint_Address2_Line2__c, AdPoint_Address2_Line3__c 
        									FROM Contact 
        										WHERE Id IN :lstCont];
        integer counter = 0;
        for(Contact cont :contactToAssert){
	        		
        	if(cont.Id == lstCont[0].Id){
        		system.assertEquals(null, cont.Adpoint_Address1_Line1__c, 'We are expecting Adpoint_Address1_Line1__c will be empty.');
        		system.assertEquals(null, cont.Adpoint_Address1_Line2__c, 'We are expecting Adpoint_Address1_Line2__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address1_Line3__c, 'We are expecting AdPoint_Address1_Line3__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line1__c, 'We are expecting AdPoint_Address2_Line1__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line2__c, 'We are expecting AdPoint_Address2_Line2__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line3__c, 'We are expecting AdPoint_Address2_Line3__c will be empty.');
        		continue;
        	}else if(cont.Id == lstCont[1].Id){
        		system.assertEquals(null, cont.Adpoint_Address1_Line1__c, 'We are expecting Adpoint_Address1_Line1__c will be empty.');
        		system.assertEquals(null, cont.Adpoint_Address1_Line2__c, 'We are expecting Adpoint_Address1_Line2__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address1_Line3__c, 'We are expecting AdPoint_Address1_Line3__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line1__c, 'We are expecting AdPoint_Address2_Line1__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line2__c, 'We are expecting AdPoint_Address2_Line2__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line3__c, 'We are expecting AdPoint_Address2_Line3__c will be empty.');
        		//continue;
        	}else if(cont.Id == lstCont[2].Id){
        		system.assertEquals(null, cont.Adpoint_Address1_Line1__c, 'We are expecting Adpoint_Address1_Line1__c will be empty.');
        		system.assertEquals(null, cont.Adpoint_Address1_Line2__c, 'We are expecting Adpoint_Address1_Line2__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address1_Line3__c, 'We are expecting AdPoint_Address1_Line3__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line1__c, 'We are expecting AdPoint_Address2_Line1__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line2__c, 'We are expecting AdPoint_Address2_Line2__c will be empty.');
        		system.assertEquals(null, cont.AdPoint_Address2_Line3__c, 'We are expecting AdPoint_Address2_Line3__c will be empty.');
        		//continue;
        	}else{
        		system.debug(loggingLevel.ERROR, 'cont: ' + cont + 'lstCont[0].Id: '+ lstCont[0].Id + 'counter' + counter);
        		system.assert(cont.Adpoint_Address1_Line1__c.contains('MailingStreet.'), 'We are expecting that correct string value will be returned, but it was not.');
        		system.assert(cont.Adpoint_Address1_Line2__c.contains('MailingStreet.'), 'We are expecting that correct string value will be returned, but it was not.');
        		system.assert(cont.AdPoint_Address1_Line3__c.contains('MailingStreet.'), 'We are expecting that correct string value will be returned, but it was not.');
        		system.assert(cont.AdPoint_Address2_Line1__c.contains('OtherStreet.'), 'We are expecting that correct string value will be returned, but it was not.');
        		system.assert(cont.AdPoint_Address2_Line2__c.contains('OtherStreet.'), 'We are expecting that correct string value will be returned, but it was not.');
        		system.assert(cont.AdPoint_Address2_Line3__c.contains('OtherStreet.'), 'We are expecting that correct string value will be returned, but it was not.');
        	}
        	counter ++;
	      }
	} // CodeCoverage()
}