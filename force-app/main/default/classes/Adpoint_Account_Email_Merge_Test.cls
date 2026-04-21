/**
* This class contains unit tests for validating the behavior of
* ’Adpoint_Account_Email_Merge.trigger’ trigger.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-feb-10
*/
@isTest(seeAllData = false)
private class Adpoint_Account_Email_Merge_Test{
	static list<Account> lstDuplicates = new list<Account>();
	static Account master;
	static integer numOf = 2;
	static AdPoint_Configuration__c conf;
	static date thisDay = system.date.today();
	static boolean useMultipleCurrencies = true;//AdPoint_Util.isMultiCurrencyOrganizationSetToTrue();

	/**
	* The purpose of this method is to create test data.
	* Create duplicate accounts, which will be merged with one master account and create custom setting for e-mail notification about merge to specified users.
	*/
	/*@testSetup*/ static void createTestData() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		// Create Duplicate Accounts
		for(integer i = 0; i < numOf; i++){
			lstDuplicates.add(new Account(Non_Profit_Making__c = true,
			// To create duplicates of accounts it is enough to set only Name and CurrencyIsoCode
						Name='Test Acc '+ string.valueOf(i),
						//CurrencyIsoCode = AdPoint_Util.getCorporateCurrency(),
						Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId()
						)); // GBP
		}
		insert lstDuplicates;

		// Create one Master Account
		master = new Account(Name='Test Acc', Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId());
		insert master;

