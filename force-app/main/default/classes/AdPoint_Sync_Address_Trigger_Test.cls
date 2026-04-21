/** 
 * This class contains unit tests for validating the behavior of Trigger AdPoint_Sync_Address_Trigger
 *
 * @autor Karol Macak (ccanalyst@cassacloud.com)
 * Created: 25.09.2018
 */
  
@isTest
private class AdPoint_Sync_Address_Trigger_Test {
    
    final static Integer NUM_OF_BULK = 201;
    private static Integer numOfAddresses = 1;
    private static Integer numOfAccts = 1;
    private static list<Account> lstAccts = new list<Account>(); 
    private static list<Adpoint_Address__c> lstAddresses = new list<Adpoint_Address__c>();


    /**
    * The purpose of this method is to create test data.
    */
    private static void createTestData(){

        // Create Account
        for (Integer i = 0; i < numOfAccts; i++) {
            lstAccts.add(new Account(
                Name = 'Test'+ String.valueOf(i),
                validated_account__c = true
            ));
        }
    insert lstAccts;

        // Create Adpoint_Address__c
        for (Integer i = 0; i < numOfAddresses; i++) {
            lstAddresses.add(new Adpoint_Address__c(
                Account__c = lstAccts[0].Id,
                City__c = 'test city' + String.valueOf(i),
                Country__c = 'test country',
                Street1__c = 'Line 1' 
            ));
        }

    }

    /**
    * The purpose of this method is to test functionality of AdPoint_Sync_Address_Trigger Trigger,
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data, insert created data to fire trigger. Check behaviour of trigger.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * Expectations: We expected trigger will succesfully split up the Street Addresses into single lines.      
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */

