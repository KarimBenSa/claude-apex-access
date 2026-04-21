/**
* This class contains unit tests for validating the behavior of AdPoint_Sync_Account_Trigger trigger.
* @autor Jana Cechova
* Created: February 23, 2015
*/
@isTest(seeAllData = false)
private class AdPoint_Sync_Account_test {
	static list<Account> lstAccount = new list<Account>();
	static integer bulkSize = 4;
	//static date thisDay = system.date.today();
	// Access synchUser's user 
	static User synchUser = [Select Id, Username FROM User WHERE Name='adpoint.sync' limit 1][0];
		
	/**
	 * The purpose of this method is to create test data.
	 * @see              
	 * @param     
	 * @return     
	 */
	@TestSetup
	static void createTestData() {
		// Create and insert Custom Setting to Adpoint_Configuration__c 
		insert new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
										Service_Account_Name__c = synchUser.Username, 
										SF_org_name_sync_field__c = 'apExternalID2__c', //2016-Oct-10	Alzbeta Sarnikova: added line in custom settings
										Accounts_Per_Batch__c = 201);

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
			)
		};
		//AdPoint_Test_Helper.CreateFieldMappingData();
	}
	static void generateAccounts() {
		// Create new Accounts
		for(integer i = 0; i < bulkSize; i++){
			lstAccount.add(
				new Account(
					Name='Test Acc '+ string.valueOf(i)
				)
			);
		}
	}//createTestData

	/**
	* The purpose of this unit test is to test the POSITIVE behavior of AdPoint_Sync_Account trigger and verify that the expected behavior occurs through expected permutation.
	* Scenario: 
	*		1. 	a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.
	*			b) Update Validated_Account__c in all new Accounts to true.
	* If the value in Validated_Account__c is set to TRUE, value in Adpoint_Sync_due__c is set automatically from trigger to value TRUE.
	*			c) Synchronization under synchUser.
	*		2. 	a) Update Accounts without change. The value Validated_Account__c is automatically set  from triger to value true.
	* After successfull test the value is set in Validated_Account__c on true, trigger will change the value of field Adpoint_Sync_due__c from false to true and after synchronization the value of Adpoint_Sync_due__c will be set back to value false.
	* If AdPoint_Never_Sync__c is set to true, synchronization will never occour, even if Validated_Account__c is set to true.
	*/
	static testMethod void positiveUnitTest() {
		/* 1. a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.*/
		bulkSize = 1;
		generateAccounts();
		for(Account acc :lstAccount){
	  		acc.Validated_Account__c = true;
		}
		insert lstAccount;
	
		// Mapping te

		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();
	
		/* 1. b) Update Validated_Account__c in all new Accounts to true. */	
		//for(Account acc :lstAccount){
	 // 		acc.Validated_Account__c = true;
		//}
		//update lstAccount;	
			
		// If the value in Validated_Account__c is set to TRUE, value in Adpoint_Sync_due__c is set automatically from trigger to value TRUE. 
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c.');
			system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Accounts have false in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(false,updateAccount.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
		}

		AdpointIntegrationServices.OutboundSyncBatch osb;
		map<Id, String> mapSFDCAdpointId = new map<Id, String>();
		/* 1. c) Synchronization under synchUser. */    
		system.runAs(synchUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		//}
			// Mapping SFDCA id 
			for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
				osb.StagedAccounts[i].apID__c ='apID '+ i;
				mapSFDCAdpointId.put(osb.StagedAccounts[i].SF_Account_Id__c, 'apID '+i);
			}
			system.assertEquals(mapSFDCAdpointId.size(), bulkSize ,'Not allstage account are in map');
				
			//system.debug(Logginglevel.Error, osb);
			system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
			system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error: '+osb.StagedAccounts[0].Error_Info__c);
			system.assertEquals(bulkSize, osb.StagedAccounts.size(), 'Integration batch does not contains '+bulksize+' StagedAccounts.');
			system.assertEquals(0, osb.StagedContacts.size(), 'Integration batch does not contain 0 StagedContacts.');
			system.assertEquals(0, osb.StagedOpportunities.size(), 'Integration batch does not contain 0 StagedOpportunities.');
			system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
			
			// ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
		//system.runAs(synchUser){
			AdpointIntegrationServices.ConfirmBatch(osb);
		}	
		
		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() StopTest:' + limits.getQueries());	
		Test.stopTest();
	
		// Check IDs in Adpoint Stage Account
		for(Adpoint_Stage_Account__c objASA : [select Id, SF_Account_Id__c, apID__c from Adpoint_Stage_Account__c where SF_Account_Id__c IN : lstAccount]){
			system.assertEquals(mapSFDCAdpointId.get(objASA.SF_Account_Id__c), objASA.apID__c ,'Ids is not same in Adpoint Stage Account');
		}
			
		// Check IDs in Sales Force	
		for(Account objASA : [select Id, Adpoint_Id__c from Account where id IN : lstAccount]){
			system.assertEquals(mapSFDCAdpointId.get(objASA.Id), objASA.Adpoint_Id__c ,'Ids is not same in Salesforce');
		}
		
		// Check values after synchronization
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
			system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(false,updateAccount.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
		}
		
		/* 2. a) Update Accounts without change. The value Validated_Account__c is automatically set  from triger to value true. */
		update lstAccount;
			
		// If the value in Validated_Account__c is set to TRUE, value in Adpoint_Sync_due__c is set automatically from trigger to value TRUE. 
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
			system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(false,updateAccount.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
		}
				
		/* 2. b) Synchronization under synchUser. */    
		system.runAs(synchUser){
			AdpointIntegrationServices.CreatePendingSyncBatch();
		}
		// Check values
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
			system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(false,updateAccount.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
		}
		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest() END test: ' + limits.getQueries());	
	} // positiveUnitTest()
	
	/**
	* The purpose of this unit test is to test the POSITIVE behavior of AdPoint_Sync_Account trigger and verify that the expected behavior occurs through expected permutation.
	* Scenario: 
	*		1. 	a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true.
	*			b) Update Validated_Account__c in all Accounts to true.
	*			c) Synchronization under synUser.
	*			d) Update Validated_Account__c value on true and AdPoint_Never_Sync__c value set to false.
	*			e) Synchronization under synUser. After successfull test the value is set in Validated_Account__c on true, trigger will change the value of field Adpoint_Sync_due__c from false to true and after synchronization the value of Adpoint_Sync_due__c will be set back to value false.
	* After successfull test the value is set in Validated_Account__c on true, trigger will change the value of field Adpoint_Sync_due__c from false to true and after synchronization the value of Adpoint_Sync_due__c will be set back to value false.
	* If AdPoint_Never_Sync__c is set to true, synchronization will never occour, even if Validated_Account__c is set to true.
	*/	
	static testMethod void positiveUnitTest1() {
		/* 1.a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true.*/
		generateAccounts();
		/* 1.b) Update Validated_Account__c in all Accounts to true.*/
		for(Account acc :lstAccount){
		  	acc.Validated_Account__c = true;
		  	acc.AdPoint_Never_Sync__c = true;
		}
		insert lstAccount;

		//Field M
	
		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest1() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();
					
		//AdpointIntegrationServices.OutboundSyncBatch osb;
		
		// Check values
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
			system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(true,updateAccount.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
		}
			
		/* 1.c) Synchronization under synUser.*/
		system.runAs(synchUser){
			AdpointIntegrationServices.ConfirmBatch(null);
		}
		Test.stopTest();
		// Check values
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
			system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(true,updateAccount.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
		}
	}
	
	static testMethod void positiveUnitTest1_cont() {
		/* 1.a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true.*/
		bulksize = 100;
		generateAccounts();
		/* 1.d) Update Validated_Account__c value on true and AdPoint_Never_Sync__c value set to false. */ 	
		for(Account acc :lstAccount){
		  	acc.Validated_Account__c = true;
		  	acc.AdPoint_Never_Sync__c = false;
		}
		insert lstAccount;

		Test.startTest();		
		// Check values
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
			system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Accounts have false in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(false,updateAccount.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
		}
		/* 1.e) Synchronization under synUser.*/ 
		//AdpointIntegrationServices.OutboundSyncBatch osb;  
		system.runAs(synchUser){
			//osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			AdpointIntegrationServices.ConfirmBatch(AdpointIntegrationServices.CreatePendingSyncBatch());
		}
			
		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest1() StopTest:' + limits.getQueries());	
		Test.stopTest();
	
		// ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
		//system.runAs(synchUser){
		//	AdpointIntegrationServices.ConfirmBatch(osb);
		//}
		// Check values (Stay TRUE)
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
		system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
		system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
		system.assertEquals(false,updateAccount.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
		}
		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest1() END test: ' + limits.getQueries());
	} // positiveUnitTest1()
		
	/**
	* The purpose of this unit test is to test the POSITIVE behavior of AdPoint_Sync_Account trigger and verify that the expected behavior occurs through expected permutation.
	* Scenario: 
	*		1. 	a) Create new Accounts with Validated_Account__c = false, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c set = true.
	*			b) Update AdPoint_Never_Sync__c in all Accounts to true.
	*			c) Synchronization under synUser.
	*			d) Update Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c set = true.
	*			e) Synchronization under synchUser.
	* After successfull test the value is set in Validated_Account__c on true, trigger will change the value of field Adpoint_Sync_due__c from false to true and after synchronization the value of Adpoint_Sync_due__c will be set back to value false.
	* If AdPoint_Never_Sync__c is set to true, synchronization will never occour, even if Validated_Account__c is set to true.
	*/
	static testMethod void positiveUnitTest2() {
		/* 1.a) Create new Accounts with Validated_Account__c = false, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c set = true. */
		generateAccounts();
		/* 1.b) Update AdPoint_Never_Sync__c in all Accounts to true. */
		for(Account acc :lstAccount){
			acc.Validated_Account__c = true;
		  	acc.AdPoint_Never_Sync__c = true;
		}
		insert lstAccount;
		
		//Field M	
			
		//AdpointIntegrationServices.OutboundSyncBatch osb;
			
		/* Values before Sync : Validated_Account__c = false, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true. */
		
		///* 1.c) Synchronization under synUser. */
		//system.runAs(synchUser){
		//	AdpointIntegrationServices.ConfirmBatch(null);
		//}
		// Check values 
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have true in Validated_Account__c. ');
			system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have false in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(true,updateAccount.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
		}

		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest2() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();
				
		/* Values after update: Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true.*/
		
		/* 1.e) Synchronization under synchUser. */
		system.runAs(synchUser){
			AdpointIntegrationServices.CreatePendingSyncBatch();
		}
			
		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest2() StopTest:' + limits.getQueries());	
		Test.stopTest();
		
		// Check values 
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
			system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
			system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
			system.assertEquals(true,updateAccount.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
		}
			
		// ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
		system.runAs(synchUser){
			AdpointIntegrationServices.ConfirmBatch(AdpointIntegrationServices.CreatePendingSyncBatch());
		}	
		/* Value, which expected Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true */
		// Check values
		for(Account updateAccount: [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
		system.assertEquals(true,updateAccount.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
		system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
		system.assertEquals(true,updateAccount.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
		}
		//system.debug(loggingLevel.Error, 'SOQL positiveUnitTest2() END test: ' + limits.getQueries());	
	}
	
	/**
	* The purpose of this unit test is to test the POSITIVE behavior of AdPoint_Sync_Account trigger and verify that the expected behavior occurs through expected permutation.
	* Scenario: 
	*		1. 	a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.
	*			b) Half bulksize of Accounts have Validated_Account__c set to true.
	*			c) Synchronization under synUser.
	*		2.	a) Update 0-100 Accounts with values: Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false. For 101-202 Accounts set values to Validated_Account__c = false, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.
	*			b) Synchronization under synchUser.
	* 			c) Update 0-100 Accounts with values: Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true. For 101-202 Accounts set values to Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.
	*			d) Synchronization under synchUser.
	* After successfull test the value is set in Validated_Account__c on true, trigger will change the value of field Adpoint_Sync_due__c from false to true and after synchronization the value of Adpoint_Sync_due__c will be set back to value false.
	* If AdPoint_Never_Sync__c is set to true, synchronization will never occour, even if Validated_Account__c is set to true.
	*/	
	
	static testMethod void MixData() {
		generateAccounts();
        /* 1.b) Half bulksize of Accounts have Validated_Account__c set to true. */
        for (integer i=0; i < lstAccount.size(); i++){ 
        	lstAccount[i].Validated_Account__c = i >= (bulkSize/2) ? true : false;
        } 
        /* 1.a) a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.*/
        insert lstAccount;
        	        
		for (Account aci:[select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
       		if(aci.Validated_Account__c == true && aci.AdPoint_Never_Sync__c == false){
        		system.assertEquals(true,aci.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
				system.assertEquals(true,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}else{
				system.assertEquals(false,aci.Validated_Account__c,'Accounts have true in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}
        }

        //Field M
	        
        //system.debug(loggingLevel.Error, 'SOQL MixData() BEFORE startTest: ' + limits.getQueries());	
		Test.startTest();
         
		// ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
		system.runAs(synchUser){
			 /* Values For 0-100 Accounts: Validated_Account__c = false, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false. Values For 101-202 Accounts: Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.*/			
			/* 1.c) Synchronization under synUser. */
			AdpointIntegrationServices.OutboundSyncBatch osb = AdpointIntegrationServices.CreatePendingSyncBatch();
				
			// Mapping SFDCA id 
			for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
				osb.StagedAccounts[i].apID__c ='apID '+ string.valueOf(i);
			}

			system.assertEquals(osb.StagedAccounts.size(), bulkSize/2 ,'Not allstage account are in map');
			AdpointIntegrationServices.ConfirmBatch(osb);
		}
		Test.stopTest();

		for (Account aci:[select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
       		if(aci.Validated_Account__c == true && aci.AdPoint_Never_Sync__c == false){
        		system.assertEquals(true,aci.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}else{
				system.assertEquals(false,aci.Validated_Account__c,'Accounts have true in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}
        }
    }
	
	static testMethod void MixData_cont1() {
		generateAccounts();

	    /* 2.a) Update 0-100 Accounts with values: Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false. For 101-202 Accounts set values to Validated_Account__c = false, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false. */
        for (integer i=(0); i< (bulkSize/2); i++){ 
        	lstAccount[i].Validated_Account__c = true;
        } 
        // Half bulksize of Account have Validated_Account__c set to true
        for (integer i=(bulkSize/2); i< bulkSize; i++){ 
        	lstAccount[i].Validated_Account__c = false;
        }

		Test.startTest();

        insert lstAccount;
        //update lstAccount;
        
        //system.debug(loggingLevel.Error, 'SOQL MixData() END test: ' + limits.getQueries());

        //list <Account> insAccount = [select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount];
        for (Account aci:[select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
       		if(aci.Validated_Account__c == true){
        		system.assertEquals(true,aci.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
				system.assertEquals(true,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}else{
				system.assertEquals(false,aci.Validated_Account__c,'Accounts have true in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}
        }
        /* 2.b) Synchronization under synchUser. */    
		system.runAs(synchUser){
			AdpointIntegrationServices.CreatePendingSyncBatch();
		}
	    
	    Test.stopTest();
        	
		for (Account aci:[select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){
       		if(aci.Validated_Account__c == true){
        		system.assertEquals(true,aci.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}else{
				system.assertEquals(false,aci.Validated_Account__c,'Accounts have true in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}
        }
	}
        
    static testMethod void MixData_cont() {
		generateAccounts();

        /* 1.a) a) Create new Accounts with Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false.*/
        //insert lstAccount;  
	    /* 2.c) Update 0-100 Accounts with values: Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = true. For 101-202 Accounts set values to Validated_Account__c = true, Adpoint_Sync_due__c = false and AdPoint_Never_Sync__c = false. */
    	// Half bulksize of Account have Validated_Account__c and AdPoint_Never_Sync__c set to true
    	for (integer i=(0); i< (bulkSize/2); i++){ 
        	lstAccount[i].Validated_Account__c = true;
        	lstAccount[i].AdPoint_Never_Sync__c = true;
        } 
        // Second half bulksize of Account have Validated_Account__c set to true and AdPoint_Never_Sync__c set to false
        for (integer i=(bulkSize/2); i< bulkSize; i++){ 
        	lstAccount[i].Validated_Account__c = true;
        	lstAccount[i].AdPoint_Never_Sync__c = false;
        }
         Test.startTest();
        insert lstAccount; 
	                
         for (Account aci:[select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){//0-100 Accounts
       		if(aci.Validated_Account__c == true && aci.AdPoint_Never_Sync__c == true){
        		system.assertEquals(true,aci.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(true,aci.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
			}else if(aci.Validated_Account__c == true && aci.AdPoint_Never_Sync__c == false){// 101-202 Accounts
				system.assertEquals(true,aci.Validated_Account__c,'Accounts have true in Validated_Account__c. ');
				system.assertEquals(true,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}
        } 
        
        //system.debug(loggingLevel.Error, 'SOQL MixData() BEFORE Stoptest: ' + limits.getQueries());	
        Test.stopTest();
        
     	/* 2.d) Synchronization under synchUser, CreatePendingSyncBatch change true to false in  Adpoint_Sync_due__c. */   
     	AdpointIntegrationServices.OutboundSyncBatch osb;
		system.runAs(synchUser){
			osb = AdpointIntegrationServices.CreatePendingSyncBatch();
		}
       	
       	system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
		system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error.');
		system.assertEquals(bulkSize/2, osb.StagedAccounts.size(), 'Integration batch does not contains '+bulksize+' StagedAccounts.');
		system.assertEquals(0, osb.StagedContacts.size(), 'Integration batch does not contain 0 StagedContacts.');
		system.assertEquals(0, osb.StagedOpportunities.size(), 'Integration batch does not contain 0 StagedOpportunities.');
		system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
		        
		for (Account aci:[select Validated_Account__c, Adpoint_Sync_due__c, AdPoint_Never_Sync__c, id from Account where id IN : lstAccount]){//0-100 Accounts
       		if(aci.Validated_Account__c == true && aci.AdPoint_Never_Sync__c == true){
        		system.assertEquals(true,aci.Validated_Account__c,'Accounts have false in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(true,aci.AdPoint_Never_Sync__c,'Accounts have false in AdPoint_Never_Sync__c.');
			}else if(aci.Validated_Account__c == true && aci.AdPoint_Never_Sync__c == false){// 101-202 Accounts
				system.assertEquals(true,aci.Validated_Account__c,'Accounts have true in Validated_Account__c. ');
				system.assertEquals(false,aci.Adpoint_Sync_due__c,'Accounts have true in Adpoint_Sync_due__c, test is unsuccessful.');
				system.assertEquals(false,aci.AdPoint_Never_Sync__c,'Accounts have true in AdPoint_Never_Sync__c.');
			}//else if
        }//for
        //system.debug(loggingLevel.Error, 'SOQL MixData() END test: ' + limits.getQueries());
        
  //      system.runAs(synchUser){
		//	AdpointIntegrationServices.CreatePendingSyncBatch();
		//}//runAs
	}//MixData()
		
	/**
	 * The purpose of this test method is to cover specific piece of code and assert some nuances in AdPoint_FieldHelper functionality 
	 */
	static testMethod void CodeCoverage() {
		generateAccounts();

		for(integer i = 0; i < bulkSize; i++){
			lstAccount[i].BillingStreet = 'BillingStreet1.'+string.valueOf(i)+'\n BillingStreet2.'+string.valueOf(i)+'\n BillingStreet3.'+string.valueOf(i);
			lstAccount[i].ShippingStreet = 'ShippingStreet1.'+string.valueOf(i)+'\n ShippingStreet2.'+string.valueOf(i)+'\n ShippingStreet3.'+string.valueOf(i);
		}
		lstAccount[0].BillingStreet = null;
		lstAccount[0].ShippingStreet = null;
		lstAccount[1].BillingStreet = '\n';
		lstAccount[1].ShippingStreet = '\n';
		lstAccount[2].BillingStreet = '';
		lstAccount[2].ShippingStreet = '';
			
		system.Test.startTest();
        	insert lstAccount;
        system.Test.stopTest();
        
        //list<Account> accountsToAssert = ;
        //integer counter = 0;
        for(Account acct :[SELECT Id, Name, AdPoint_BillingAddress1__c, AdPoint_BillingAddress2__c, AdPoint_BillingAddress3__c, AdPoint_ShippingAddress1__c, AdPoint_ShippingAddress2__c, AdPoint_ShippingAddress3__c 
        									FROM Account 
        										WHERE Id IN :lstAccount]){
	        		
    	if(acct.Id == lstAccount[0].Id){
    		system.assertEquals(null, acct.AdPoint_BillingAddress1__c, 'We are expecting AdPoint_BillingAddress1__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_BillingAddress2__c, 'We are expecting AdPoint_BillingAddress2__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_BillingAddress3__c, 'We are expecting AdPoint_BillingAddress3__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress1__c, 'We are expecting AdPoint_ShippingAddress1__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress2__c, 'We are expecting AdPoint_ShippingAddress2__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress3__c, 'We are expecting AdPoint_ShippingAddress3__c will be empty.');
    		//continue;
    	}else if(acct.Id == lstAccount[1].Id){
    		system.assertEquals(null, acct.AdPoint_BillingAddress1__c, 'We are expecting AdPoint_BillingAddress1__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_BillingAddress2__c, 'We are expecting AdPoint_BillingAddress2__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_BillingAddress3__c, 'We are expecting AdPoint_BillingAddress3__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress1__c, 'We are expecting AdPoint_ShippingAddress1__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress2__c, 'We are expecting AdPoint_ShippingAddress2__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress3__c, 'We are expecting AdPoint_ShippingAddress3__c will be empty.');
    		//continue;
    	}else if(acct.Id == lstAccount[2].Id){
    		system.assertEquals(null, acct.AdPoint_BillingAddress1__c, 'We are expecting AdPoint_BillingAddress1__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_BillingAddress2__c, 'We are expecting AdPoint_BillingAddress2__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_BillingAddress3__c, 'We are expecting AdPoint_BillingAddress3__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress1__c, 'We are expecting AdPoint_ShippingAddress1__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress2__c, 'We are expecting AdPoint_ShippingAddress2__c will be empty.');
    		system.assertEquals(null, acct.AdPoint_ShippingAddress3__c, 'We are expecting AdPoint_ShippingAddress3__c will be empty.');
    		//continue;
    	}else{
    		//system.debug(loggingLevel.ERROR, 'acct: ' + acct + 'lstAccount[0].Id: '+ lstAccount[0].Id + 'counter' + counter);
    		system.assert(acct.AdPoint_BillingAddress1__c.contains('BillingStreet1.'), 'We are expecting that correct string value will be returned, but it was not.');
    		system.assert(acct.AdPoint_BillingAddress2__c.contains('BillingStreet2.'), 'We are expecting that correct string value will be returned, but it was not.');
    		system.assert(acct.AdPoint_BillingAddress3__c.contains('BillingStreet3.'), 'We are expecting that correct string value will be returned, but it was not.');
    		system.assert(acct.AdPoint_ShippingAddress1__c.contains('ShippingStreet1.'), 'We are expecting that correct string value will be returned, but it was not.');
    		system.assert(acct.AdPoint_ShippingAddress2__c.contains('ShippingStreet2.'), 'We are expecting that correct string value will be returned, but it was not.');
    		system.assert(acct.AdPoint_ShippingAddress3__c.contains('ShippingStreet3.'), 'We are expecting that correct string value will be returned, but it was not.');
    	}
    	//counter ++;
	   }
	}
}