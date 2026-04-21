/**
 * This class contains unit tests for validating the behavior of 'AdPoint_FieldHelper.cls'.
 * @autor Maros Sitko
 * Created: Jun 10, 2015
 */
@isTest(seeAllData = false)
private class AdPoint_FieldHelper_Test {
	static integer bulkSize = 200;
	//static integer numOf = 201;
	static list<Account> lstAccount = new list<Account>();
	// Access synchUser's user 
	static User synchUser = Adpoint_Test_Helper.buildSyncUser();

/**
 * The purpose of this method is to create test data.
 */
	/*@testSetup*/ static void CreateTestData() {
            // Create and insert Custom Setting to Adpoint_Configuration__c 
			AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
											Service_Account_Name__c = synchUser.Username, 
											Accounts_Per_Batch__c = bulkSize);
        	insert conf;
            
			// Create new Accounts
			for(integer i = 0; i < bulkSize; i++){
			lstAccount.add(new Account(
						Name='Test Acc '+ string.valueOf(i)
						));
			}
		}//CreateTestData
   
/**
 * The purpose verify that the expected behavior occurs through expected permutation.
 * Scenario: 
 * --------------------------------------------------------------------------------------------------------------------------------------------------------------
 * 1. a) Call the getLineFromTextArea() method with not empty string (Test\nPass) textArea parameter and where rowNum is set to 1.
 * Expectations: Returned value should be string "Test".
 * --------------------------------------------------------------------------------------------------------------------------------------------------------------
 * 2. a) all the getLineFromTextArea() method with not empty string (Test\nPass) textArea parameter and where rowNum is set to 2.
 * Expectations: Returned value should be string "Pass".
 * --------------------------------------------------------------------------------------------------------------------------------------------------------------
 */
	static testmethod void positiveUnitTest() {
        //CreateTestData();
       
        system.Test.startTest();

		/*===========================================---------------    1. a)  ---------------===========================================*/
		//positive 1
	    string retValPositive1 = AdPoint_FieldHelper.getLineFromTextArea('Test\nPass',1);
	    
	    string retValPositive2 = AdPoint_FieldHelper.getLineFromTextArea('Test\nPass',2);

		system.Test.stopTest();
		
		system.assertEquals('Test', retValPositive1, 'We are expecting that correct string value will be returned, but it was not.');
		system.assertEquals('Pass', retValPositive2, 'We are expecting that correct string value will be returned, but it was not.');
		
	}//positiveUnitTest
   
   
/**
 * The purpose of this unit test is to test the NEGATIVE behavior/case of AdPoint_FieldHelper and verify that the expected value is correctly returned.
 * --------------------------------------------------------------------------------------------------------------------------------------------------------------
 * 1. a) Call the getLineFromTextArea() method with NULL textArea parameter.
 * Expectations: Empty string '' is returned
 * --------------------------------------------------------------------------------------------------------------------------------------------------------------
 * 2. a) Call the getLineFromTextArea() method with textArea parameter where rowNum is set to 0. This will invoke an error.
 * Expectations: Empty string '' is returned
 * --------------------------------------------------------------------------------------------------------------------------------------------------------------
 */
	static testmethod void negativeUnitTest() {
        //CreateTestData();
       
        system.Test.startTest();
		/*===========================================---------------    1. a)   ---------------===========================================*/
		//negative 1
	    string retValNegative1 = AdPoint_FieldHelper.getLineFromTextArea(null,0);
		
		/*===========================================---------------    2. a)   ---------------===========================================*/
		//negative 2
	    string retValNegative2 = AdPoint_FieldHelper.getLineFromTextArea('test',0);

		system.Test.stopTest();
	    
	    system.assertEquals('', retValNegative1, 'We are expecting that returned value will be emtpy string \'\'');
		system.assertEquals('', retValNegative2, 'We are expecting that returned value will be emtpy string \'\'');

	}//negativeUnitTest
}