		// Create Custom Setting related to send e-mail
		 conf = new AdPoint_Configuration__c(Name = 'AdPoint Configuration',
											Account_Merge_Notify__c = 'test@example.com',
											Service_Account_Name__c = 'adpoint.sync@example.com');
		insert conf;
	}//Create TestData

	/**
	* The purpose of this unit test is to test the POSITIVE behavior of trigger 'Adpoint_Account_Email_Merge.trigger' and verify that the expected behavior occurs through expected permutation.
	* Scenario:
	* Merge an existing duplicate accounts into a one master account where notification e-mail address is correctly set in Custom settings.
	* Expected results:
	* After success merge duplicate accounts with one master account the e-mail will be sent to specified address in AdPoint_Configuration__c custom settings.
	* If merge is unsuccessful notification will by displayed in application log
	*/
	static testMethod void positiveUnitTest() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		//Create TestData
		createTestData();

		lstDuplicates[0].Adpoint_Id__c = null;
		update lstDuplicates;
		system.debug(LoggingLevel.Error, 'lstDuplicates' + lstDuplicates);

		// Merge duplicates accounts into Master Account
		Database.MergeResult[] results = Database.merge(master, lstDuplicates, false);
		for(Database.MergeResult res : results) {
			// Merge was success and e-mail was sent to specified address in AdPoint_Configuration__c custom setting
    		if (res.isSuccess()) {
    			system.assertEquals(2, Adpoint_Test_Helper.notifyEmails.size());
    		}
    		else {
            	system.assert(false,'Merge was not successful: '+res);
    		}
		}
	}

	/**
	* The purpose of this unit test is to test the NEGATIVE behavior of trigger 'Adpoint_Account_Email_Merge.trigger' and verify that the error messages are correctly prouduced.
	* Scenario:
	* Create TestData, update AdPoint_Configuration__c where e-mail address is set to NULL and merge an existing duplicate accounts into a one master account.
	* Expected results:
	* After test the duplicate accounts will be merge into master account and e-mail will be sent to specified address in trigger Adpoint_Account_Email_Merge.
	*/
	static testMethod void negativeUnitTest() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		//Create TestData
		createTestData();

		Test.startTest();
		AdPoint_Configuration__c new_conf = new AdPoint_Configuration__c(id = conf.id ,
														Account_Merge_Notify__c = null);
		// Update e-mail address in AdPoint_Configuration__c on NULL
        update new_conf;

		// Merge accounts into master
		Database.MergeResult[] results = Database.merge(master, lstDuplicates, false);
		for(Database.MergeResult res : results) {
		  	if (res.isSuccess()) {
        		//system.assertEquals(2, Adpoint_Test_Helper.notifyEmails.size());
    		}
    		else {
			  	for(Database.Error err : res.getErrors()) {
			  		// Error message
	                system.debug(err.getStatusCode() + ': ' + err.getMessage());

	        	}
        		system.assert(false,'Merge was not successful: '+res);
    		}
		}
		Test.stopTest();
	}

	/**
	* The purpose of this unit test is to test the NEGATIVE behavior of trigger 'Adpoint_Account_Email_Merge.trigger' and verify that the error messages are correctly prouduced.
	* Scenario:
	* Create testData, update AdPoint_Configuration__c with an invalid e-mail address.
	* Then merge existing duplicate accounts into a master account where e-mail adress was Invalid.
	* Expected results:
	* After test the duplicate accounts will not be merge into master account and e-mail will not be sent to specified address in AdPoint_Configuration__c, because e-mail address is invalid and trigger Adpoint_Account_Email_Merge catch these error
	*/
	static testMethod void negativeTest02() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		//Create TestData
		createTestData();

		AdPoint_Configuration__c new_conf = new AdPoint_Configuration__c(id = conf.id ,
														Account_Merge_Notify__c = 'j.j@¥');
		// Update e-mail address in AdPoint_Configuration__c on NULL
        update new_conf;

		Test.startTest();

		string errorMessage = '';

		// Merge accounts into master
		Database.MergeResult[] results = Database.merge(master, lstDuplicates, false);
		for(Database.MergeResult res : results) {
		  	if (res.isSuccess()) {
		  		// Merge was success
        		system.assert(false,'Merge was successful what is wrong (e-mail address is invalid ): '+res);

    		}
    		else {
		  		for(Database.Error err : res.getErrors()) {
    			errorMessage += err.getMessage();
            	System.debug(err.getStatusCode() + ': ' + err.getMessage());
        		}
        	system.assert(true,'Merge was not successful');
        	// we are expecting that e-mail won't be sent
        	system.assert((Adpoint_Test_Helper.notifyEmails == null || Adpoint_Test_Helper.notifyEmails.size() == 0),'SingleEmailMessage was unexpectedly populated: '+res );
    		system.assert(errorMessage.contains('Invalid to address :'),'Invalid e-mail address not detected: '+res);
    		}
		}
		Test.stopTest();
	}

	/**
	* The purpose of this unit test is to test the NEGATIVE behavior of trigger 'Adpoint_Account_Email_Merge.trigger' and verify that the error messages are correctly prouduced.
	* Scenario:
	* Create testData and then we deleted Accounts without merge.
	* Expected result:
	* We are expecting that e-mail will not be sent to specified address in AdPoint_Configuration__c custom settings and error message will be displayed in application log.
	*/
	static testMethod void negativeTest03() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		//Create TestData
		createTestData();

		Test.startTest();

		// Delete Duplicates
		delete lstDuplicates;

		// we are expecting that e-mail won't be sent
        //system.assert((Adpoint_Test_Helper.notifyEmails == null || Adpoint_Test_Helper.notifyEmails.size() == 0),'SingleEmailMessage was unexpectedly populated' );

    	Test.stopTest();
    }
    /**
	* The purpose of this unit test is to test the NEGATIVE behavior of trigger 'Adpoint_Account_Email_Merge.trigger' and verify that the error messages are correctly prouduced.
	* Scenario:
	* Create testData and then we deleted Accounts without merge.
	* Expected result:
	* We are expecting that e-mail will not be sent to specified address in AdPoint_Configuration__c custom settings and error message will be displayed in application log.
	*/
	static testMethod void negativeTest04() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		//Create TestData
		createTestData();

		lstDuplicates[0].Adpoint_Id__c = null;
		update lstDuplicates;

		Test.startTest();

		// Delete Duplicates
		delete lstDuplicates;

		// we are expecting that e-mail won't be sent
        //system.assert((Adpoint_Test_Helper.notifyEmails == null || Adpoint_Test_Helper.notifyEmails.size() == 0),'SingleEmailMessage was unexpectedly populated' );

    	Test.stopTest();
    }

	/**
	* The purpose of this unit test is to test the NEGATIVE behavior of trigger Adpoint_Account_Email_Merge and verify that the error messages are correctly prouduced.
	* Scenario: Create testData and update AdPoint_Configuration__c where Account_Merge_Notify__c was invalid e-mail address.
	* Expected result:
	* After unsuccessful test we are expecting that e-mail won't be sent to specified address in AdPoint_Configuration__c custom settings and error message will be displayed in application log.
	*/
	static testMethod void negativeTest05() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		//Create TestData
		createTestData();

			AdPoint_Configuration__c new_conf = new AdPoint_Configuration__c(id = conf.id ,
														Account_Merge_Notify__c = 'j.j@¥');
		// Update e-mail address in AdPoint_Configuration__c
        update new_conf;

		Test.startTest();

		string errorMessage = '';

		Adpoint_Test_Helper.myTestrun = 1;

		// Merge accounts into master
		Database.MergeResult[] results = Database.merge(master, lstDuplicates, false);
		for(Database.MergeResult res : results) {
		  	// Merge was success
			if (res.isSuccess()) {
				system.assert(false,'Merge was successful: '+res);
    		}
    		else {
		  		for(Database.Error err : res.getErrors()) {
    			errorMessage += err.getMessage();
            	System.debug(err.getStatusCode() + ': ' + err.getMessage());
        		}
        	// we are expecting that e-mail won't be sent
        	system.assert((Adpoint_Test_Helper.notifyEmails == null || Adpoint_Test_Helper.notifyEmails.size() == 0),'SingleEmailMessage was unexpectedly populated: '+res );
    		system.assert(errorMessage.contains('Invalid to address :'),'invalid e-mail address not detected: '+res);
    		}
		}

		Test.stopTest();
	}

	/*
	* The purpose of this unit test is to test the NEGATIVE behavior of trigger 'Adpoint_Account_Email_Merge.trigger' and verify that the error messages are correctly prouduced.
	* Scenario:
	* Create testData and update AdPoint_Configuration__c where Account_Merge_Notify__c was invalid e-mail address and correct the e-mail address.
	* Then merge existing duplicate accounts into a master account where e-mail adress was Invalid.
	* Expected results:
	* After unsuccess merge, the duplicate accounts will not merge into master account and e-mail will not be sent to specified addresses in AdPoint_Configuration__c custom settings, because e-mail addresses is invalid and trigger Adpoint_Account_Email_Merge catch these errors and error message will be displayed in application log.
	*/
	static testMethod void testMixData() {
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		//Create TestData
		createTestData();

		lstDuplicates[0].Adpoint_Id__c = null;
		update lstDuplicates;

		master.Adpoint_Id__c = null;
		update master;

		AdPoint_Configuration__c new_conf = new AdPoint_Configuration__c(id = conf.id ,
													Account_Merge_Notify__c = ', ,jana.cechova@example.com,j.j,¥');

		// Update Custom Setting on Invalid address
        update new_conf;

		Test.startTest();

		string errorMessage = '';
		// Merge accounts into master
		Database.MergeResult[] results = Database.merge(master, lstDuplicates, false);
		for(Database.MergeResult res : results) {
		  	// Merge was success
			if (res.isSuccess()) {
				system.assert(false,'Merge was successful what is wrong (e-mail address is invalid ): '+res);
    		}
    		else {
		  		for(Database.Error err : res.getErrors()) {
    			errorMessage += err.getMessage();
            	System.debug(err.getStatusCode() + ': ' + err.getMessage());
        		}
        	// we are expecting that e-mail won't be sent
        	system.assert((Adpoint_Test_Helper.notifyEmails == null || Adpoint_Test_Helper.notifyEmails.size() == 0),'SingleEmailMessage was unexpectly populated: '+res );
    		system.assert(errorMessage.contains('Invalid to address :'),'invalid e-mail address not detected: '+res);
    		}
		}

		Test.stopTest();
	}
}