    @isTest static void testPositiveInsert(){
        String testingMethodName = 'testPositiveInsert';

        // CREATE TEST DATA
        createTestData();

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            insert lstAddresses;
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Address__c> lstAddressesToAssert = [SELECT Street1__c,Country__c,Account__r.Adpoint_Sync_Due__c,Account__r.validated_account__c FROM Adpoint_Address__c];
        system.AssertEquals(numOfAddresses, lstAddressesToAssert.size(), 'We expected different number of Adpoint_Address__c.');
        
        system.AssertEquals('Line 1', lstAddressesToAssert[0].Street1__c, 'We expected different value for Street1__c.');
        system.AssertEquals('test country', lstAddressesToAssert[0].Country__c, 'We expected different value for Country__c.');
        system.AssertEquals(lstAddressesToAssert[0].Account__r.validated_account__c, lstAddressesToAssert[0].Account__r.Adpoint_Sync_Due__c, 'We expected different value for Adpoint_Sync_Due__c.');

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testPositiveInsert
    
    /**
    * The purpose of this method is to test functionality of AdPoint_Sync_Address_Trigger Trigger,
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data, insert created data, update data to fire trigger. Check behaviour of trigger.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * Expectations: We expected trigger will succesfully split up the Street Addresses into single lines and update record.      
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */

    @isTest static void testPositiveUpdate(){
        String testingMethodName = 'testPositiveUpdate';

        // CREATE TEST DATA
        createTestData();
        insert lstAddresses;
        lstAddresses[0].Street1__c = 'test 1';


        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();

            update lstAddresses;

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Address__c> lstAddressesToAssert = [SELECT Street1__c, Account__r.Adpoint_Sync_Due__c, Account__r.validated_account__c FROM Adpoint_Address__c];
        system.AssertEquals(numOfAddresses, lstAddressesToAssert.size(), 'We expected different number of Adpoint_Address__c.');

        system.AssertEquals('test 1', lstAddressesToAssert[0].Street1__c, 'We expected different value for Street1__c.');
        system.AssertEquals(lstAddressesToAssert[0].Account__r.validated_account__c, lstAddressesToAssert[0].Account__r.Adpoint_Sync_Due__c, 'We expected different value for Adpoint_Sync_Due__c.');
    
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testPositiveUpdate

    /**
    * The purpose of this method is to test functionality of AdPoint_Sync_Address_Trigger Trigger in BULK of mixed data (positive, negative)
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data, insert created data to fire trigger. Check behaviour of trigger.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * Expectations: We expected trigger will succesfully split up the Street Addresses into single lines.      
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */

    @isTest static void testMixedBulkInsert(){
        String testingMethodName = 'testMixedBulkInsert';

        // CREATE TEST DATA
        numOfAddresses = NUM_OF_BULK;
        
        createTestData();
        
        system.debug(LoggingLevel.ERROR, '\\r\\n insted of \\n');
        for(Integer i=0; i<50; i++){
            lstAddresses[i].Street1__c = 'Line 1';
            lstAddresses[i].Country__c = 'negative test, 3 lines';
            lstAddresses[i+50].Street1__c = 'Line 1';
            lstAddresses[i+50].Country__c = '\\r\\n insted of \\n';
            lstAddresses[i+100].Street1__c = 'Line 1';
            lstAddresses[i+100].Country__c = '\\n\\r insted of \\n';

        }

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            insert lstAddresses;
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Address__c> lstAddressesToAssert = [SELECT Street1__c, Street2__c, Street3__c, Street4__c, Country__c, Account__r.Adpoint_Sync_Due__c,Account__r.validated_account__c FROM Adpoint_Address__c];
            system.AssertEquals(numOfAddresses, lstAddressesToAssert.size(), 'We expected different number of Adpoint_Address__c.');
        
        for(Adpoint_Address__c tmpAddress :lstAddressesToAssert){
            system.AssertEquals('Line 1', tmpAddress.Street1__c, 'We expected different value for Street1__c.');
            system.AssertEquals(null, tmpAddress.Street2__c, 'We expected different value for Street2__c.');
            system.AssertEquals(null, tmpAddress.Street3__c, 'We expected different value for Street3__c.');
            system.AssertEquals(null, tmpAddress.Street4__c, 'We expected different value for Street4__c.');
            system.AssertEquals(tmpAddress.Account__r.validated_account__c, tmpAddress.Account__r.Adpoint_Sync_Due__c, 'We expected different value for Adpoint_Sync_Due__c.');
        }
    
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testMixedBulkInsert
    
    /**
    * The purpose of this method is to test functionality of AdPoint_Sync_Address_Trigger Trigger
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data on 1 Account with Adpoint_Sync_Due__c = false and another data on Account with Adpoint_Sync_Due__c = true, 
    *           insert created data to fire trigger. Check behaviour of trigger.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * Expectations: We expected trigger will split up the Street Addresses into single lines only on addresses on Account with Adpoint_Sync_Due__c = true.       
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */

    @isTest static void testMixedAdpointSyncDueInsert(){
        String testingMethodName = 'testMixedAdpointSyncDueInsert';

        // CREATE TEST DATA
        numOfAddresses = 10;
        numOfAccts = 2;
        
        createTestData();

            lstAccts[1].validated_account__c = false;
        update lstAccts;

        for(Integer i=0; i<5; i++){
            lstAddresses[i].Account__c = lstAccts[1].Id;
            lstAddresses[i].Country__c = 'Test false validated_account__c on Acct';
        }

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();

            insert lstAddresses;

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Address__c> lstAddressesToAssert = [SELECT Street1__c, Country__c, Account__r.Adpoint_Sync_Due__c,Account__r.validated_account__c  FROM Adpoint_Address__c];
            system.AssertEquals(numOfAddresses, lstAddressesToAssert.size(), 'We expected different number of Adpoint_Address__c.');

        for(Adpoint_Address__c tmpAddress :lstAddressesToAssert){
            system.AssertEquals('Line 1', tmpAddress.Street1__c, 'We expected different value for Street1__c.');
            system.AssertEquals(tmpAddress.Account__r.validated_account__c, tmpAddress.Account__r.Adpoint_Sync_Due__c, 'We expected different value for Adpoint_Sync_Due__c.');
        }

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testMixedAdpointSyncDueInsert

    /**
    * The purpose of this method is code coverage of of AdPoint_Sync_Address_Trigger Trigger.
    * Scenario: -------------*******************-------------------
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * Expectations: -------------*******************-------------------         
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */

    @isTest static void testCodeCoverage(){
        String testingMethodName = 'testGetContacts';

        // CREATE TEST DATA

        // Create custom settings
        AdPoint_Configuration__c config = new AdPoint_Configuration__c();
        config.Service_Account_Name__c = Userinfo.getUserName();
        insert config;

        createTestData();

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            //System.runAs(serviceUser) {
                insert lstAddresses;
            //}
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testCodeCoverage

}