@isTest private class Adpoint_Service_Helper_Tests {
    private static Account acc;
    private static Contact con;
    private static Opportunity  opp; 
    private static Id batchid;
    private static boolean setupRun = false;
    private static Integer size = 1;
    static list<Account> lstAccounts = new list<Account>();
    static list<Contact> lstContacts = new list<Contact>();
    static Integer numOfAccts = 2;
    static Integer numOfContacts = 2;
    static Integer numOfAddresses = 3;
    static Integer numOfCustomFields = 4;
    static Integer numOfOpps = 2;
    static list<Adpoint_Address__c> lstAddresses = new list<Adpoint_Address__c>();
    static list<AdPoint_Stage_Account__c> lstSAs = new list<AdPoint_Stage_Account__c>();
    static list<AdPoint_Stage_Address__c> lstSAddresses = new list<AdPoint_Stage_Address__c>();
    static list<AdPoint_Stage_Contact__c> lstStageContacts = new list<AdPoint_Stage_Contact__c>();
    static list<AdPoint_Stage_CustomField__c> lstStageCustomFields = new list<AdPoint_Stage_CustomField__c>();
    static list<Opportunity> lstOpps = new list<Opportunity>();
    
    static User synchUser = [Select Id, Username FROM User WHERE Name like 'adpoint.sync' limit 1][0];

    static void createCustomSettings() {
        //Create and insert Custom Setting to Adpoint_Configuration__c 
        AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
                                            Service_Account_Name__c = synchUser.Username, 
                                            Accounts_Per_Batch__c = 10);
        insert conf;
    }
    
    static String getObjectFieldDataType(String objectName, String fieldName) {
        return String.valueOf(Schema.getGlobalDescribe()
                                    .get(objectName)
                                    .getDescribe()
                                    .fields
                                    .getMap()
                                    .get(fieldName)
                                    .getDescribe()
                                    .getSOAPType());
    }

    //#
    //# Run the main tests
    //#
    static testMethod void serviceTests() {
        
        system.runAs(AdPoint_Test_Helper.buildAdminUser()){
            setup();
            generateMapping();
            AdPoint_ServiceHelper.clearDownBatches();
            batchId = AdPoint_ServiceHelper.generateOutboundBatch(1, acc.id);
            AdpointIntegrationServices.OutboundSyncBatch batch = AdPoint_ServiceHelper.getBatch(batchId); 
            AdPoint_ServiceHelper.debugSyncBatch(batch);
            AdPoint_ServiceHelper.log('I AM Logging a message');
            AdPoint_ServiceHelper.commitBatch(batch);
        }
    }

    static testMethod void serviceTestInbound1(){
        system.runAs(AdPoint_Test_Helper.buildAdminUser()){
            generateMapping();
    
            Id insertbatchId = AdPoint_ServiceHelper.generateInboundBatch(1);
            //Maros Sitko, now we delete batch if it does not contains records in 'getBatch' method, so before invke methode, create some record for sync
            Adpoint_Stage_Account__c accStageTest = new Adpoint_Stage_Account__c();
            accStageTest.AdPoint_Integration_Batch__c = insertBatchid;
            accStageTest.apAccountName__c = 'My Test Account ';
            accStageTest.apBillingStreet__c = 'Street Address';
            accStageTest.apActive__c = true;
            accStageTest.apID__c = '123456';
            insert accStageTest;
            
            AdpointIntegrationServices.OutboundSyncBatch insertbatch = AdPoint_ServiceHelper.getBatch(insertbatchId);       
                    
            insertbatch.StagedAccounts = new Adpoint_Stage_Account__c[]{};
            insertbatch.StagedContacts = new AdPoint_Stage_Contact__c[]{};
            insertbatch.StagedOpportunities = new AdPoint_Stage_Opportunity__c[]{};
        
            insertbatch.StagedAccounts.add(accStageTest);
            for (integer i = 0 ; i < size ; i++){
                Adpoint_Stage_Account__c accStage = new Adpoint_Stage_Account__c();
                accStage.AdPoint_Integration_Batch__c = insertBatchid;
                accStage.apAccountName__c = 'My Test Account ' + i;
                accStage.apBillingStreet__c = 'Street Address';
                accStage.apActive__c = true;
                accStage.apID__c = '123456' + i;                    
                insertbatch.StagedAccounts.add(accStage);
            }
            
            for (integer i = 0 ; i < size ; i++){
                AdPoint_Stage_Contact__c conStage = new AdPoint_Stage_Contact__c();
                conStage.AdPoint_Integration_Batch__c = insertBatchid;
                conStage.apFirstName__c = 'Test ' + i;
                conStage.apLastname__c = ' Contact ';
                conStage.apId__c = '888' + i;                   
                insertbatch.StagedContacts.add(conStage);
            }
    
            AdPoint_Stage_Opportunity__c oppStage = new AdPoint_Stage_Opportunity__c();
            oppStage.AdPoint_Integration_Batch__c = insertBatchid;
            oppStage.apId__c = '191991';
            insertbatch.StagedOpportunities.add(oppStage);
            
            Test.startTest();

                AdPoint_ServiceHelper.commitBatch(insertbatch);  
            
            Test.stopTest();
        }   
    }

    static testMethod void serviceTestInboundFailure(){
        system.runAs(AdPoint_Test_Helper.buildAdminUser()){
            generateMapping();
            Test.startTest();       
    
            Id insertbatchId = AdPoint_ServiceHelper.generateInboundBatch(1); 
            //Maros Sitko, now we delete batch if it does not contains records in 'getBatch' method, so before invke methode, create some record for sync 
               Adpoint_Stage_Account__c accStageTest = new Adpoint_Stage_Account__c();
                accStageTest.AdPoint_Integration_Batch__c = insertBatchid;
                accStageTest.apAccountName__c = 'My Test Account ';
                accStageTest.apBillingStreet__c = 'Street Address';
                accStageTest.apActive__c = true;
                accStageTest.apID__c = '123456';
            insert accStageTest;   
         
            AdpointIntegrationServices.OutboundSyncBatch insertbatch = AdPoint_ServiceHelper.getBatch(insertbatchId);       
                    
            insertbatch.StagedAccounts = new Adpoint_Stage_Account__c[]{};
            insertbatch.StagedContacts = new AdPoint_Stage_Contact__c[]{};
            insertbatch.StagedOpportunities = new AdPoint_Stage_Opportunity__c[]{};
    
            insertbatch.StagedAccounts.add(accStageTest);
            for (integer i = 0 ; i < size ; i++){
                Adpoint_Stage_Account__c accStage = new Adpoint_Stage_Account__c();
                //accStage.AdPoint_Integration_Batch__c = insertBatchid; COMMENTING THIS WILL CAUSE AFAILURE
                accStage.apAccountName__c = 'My Test Account ' + i;
                accStage.apBillingStreet__c = 'Street Address';
                accStage.apActive__c = true;
                accStage.apID__c = '123456' + i;                    
                insertbatch.StagedAccounts.add(accStage);
            }
            
            for (integer i = 0 ; i < size ; i++){
                AdPoint_Stage_Contact__c conStage = new AdPoint_Stage_Contact__c();
                //conStage.AdPoint_Integration_Batch__c = insertBatchid;
                conStage.apFirstName__c = 'Test ' + i;
                conStage.apLastname__c = ' Contact ';
                conStage.apId__c = '888' + i;                   
                insertbatch.StagedContacts.add(conStage);
            }
    
            AdPoint_Stage_Opportunity__c oppStage = new AdPoint_Stage_Opportunity__c();
            //oppStage.AdPoint_Integration_Batch__c = insertBatchid;
            oppStage.apId__c = '191991';
            insertbatch.StagedOpportunities.add(oppStage);
            
            AdPoint_ServiceHelper.commitBatch(insertbatch);  
            
        Test.stopTest();
        }
    }
    //static testMethod void serviceTests2(){
            
    //    system.runAs(AdPoint_Test_Helper.buildAdminUser()){
            
    //        // Create new Account
    //        acc = new Account(Name='Test Acc ',
    //                        Validated_Account__c = true//,
    //                        //AdPoint_Segment_List__c = 'Auto'
    //                                );
    //        insert acc;
        
    //        // Create new Contact
    //        con = new Contact(AccountId = acc.id,
    //                        LastName='Test Acc ',
    //                        homephone = '1234'
    //                                );
    //        insert con;
    
    //        //Create new Opportunity
    //        opp = new Opportunity(recordTypeId = AdPoint_Settings.OppRecordTypeId,
    //                              Name = 'opp',
    //                              AccountId = acc.Id,
    //                              Type = 'PC',
    //                              CloseDate = system.today().addDays(5),
    //                              StageName = 'Quote sent',
    //                            //Amount = Decimal.ValueOf('38040.00'),
    //                            //Probability=Integer.valueOf('100'),
    //                              Enterprise_Contact_Quote__c = con.Id
    //                                     );
            
    //        /*opp = new Opportunity(name='Test Opp', 
    //                            closeDate = Date.today().addDays(30), 
    //                            stageName='Proposal/Price Quote', 
    //                            AccountId = acc.id,
    //                            NextStep = 'next',
    //                            Enterprise_Contact_Quote__c = con.id
    //                                );*/
    //        insert opp;

    //        // Create and insert required AdPoint_Field_Mapping__c
    //        generateMapping();
    
    //        Test.startTest();

            
    //        // Create and insert AdPoint_Field_Mapping__c with SalesForce_Object_Field__c = 'NextStep' (Standard Field from Opportunity - 'NexStep')
    //        AdPoint_Field_Mapping__c fm6 = new  AdPoint_Field_Mapping__c(
    //                                            AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
    //                                            AdPoint_Stage_Object_field__c = 'SF_Opportunity_ID__c',
    //                                            Direction__c = 'Outbound',
    //                                            SalesForce_Object__c = 'Opportunity',
    //                                            SalesForce_Object_Field__c = 'NextStep');
    //        insert fm6; 
            
    //        // Create Pending Sync Batch    
    //        AdpointIntegrationServices.OutboundSyncBatch batch1 = AdpointIntegrationServices.CreatePendingSyncBatch();
            
    //        // Create new Account   
    //        Account acc4 = new Account(
    //                Name='Test Acc 4',
    //                Validated_Account__c = true//,
    //                //AdPoint_Segment_List__c = 'Auto'
    //                    );
    //            insert acc4;
            
    //        // Create new Contact   
    //        Contact con2 = new Contact(
    //                AccountId = acc4.id,
    //                LastName='Test con 2',
    //                homephone = '1234'
    //                    );
    //        insert con2;
            
    //        // Create and insert AdPoint_Field_Mapping__c with SalesForce_Object_Field__c = 'HomePhone'  (Standard Field from Contact - 'HomePhone')
    //        AdPoint_Field_Mapping__c fm5 = new  AdPoint_Field_Mapping__c(
    //                                            AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
    //                                            AdPoint_Stage_Object_field__c = 'SF_Contact_Id__c',
    //                                            Direction__c = 'Outbound',
    //                                            SalesForce_Object__c = 'Contact',
    //                                            SalesForce_Object_Field__c = 'HomePhone');
    //        insert fm5;
            
    //        // Create Pending Batch
    //        AdpointIntegrationServices.OutboundSyncBatch batch2 = AdpointIntegrationServices.CreatePendingSyncBatch();    
    //        system.Debug(logginglevel.error,'######## RESULT ' + batch2); 

    //        // Create and insert AdPoint_Field_Mapping__c with SalesForce_Object_Field__c = 'Industry' (Standard Field from Account - 'Industry')
    //        AdPoint_Field_Mapping__c fm2 = new  AdPoint_Field_Mapping__c(
    //                                                AdPoint_Stage_Object__c = 'AdPoint_Stage_Account__c',
    //                                                AdPoint_Stage_Object_field__c = 'SF_Account_Id__c',
    //                                                Direction__c = 'Outbound',
    //                                                SalesForce_Object__c = 'Account',
    //                                                SalesForce_Object_Field__c = 'Industry');
    //        insert fm2; 
            
    //        // Create new Account 
    //        Account acc2 = new Account(
    //                    Name='Test Acc2 ',
    //                    Validated_Account__c = true,
    //                    Industry = 'myIndustry'//,
    //                    //AdPoint_Segment_List__c = 'Auto'
    //                        );
    //        insert acc2;
            
    //        AdpointIntegrationServices.OutboundSyncBatch batch3 = AdpointIntegrationServices.CreatePendingSyncBatch(); 
    //        //#
    //        //# Cause some exceptions
    //        //#     
    //        Account acc3 = AdPoint_Test_Helper.CreateAccount('test 1');
    //        insert Acc3;
            
    //        AdPoint_Field_Mapping__c fm3 = new  AdPoint_Field_Mapping__c(
    //                                                AdPoint_Stage_Object__c = 'AdPoint_Stage_Account__c',
    //                                                AdPoint_Stage_Object_field__c = 'SF_Account_ID__c',
    //                                                Direction__c = 'Outbound',
    //                                                SalesForce_Object__c = 'Account',
    //                                                SalesForce_Object_Field__c = 'Adpoint_Id__c');
    //        upsert fm3;
    
    //        // Code coverage for try-catch in AdPoint_ServiceHelper.cls
    //        try {   Id newbatchId = AdPoint_ServiceHelper.generateOutboundBatch(1, ''); 
    //        } catch (Exception e) {
    //            System.assert( e.getMessage().contains('Error building outbound batch: '), e.getMessage() );
    //            }// catch
    //        //end try-catch block

    //        Test.stopTest();
    
    //        Id newbatchId = AdPoint_ServiceHelper.generateOutboundBatch(1, acc3.id);
    //        AdpointIntegrationServices.OutboundSyncBatch newbatch = AdPoint_ServiceHelper.getBatch(newbatchId);
            
    //        if (newbatch.StagedAccounts.size()> 0){
    //            //#
    //            //# Force an error
    //            //#
    //            newbatch.StagedAccounts[0].SF_Account_Id__c  = fm3.Id;
    //        }
        
    //        // Code coverage for try-catch in AdPoint_ServiceHelper.cls
    //        try {   AdPoint_ServiceHelper.commitBatch(newbatch);    
    //        } catch (Exception e) {
    //            System.assert( e.getMessage().contains('Problem committing batch '), e.getMessage() );
    //            }// catch
    //        //end try-catch block
            
    //        integer thelimit = AdPoint_Settings.getAccountSyncLimit();
    //        string url1 = AdPoint_Settings.getServiceBaseUrl(); 
    //        string url2 = AdPoint_Settings.getUIBaseUrl();
    //    }   
    //}
     private static void setup(){
        
        Test.startTest();
        // Create Account
        acc = AdPoint_Test_Helper.CreateAccount('test');                                                                                                                                                         
        insert Acc;
        
        // Create Contact
        con = AdPoint_Test_Helper.CreateContact('TestGuy', acc);             
        insert con;
    
        // Create Opportunity
        opp = AdPoint_Test_Helper.CreateOpportunity('test opp', acc, con);       
        insert opp;
     
        // Create and Insert AdPoint_Field_Mapping__c
        if (! setupRun){
      /*
        AdPoint_Field_Mapping__c fm = new  AdPoint_Field_Mapping__c(
                                                AdPoint_Stage_Object__c = 'AdPoint_Stage_Account__c',
                                                AdPoint_Stage_Object_field__c = 'apaccountname__c',
                                                Direction__c = 'Outbound',
                                                SalesForce_Object__c = 'Account',
                                                SalesForce_Object_Field__c = 'Name');
    
            AdPoint_Field_Mapping__c fm2 = new  AdPoint_Field_Mapping__c(
                                                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                                                AdPoint_Stage_Object_field__c = 'apFirstName__c',
                                                Direction__c = 'Outbound',
                                                SalesForce_Object__c = 'Contact',
                                                SalesForce_Object_Field__c = 'Firstname');
            sObject[] fms = new sobject[]{fm,fm2};                                                      
            insert fms;
        */
            generateMapping();
        }
        
        Test.stopTest();
        
        setupRun = true;    
    } 
     static testMethod void  CreateNewBatch(){
        
        generateMapping();

        // Create new Batch
        Adpoint_Stage_Batch__c batch4 = new Adpoint_Stage_Batch__c(); 
        insert batch4;
        
        Test.startTest();
        
        AdpointIntegrationServices.OutboundSyncBatch batch1 = AdPoint_ServiceHelper.getBatch(string.valueof(batch4.Id));
        system.assertEquals(0, batch1.StagedAccounts.size(), 'Integration batch does not contains StagedAccounts.');
        
        Test.stopTest();

        AdpointIntegrationServices.OutboundSyncBatch batch5 = AdPoint_ServiceHelper.getBatch(string.valueof(batch4.Id));
        system.assertEquals(false, batch5.isDataToProcess, 'isDataToprocess shoud be true.');
        
        //for Visible test UpdateAdPointIdsFromStage
        AdPoint_ServiceHelper.UpdateAdPointIdsFromStage(string.valueof(batch4.Id)); 
        system.assertNotEquals(null, batch4.Id, 'Update AdPointIds from Stage was unsuccess');
     }
     
     
    static testMethod void  CheckIDs(){
        //User synchUser = [Select Id, Username FROM User WHERE Name like 'adpoint sync' limit 1][0]; //2018-09-26 Alzbeta Sarnikova: changed 'adpoint.sync' to 'adpoint sync'
        generateMapping();
        list<Account> lstAccount = new list<Account>();
        list<Contact> lstCont = new list<Contact>();
        /*// Create and insert Custom Setting to Adpoint_Configuration__c 
            AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
                                            Service_Account_Name__c = synchUser.Username, 
                                            SF_org_name_sync_field__c = 'apExternalID2__c',
                                            Accounts_Per_Batch__c = 10);
            insert conf;
        */
        createCustomSettings();
        
            // Create new 2 Accounts 
            for(integer i = 0; i < 2; i++){
            lstAccount.add(new Account(
                        Name='Test Acc '+ i,
                        Validated_Account__c = true//,
                        //AdPoint_Segment_List__c = 'Auto'
                        ));
            }
            insert lstAccount;
            
            // Create new 4 Contacts
            for(integer i = 0; i < 4; i++){
            lstCont.add(new Contact(
                        AccountId = lstAccount[0].id,
                        LastName='Test Acc '+ i,
                        Email = 'jj@example.com',
                        Title = 'title',
                        Phone = '+3210227469'
                        //REF_Function_MKT__c = 'Account Director'
                        ));
            }
            insert lstCont;
            
            // Update Acc
            lstAccount[0].id = lstAccount[0].id;
            update lstAccount[0];
            
            // Update Con
            lstCont[1].AccountId = lstAccount[1].id;
            update lstCont[1];
            
            Set<string> s3 = new Set<string>{lstAccount[0].id, lstCont[1].id};
            
            Test.startTest();
            
            // Check Accounts before synchronize
            for(Account updateAccount: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : s3]){
                system.assertEquals(true,updateAccount.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
            }
            
            // Check Contact before synchronize
            for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : s3]){
                system.assertEquals(true,updateContact.Adpoint_Sync_due__c,'Contact have true in Adpoint_Sync_due__c.');
            }
            
            AdpointIntegrationServices.OutboundSyncBatch osb;
            
            // Synchronization under synchUser    
            system.runAs(synchUser){
                osb = AdpointIntegrationServices.CreatePendingSyncBatch();
            } 

            // Check values in SyncBatch
            system.debug(Logginglevel.Error, osb);
            system.assertEquals(true, osb.Result.success, 'Batch Id is not found.');
            system.assertEquals(false, osb.StagedBatchHeader.Contains_Errors__c, 'Integration batch contains error.');
            system.assertEquals(2, osb.StagedAccounts.size(), 'Integration batch does not contains 2 StagedAccounts.');
            system.assertEquals(4, osb.StagedContacts.size(), 'Integration batch does not contains 4 StagedContacts.');
            system.assertEquals(true, osb.isDataToProcess, 'isDataToprocess shoud be true.');
            
            // Mapping SFDCA Id  
            map<Id, String> mapSFDCAdpointId = new map<Id, String>();
            map<Id, String> mapSFDCAdpointContactId = new map<Id, String>();
            for(integer i = 0; i < osb.StagedAccounts.size(); i++ ){
                osb.StagedAccounts[i].apID__c ='apID '+ i; // Accounts
                mapSFDCAdpointId.put(osb.StagedAccounts[i].SF_Account_Id__c, 'apID '+ i);
            }
            for(integer i = 0; i < osb.StagedContacts.size(); i++ ){
                osb.StagedContacts[i].apID__c ='apID '+ i; // Contacts
                mapSFDCAdpointContactId.put(osb.StagedContacts[i].SF_Contact_Id__c, 'apID '+ i);
            }
            
            // Synchronization under synUser where ConfirmBatch inserted Adpoint_Stage_Account__c.apID__c in DB
            system.runAs(synchUser){
                AdpointIntegrationServices.ConfirmBatch(osb);
            }
            
            // Check Accounts after synchronize 
            for(Account updateAccount: [select Adpoint_Sync_due__c, id, Account.Name from Account where id IN : s3]){
                system.assertEquals(false,updateAccount.Adpoint_Sync_due__c,'Account have true in Adpoint_Sync_due__c.');
            }
            
            // Check Contacts after synchronize
            for(Contact updateContact: [select Adpoint_Sync_due__c, id, Account.Name from Contact where id IN : s3]){
                system.assertEquals(false,updateContact.Adpoint_Sync_due__c,'Contact have true in Adpoint_Sync_due__c.');
            }
            
            Test.stopTest();
            
            /* --------------------- Check IDs in Sales Force and Adpoint Stage --------------------- */
            // Check IDs in Adpoint Stage Account
            for(Adpoint_Stage_Account__c objASA : [select Id, SF_Account_Id__c, apID__c from Adpoint_Stage_Account__c where SF_Account_Id__c IN : s3]){
                system.assertEquals(mapSFDCAdpointId.get(objASA.SF_Account_Id__c), objASA.apID__c ,'Ids are not same in Adpoint Stage Account');
            }
            
            // Check IDs in Sales Force Accounts
            for(Account objASA : [select Id, Adpoint_Id__c from Account where id IN : s3]){
                system.assertEquals(mapSFDCAdpointId.get(objASA.Id), objASA.Adpoint_Id__c ,'Ids are not same in Salesforce');
            }
            
            // Check IDs in Adpoint Stage Contacts
            for(Adpoint_Stage_Contact__c objASA : [select Id, SF_Contact_Id__c, apID__c from Adpoint_Stage_Contact__c where SF_Contact_Id__c IN : s3]){
                system.assertEquals(mapSFDCAdpointContactId.get(objASA.SF_Contact_Id__c), objASA.apID__c ,'Ids are not same in Adpoint Stage Contact');
            }
            
            // Check IDs in Sales Force Contacs
            for(Contact objASA : [select Id, Adpoint_Id__c from Contact where id IN : s3]){
                system.assertEquals(mapSFDCAdpointContactId.get(objASA.Id), objASA.Adpoint_Id__c ,'Ids are not same in Salesforce');
            }
            /* --------------------- Code Coverage --------------------- */
            list<string> adpointIds = new list<string>(); 
            adpointIds = AdPoint_ServiceHelper.getAdPointIdsFromSObjects(lstCont);
            
            for(string id: adpointIds){
                system.assertEquals(null, id);
            }
        
            list<string> APiDs = new list<string>(); 
            APiDs = AdPoint_ServiceHelper.getAdPointIdsFromStagedObjects(osb.StagedAccounts);
            
            for(string id: APiDs){
                system.assertNotEquals(null, id);
            }
        
    }
    
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Accounts with 2 related Contact and Opportunities.
    *    Expectations: AdPoint_Sync_Due__c is set to true before synchronization.
    * 2. Fire the outbound synchronization - all synced records get Adpoint ID.
    *    Expectations: 1 Adpoint_Stage_Batch__c was created.
    *                  2 Adpoint_Stage_Account__c were created (with Adpoint ID).
    *                  2 Adpoint_Stage_Contact__c were created (with Adpoint ID).
    *                  2 AdPoint_Stage_Opportunity__c were created (with Adpoint ID).
    *                  AdPoint_Stage_CustomField__c records were created according to defined Field Mapping.
    *                  Accounts, Contacts and Opportunities are updated with Adpoint ID, AdPoint_Sync_Due__c is set to false.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testPositiveCustomFieldOutbound(){
        String testingMethodName = 'testPositiveCustomFieldOutbound';

        // CREATE TEST DATA
        //Create Field Mapping
        generateMapping();
        generateCustomFieldMapping();
        createCustomSettings();
        
        delete [SELECT Id FROM AdPoint_Field_Mapping__c WHERE AdPoint_Stage_Object__c  NOT IN ('AdPoint_Stage_Opportunity__c','AdPoint_Stage_Account__c','AdPoint_Stage_Contact__c','AdPoint_Stage_CustomField__c')];
        
        // Create new 2 Accounts 
        
        for(integer i = 0; i < numOfAccts; i++){
            Account objAcct = new Account();
                objAcct.Name='Test Acc '+ i;
                objAcct.Validated_Account__c = true;
                objAcct.AccountNumber = 'test code EU' + i;
                objAcct.AdPoint_Sync_Due__c = true;
                objAcct.BillingCountry = 'Slovakia';
                objAcct.BillingStreet = 'Sturova 27';
                objAcct.BillingCity = 'Kosice';
                objAcct.BillingPostalCode = '04001';
                objAcct.Phone = '+421556804111';
                objAcct.Segment__c = 'Assurance';
                objAcct.Action_Calligram__c = 'Mise à jour';
                objAcct.NumberOfEmployees = 100 + i;
            lstAccounts.add(objAcct);
        }
        insert lstAccounts;
        
        map<String,Account> mapAccountById = new map<String,Account>(lstAccounts);
        system.debug(loggingLevel.ERROR,mapAccountById);
        
        for (Integer i = 0;i < numOfContacts;i++) {
            Contact objContact =  new Contact();
                objContact.AccountId = lstAccounts[i].id;
                objContact.LastName='Test Contact '+ i;
                objContact.Email = 'jj@example.com';
                objContact.Title = 'title';
                objContact.Phone = '+3210227469';
                objContact.Salutation = 'jasnost';
                objContact.MailingCountry = 'Slovakia';
                objContact.REF_Function_MKT__c = 'Owner';
                objContact.AssistantName = 'Test Assistant' + i;
                objContact.AdPoint_Id__c = 'APSConID_' + i;
            lstContacts.add(objContact);
        }
        insert lstContacts;
        
        map<String,Contact> mapContactById = new map<String,Contact>(lstContacts);
        
        for (Integer i = 0;i < numOfOpps;i++) {
            Opportunity objOpp = new Opportunity();
                objOpp.Name = 'Test Opp' + i;
                objOpp.Amount = 1000 + i;
                objOpp.StageName = 'Prospecting';
                objOpp.CloseDate = system.today().addDays(10);
                objOpp.Enterprise_Contact_Quote__c = lstContacts[i].Id;
                objOpp.Adpoint_Never_Sync__c = false;
                objOpp.AccountId = lstAccounts[i].Id;
                objOpp.IsPrivate = false;
            lstOpps.add(objOpp);
        }
        
        insert lstOpps;
        
        list<Opportunity> lstOppsAfterInsert = [SELECT Id,Name,Amount,isPrivate,AdPoint_Sync_Due__c FROM Opportunity WHERE Id IN: lstOpps ORDER BY Id];
        for (Integer i = 0;i < lstOppsAfterInsert.size();i++) {
            system.assertEquals(true,lstOppsAfterInsert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true befor sync.');
        }
        map<String,Opportunity> mapOppById = new map<String,Opportunity>(lstOppsAfterInsert);
        
        list<Account> lstAcctsToAssertBeforeSync = [SELECT Id,AdPoint_Never_Sync__c,AdPoint_Sync_Conditions__c,AdPoint_Sync_Due__c FROM Account WHERE ID IN:lstAccounts ORDER BY Id];
        system.debug(loggingLevel.ERROR,lstAcctsToAssertBeforeSync);
        for (Integer i = 0;i < lstAcctsToAssertBeforeSync.size();i++) {
            system.assertEquals(false,lstAcctsToAssertBeforeSync[i].AdPoint_Never_Sync__c,'Different value of AdPoint_Never_Sync__c was expected.');
            system.assertEquals(null,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Conditions__c,'Different value of AdPoint_Sync_Conditions__c was expected.');
            system.assertEquals(true,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Due__c,'Different value of AdPoint_Sync_Due__c was expected.');
        }
        
        list<Contact> lstContactsBeforeSync = [SELECT AdPoint_Sync_Due__c FROM Contact WHERE Id IN :lstContacts];
        for (Integer i = 0;i < lstContactsBeforeSync.size();i++) {
            system.assertEquals(true,lstContactsBeforeSync[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true befor sync.');
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            system.runAs(synchUser){
                
                AdpointIntegrationServices.OutboundSyncBatch batch = AdpointIntegrationServices.CreatePendingSyncBatch();
                system.debug(loggingLevel.ERROR,batch);
            
                for (Integer i = 0;i < numOfAccts;i++) {
                    batch.StagedAccounts[i].apID__c = 'APSAID_' + String.valueOf(mapAccountById.get(batch.StagedAccounts[i].SF_Account_Id__c).Name.right(1));
                }
                
                for (Integer i = 0;i < numOfContacts;i++) {
                    batch.StagedContacts[i].apID__c = 'APSConID_'+ String.valueOf(mapContactById.get(batch.StagedContacts[i].SF_Contact_Id__c).LastName.right(1));
                }
                
                for (Integer i = 0;i < numOfOpps;i++) {
                    batch.StagedOpportunities[i].apID__c = 'APSOppID_'+ String.valueOf(mapOppById.get(batch.StagedOpportunities[i].SF_Opportunity_ID__c).Name.right(1));
                }
    
                AdpointIntegrationServices.ConfirmBatch(batch);
            }
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Stage_Batch__c> lstASBtoAssert = [SELECT Id,Contains_Errors__c,Integration_Directon__c,Total_Accounts_In_Batch__c,Total_Addresses_In_Batch__c,Total_Contacts_In_Batch__c FROM Adpoint_Stage_Batch__c];
        system.assertEquals(1,lstASBtoAssert.size(),'Different number of Adpoint_Stage_Batch__c was expected.');
        system.assertEquals('Outbound',lstASBtoAssert[0].Integration_Directon__c,'Different Integration_Directon__c was expected.');
        system.assertEquals(numOfAccts,lstASBtoAssert[0].Total_Accounts_In_Batch__c,'Different Total_Accounts_In_Batch__c was expected.');
        system.assertEquals(numOfContacts,lstASBtoAssert[0].Total_Contacts_In_Batch__c,'Different Total_Addresses_In_Batch__c was expected.');
        system.assertEquals(false,lstASBtoAssert[0].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        list<Adpoint_Stage_Account__c> lstASAtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Account_Id__c FROM Adpoint_Stage_Account__c WHERE SF_Account_Id__c IN: lstAccounts ORDER BY SF_Account_Id__c];
        system.assertEquals(numOfAccts,lstASAtoAssert.size(),'Different number of Adpoint_Stage_Account__c was expected.');
        
        for (Integer i = 0;i < lstASAtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASAtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstAccounts[i].Id,lstASAtoAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSAID_' + i,lstASAtoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASAtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        list<Adpoint_Stage_Contact__c> lstASCtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Contact_Id__c FROM Adpoint_Stage_Contact__c WHERE SF_Contact_Id__c IN: lstContacts ORDER BY SF_Contact_Id__c];
        system.assertEquals(numOfContacts,lstContacts.size(),'Different number of Adpoint_Stage_Contact__c was expected.');
        
        for (Integer i = 0;i < lstASCtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASCtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstContacts[i].Id,lstASCtoAssert[i].SF_Contact_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSConID_' + i,lstASCtoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASCtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        list<AdPoint_Stage_Opportunity__c> lstASOpptoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Opportunity_ID__c FROM AdPoint_Stage_Opportunity__c WHERE SF_Opportunity_ID__c IN: lstOpps ORDER BY SF_Opportunity_ID__c];
        system.assertEquals(numOfOpps,lstASOpptoAssert.size(),'Different number of Adpoint_Stage_Opportunity__c was expected.');
        
        for (Integer i = 0;i < lstASOpptoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASOpptoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstOpps[i].Id,lstASOpptoAssert[i].SF_Opportunity_ID__c,'Different Opportunity__c was expected.');
            system.assertEquals('APSOppID_' + i,lstASOpptoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASOpptoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        Account mappedAccount = new Account();
        Contact mappedContact = new Contact();
        Opportunity mappedOpp = new Opportunity();
        list<AdPoint_Stage_CustomField__c> lstASCFtoAssert = [SELECT Id,AdPoint_Integration_Batch__c,SF_Record_Id__c,apName__c,apDataType__c,apObjectType__c,apValue__c FROM AdPoint_Stage_CustomField__c ORDER BY SF_Record_Id__c,apName__c];
        system.assertEquals(2*numOfAccts + numOfContacts + 3*numOfOpps,lstASCFtoAssert.size(),'Different number of AdPoint_Stage_CustomField__c was expected.');
        system.debug(loggingLevel.ERROR,lstASCFtoAssert);
        
        map<String,AdPoint_Stage_CustomField__c> mapCustomFieldByKey = new map<String,AdPoint_Stage_CustomField__c>();
        
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            mapCustomFieldByKey.put(lstASCFtoAssert[i].SF_Record_Id__c + lstASCFtoAssert[i].apName__c,lstASCFtoAssert[i]);
        }
        
        Integer countAccounts = 0;
        Integer countContacts = 0;
        Integer countOpps = 0;
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            system.assertNotEquals(null,lstASCFtoAssert[i].apObjectType__c,'apObjectType__c is null on AdPoint_Stage_CustomField__c.');
            if (lstASCFtoAssert[i].apObjectType__c == 'Customer') {
                countAccounts++;
                mappedAccount = mapAccountById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedAccount.AccountNumber,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(String.valueOf(mappedAccount.NumberOfEmployees),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','AccountNumber'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','NumberOfEmployees'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            } else if (lstASCFtoAssert[i].apObjectType__c == 'Contact') {
                countContacts++;
                mappedContact = mapContactById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedContact.AssistantName,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Contact','AssistantName'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            } else if (lstASCFtoAssert[i].apObjectType__c == 'Forecast') {
                countOpps++;
                mappedOpp = mapOppById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(String.valueOf(mappedOpp.Amount),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_5__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(String.valueOf(mappedOpp.IsPrivate),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_6__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(null,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_7__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','Amount'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_5__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','isPrivate'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_6__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','LeadSource'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_7__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            }
        }
        
        system.assertEquals(2*numOfAccts,countAccounts,'Different number of Custom Fields for Account was expected.');
        system.assertEquals(numOfContacts,countContacts,'Different number of Custom Fields for Contact was expected.');
        system.assertEquals(3*numOfOpps,countOpps,'Different number of Custom Fields for Contact was expected.');
        
        list<Account> lstAcctsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Account WHERE Id IN: lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsToAssert.size();i++) {
            system.assertEquals(false,lstAcctsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals('APSAID_' + i,lstAcctsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Account.');
        }
        
        list<Contact> lstContactsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Contact WHERE Id IN: lstContacts ORDER BY Id];
        system.assertEquals(numOfContacts,lstContactsToAssert.size(),'Different number of Contacts was expected.');
        for (Integer i = 0;i < lstContactsToAssert.size();i++) {
            system.assertEquals(false,lstContactsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals('APSConID_' + i,lstContactsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Contacts.');
        }
        
        list<Opportunity> lstOppsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Opportunity WHERE Id IN: lstOpps ORDER BY Id];
        system.assertEquals(numOfOpps,lstOppsToAssert.size(),'Different number of Opps was expected.');
        for (Integer i = 0;i < lstOppsToAssert.size();i++) {
            system.assertEquals(false,lstOppsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals('APSOppID_' + i,lstOppsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Opp.');
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testPositiveCustomFieldOutbound
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Accounts with 3 related Addresses per each.
    *    Expectations: AdPoint_Sync_Due__c is set to true before synchronization.
    * 2. Fire the outbound synchronization - all synced records get Adpoint ID.
    *    Expectations: 1 Adpoint_Stage_Batch__c was created.
    *                  2 Adpoint_Stage_Account__c were created (with Adpoint ID).
    *                  6 AdPoint_Stage_Address__c were created (with Adpoint ID).
    *                  Accounts and Addresses are updated with Adpoint ID, AdPoint_Sync_Due__c is set to false.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testPositiveAddressesOutbound(){
        String testingMethodName = 'testPositiveAddressesOutbound';

        // CREATE TEST DATA
        //Create Field Mapping
        generateMapping();
        generateCustomFieldMapping();
        createCustomSettings();
        
        delete [SELECT Id FROM AdPoint_Field_Mapping__c WHERE AdPoint_Stage_Object__c  NOT IN ('AdPoint_Stage_Address__c','AdPoint_Stage_Account__c')];
        
        // Create new 2 Accounts 
        for(integer i = 0; i < numOfAccts; i++){
            Account objAcct = new Account();
                objAcct.Name='Test Acc '+ i;
                objAcct.Validated_Account__c = true;
                objAcct.AccountNumber = 'test code EU' + i;
                objAcct.AdPoint_Sync_Due__c = true;
                objAcct.BillingCountry = 'Slovakia';
                objAcct.BillingStreet = 'Sturova 27';
                objAcct.BillingCity = 'Kosice';
                objAcct.BillingPostalCode = '04001';
                objAcct.Phone = '+421556804111';
                objAcct.Segment__c = 'Assurance';
                objAcct.Action_Calligram__c = 'Mise à jour';
                objAcct.NumberOfEmployees = 100 + i;
            lstAccounts.add(objAcct);
        }
        insert lstAccounts;

        List<Contact> lstContacts = new List<Contact>();
        for (Integer i = 0; i < lstAccounts.size(); i++)
        {
            lstContacts.add(Adpoint_Test_Helper.CreateContact('last'+i, lstAccounts[i]));
        }
        insert lstContacts;
        
        map<String,Account> mapAccountById = new map<String,Account>(lstAccounts);
        system.debug(loggingLevel.ERROR,mapAccountById);
        
        //Create Adpoint_Address__c
        map<String,String> mapAddressIndexesByCity = new map<String,String>();
        for (Integer j = 0;j < numOfAccts;j++) {
            for (Integer i = 0;i < numOfAddresses;i++) {
            Adpoint_Address__c objAPAddress = new Adpoint_Address__c();
                objAPAddress.Account__c = lstAccounts[j].Id;
                objAPAddress.City__c = 'test city' + j + i;
                objAPAddress.Country__c = 'test country' + j + i;
                objAPAddress.Street1__c = 'test street' + j + i;
                //objAPAddress.Street_Address__c = 'test street' + j + i;
                objAPAddress.Name = 'Test Address' + j + i;
                objAPAddress.AdPoint_Sync_Due__c = true;
            
            lstAddresses.add(objAPAddress);
            mapAddressIndexesByCity.put(objAPAddress.City__c,String.valueOf(j) + i);
            }
        }
        insert lstAddresses;
        
        list<Account> lstAcctsToAssertBeforeSync = [SELECT Id,AdPoint_Never_Sync__c,AdPoint_Sync_Conditions__c,AdPoint_Sync_Due__c FROM Account WHERE ID IN:lstAccounts ORDER BY Id];
        system.debug(loggingLevel.ERROR,lstAcctsToAssertBeforeSync);
        for (Integer i = 0;i < lstAcctsToAssertBeforeSync.size();i++) {
            system.assertEquals(false,lstAcctsToAssertBeforeSync[i].AdPoint_Never_Sync__c,'Different value of AdPoint_Never_Sync__c was expected.');
            system.assertEquals(null,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Conditions__c,'Different value of AdPoint_Sync_Conditions__c was expected.');
            system.assertEquals(true,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Due__c,'Different value of AdPoint_Sync_Due__c was expected.');
        }
        list<Adpoint_Address__c> lstAPAddressesBeforeSync = [SELECT Id,AdPoint_Sync_Due__c FROM Adpoint_Address__c WHERE Id IN: lstAddresses ORDER BY Id];
        system.assertEquals(numOfAccts*numOfAddresses,lstAPAddressesBeforeSync.size(),'Different number of Addresses was expected.');
        for (Integer i = 0;i < lstAPAddressesBeforeSync.size();i++) {
            system.assertEquals(true,lstAPAddressesBeforeSync[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true before sync.');
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            system.runAs(synchUser){
                AdpointIntegrationServices.OutboundSyncBatch batch = AdpointIntegrationServices.CreatePendingSyncBatch();
                system.debug(loggingLevel.ERROR,batch);
            
                for (Integer i = 0;i < numOfAccts;i++) {
                    batch.StagedAccounts[i].apID__c = 'APSAID_' + String.valueOf(mapAccountById.get(batch.StagedAccounts[i].SF_Account_Id__c).Name.right(1));
                }
                
                for (Integer i = 0;i < numOfAccts*numOfAddresses;i++) {
                    batch.StagedAddresses[i].apID__c = 'APSAdID_'+ mapAddressIndexesByCity.get(batch.StagedAddresses[i].apCity__c);
                }
    
                AdpointIntegrationServices.ConfirmBatch(batch);
            }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Stage_Batch__c> lstASBtoAssert = [SELECT Id,Contains_Errors__c,Integration_Directon__c,Total_Accounts_In_Batch__c,Total_Addresses_In_Batch__c FROM Adpoint_Stage_Batch__c];
        system.assertEquals(1,lstASBtoAssert.size(),'Different number of Adpoint_Stage_Batch__c was expected.');
        system.assertEquals('Outbound',lstASBtoAssert[0].Integration_Directon__c,'Different Integration_Directon__c was expected.');
        system.assertEquals(numOfAccts,lstASBtoAssert[0].Total_Accounts_In_Batch__c,'Different Total_Accounts_In_Batch__c was expected.');
        system.assertEquals(numOfAccts*numOfAddresses,lstASBtoAssert[0].Total_Addresses_In_Batch__c,'Different Total_Addresses_In_Batch__c was expected.');
        system.assertEquals(false,lstASBtoAssert[0].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        
        list<Adpoint_Stage_Account__c> lstASAtoAssert = [SELECT Id,Contains_Errors__c,AdPoint_Integration_Batch__c,SF_Account_Id__c,apID__c FROM Adpoint_Stage_Account__c]; //WHERE SF_Account_Id__c IN: lstAccounts ORDER BY SF_Account_Id__c];
        system.assertEquals(numOfAccts,lstASAtoAssert.size(),'Different number of Adpoint_Stage_Account__c was expected.');
        
        for (Integer i = 0;i < lstASAtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASAtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstAccounts[i].Id,lstASAtoAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSAID_'+i,lstASAtoAssert[i].apID__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals(false,lstASAtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        
        list<AdPoint_Stage_Address__c> lstASAdToAssert = [SELECT Id,Contains_Errors__c,AdPoint_Integration_Batch__c,SF_Account_Id__c,SF_Address_ID__c,Batch_Direction__c,apCountry__c,apCity__c,apStreet1__c,apID__c FROM AdPoint_Stage_Address__c WHERE SF_Account_Id__c IN: lstAccounts ORDER BY apCity__c];
        system.assertEquals(numOfAccts*numOfAddresses,lstASAdToAssert.size(),'Different number of AdPoint_Stage_Address__c was expected.');
        system.debug(loggingLevel.ERROR,lstASAdToAssert);
        for (Integer i = 0;i < lstASAdToAssert.size();i++) {
            system.debug(loggingLevel.ERROR,i + ': ' + lstASAdToAssert[i]);
            system.assertEquals(lstASBtoAssert[0].Id,lstASAdToAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstAddresses[i].Id,lstASAdToAssert[i].SF_Address_ID__c,'Different SF_Address_ID__c was expected.');
            system.assertEquals('Outbound',lstASAdToAssert[i].Batch_Direction__c,'Different Batch_Direction__c was expected.');
            system.assertEquals(lstAddresses[i].Country__c,lstASAdToAssert[i].apCountry__c,'Different apCountry__c was expected.');
            system.assertEquals(lstAddresses[i].City__c,lstASAdToAssert[i].apCity__c,'Different apCountry__c was expected.');
            system.assertEquals(lstAddresses[i].Street1__c,lstASAdToAssert[i].apStreet1__c,'Different apCountry__c was expected.');
            //system.assertEquals(lstAddresses[i].Street_Address__c,lstASAdToAssert[i].apStreet1__c,'Different apCountry__c was expected.');
            system.assertEquals('APSAdID_'+ mapAddressIndexesByCity.get(lstAddresses[i].City__c),lstASAdToAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASAdToAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
            
            if (i < numOfAddresses) {
                system.assertEquals(lstAccounts[0].Id,lstASAdToAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            } else {
                system.assertEquals(lstAccounts[1].Id,lstASAdToAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            }
        }
        
        list<Account> lstAcctsToAssert = [SELECT Id,Adpoint_Id__c,AdPoint_Sync_Due__c FROM Account WHERE Id IN: lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsToAssert.size();i++) {
            system.assertEquals(false,lstAcctsToAssert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to false after synchronization.');
            system.assertEquals('APSAID_'+i,lstAcctsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c on Account was expected.');
        }
        
        list<Adpoint_Address__c> lstAddressesToAssert = [SELECT Id,Adpoint_Id__c,AdPoint_Sync_Due__c FROM Adpoint_Address__c WHERE Id IN: lstAddresses ORDER BY Id];
        system.debug(loggingLevel.ERROR,lstAddressesToAssert);
        system.assertEquals(numOfAccts*numOfAddresses,lstAddressesToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAddressesToAssert.size();i++) {
            system.assertEquals(false,lstAddressesToAssert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to false after synchronization.');
            system.assertEquals('APSAdID_'+ mapAddressIndexesByCity.get(lstAddresses[i].City__c),lstAddressesToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c on Account was expected.');
        }
        
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testPositiveAddressesOutbound
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Adpoint_Stage_Account__c with 3 related AdPoint_Stage_Address__c per each.
    * 2. Fire the inbound synchronization.
    *    Expectations: 2 Accounts were created (with Adpoint ID).
    *                  6 Addresses were created (with Adpoint ID).
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testPositiveAddressesInbound(){
        String testingMethodName = 'testPositiveAddressesInbound';

        // CREATE TEST DATA
        //Create Field Mapping
        generateMapping();
        generateCustomFieldMapping();
        createCustomSettings();
                
        Id insertbatchId = AdPoint_ServiceHelper.generateInboundBatch(1);
        AdpointIntegrationServices.OutboundSyncBatch insertbatch = AdPoint_ServiceHelper.getBatch(insertbatchId);
        
        // Create 2 new Stage Accounts 
        for(Integer i = 0; i < numOfAccts; i++){
            insertbatch.StagedAccounts.add(new AdPoint_Stage_Account__c(
                apAccountName__c='Test Stage Acct '+ i,
                apEngName__c = 'Test Stage Acct '+ i,
                apID__c = 'APACCT' + i,
                AdPoint_Integration_Batch__c = insertBatchid,
                apBillingCountry__c = 'Slovakia',
                apActive__c = true
                )
            );
        }
        //insert lstSAs;
        
        //Create Adpoint Stage Addresses
        for (Integer j = 0;j < numOfAccts;j++) {
            for (Integer i = 0;i < numOfAddresses;i++) {
                insertbatch.StagedAddresses.add(new AdPoint_Stage_Address__c(
                    apCustomerId__c = insertbatch.StagedAccounts[j].apID__c,
                    apCity__c = 'test city',
                    apCountry__c = 'test country',
                    apStreet1__c = 'test street',
                    apName__c = 'Test Stage Address' + j + i,
                    apID__c = 'APSA' + j + i,
                    AdPoint_Integration_Batch__c = insertBatchid
                ));
                insertbatch.StagedCustomFields.add(new AdPoint_Stage_CustomField__c(
                    AdPoint_Integration_Batch__c = insertBatchid,
                    apName__c = 'virtualField_1__c',
                    apValue__c = 'test address 2',
                    apObjectType__c = 'Address',
                    apDataType__c = getObjectFieldDataType('AdPoint_Address__c','Street2__c'),
                    apRecordId__c = 'APSA' + j + i)
                );
            }
        }

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            system.runAs(synchUser){
                AdPoint_ServiceHelper.commitBatch(insertbatch); 
            }
            
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Account> lstAcctsToAssert = [SELECT Id,Adpoint_Id__c,Name,AdPoint_Sync_Due__c,BillingStreet FROM Account ORDER BY Adpoint_Id__c];
        
        list<Adpoint_Address__c> lstAddressesToAssert = [SELECT Id,AdPoint_Sync_Due__c,Name,Account__c,Country__c,City__c,Street1__c,Street2__c,AdPoint_Id__c FROM Adpoint_Address__c ORDER BY AdPoint_Id__c];
        
        list<AdPoint_Stage_Account__c> lstAdpointStageAccountsToAssert = [SELECT Id,apID__c,SF_Account_Id__c,AdPoint_Integration_Batch__c,apActive__c,apBillingStreet__c,apAccountName__c FROM AdPoint_Stage_Account__c ORDER BY apID__c];
        system.assertEquals(numOfAccts,lstAdpointStageAccountsToAssert.size(),'Different number of Adpoint Stage Accounts was expected.');
        for (Integer i = 0;i < lstAdpointStageAccountsToAssert.size();i++) {
            system.assertEquals(insertbatch.StagedAccounts[i].apAccountName__c,lstAdpointStageAccountsToAssert[i].apAccountName__c,'Different apAccountName__c was expected on Stage Account.');
            system.assertEquals(insertbatch.StagedAccounts[i].apID__c,lstAdpointStageAccountsToAssert[i].apID__c,'Different apID__c was expected on Stage Account.');
            system.assertEquals(insertbatch.StagedAccounts[i].apBillingStreet__c,lstAdpointStageAccountsToAssert[i].apBillingStreet__c,'Different apBillingStreet__c was expected on Stage Account.');
            system.assertEquals(insertbatch.StagedAccounts[i].apActive__c,lstAdpointStageAccountsToAssert[i].apActive__c,'Different apActive__c was expected on Stage Account.');
            system.assertEquals(insertbatch.StagedAccounts[i].AdPoint_Integration_Batch__c,lstAdpointStageAccountsToAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected on Stage Account.');
            
        }
        
        list<AdPoint_Stage_Address__c> lstAdpointStageAddressesToAssert = [SELECT Id,apID__c,SF_Account_Id__c,SF_Address_ID__c,apCustomerId__c,apCity__c,apCountry__c,apStreet1__c,apName__c,AdPoint_Integration_Batch__c FROM AdPoint_Stage_Address__c ORDER BY apID__c];
        system.assertEquals(numOfAccts*numOfAddresses,lstAdpointStageAddressesToAssert.size(),'Different number of Adpoint Stage Addresses was expected.');
        for (Integer i = 0;i < lstAdpointStageAddressesToAssert.size();i++) {
            system.assertEquals(insertbatch.StagedAddresses[i].AdPoint_Integration_Batch__c,lstAdpointStageAddressesToAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected on Stage Address.');
            system.assertEquals(insertbatch.StagedAddresses[i].apID__c,lstAdpointStageAddressesToAssert[i].apID__c,'Different apID__c was expected on Stage Address.');
            system.assertEquals(insertbatch.StagedAddresses[i].apName__c,lstAdpointStageAddressesToAssert[i].apName__c,'Different apName__c was expected on Stage Address.');
            system.assertEquals(insertbatch.StagedAddresses[i].apStreet1__c,lstAdpointStageAddressesToAssert[i].apStreet1__c,'Different apStreet1__c was expected on Stage Address.');
            system.assertEquals(insertbatch.StagedAddresses[i].apCountry__c,lstAdpointStageAddressesToAssert[i].apCountry__c,'Different apCountry__c was expected on Stage Address.');
            system.assertEquals(insertbatch.StagedAddresses[i].apCity__c,lstAdpointStageAddressesToAssert[i].apCity__c,'Different apCity__c was expected on Stage Address.');
            system.assertEquals(insertbatch.StagedAddresses[i].apCustomerId__c,lstAdpointStageAddressesToAssert[i].apCustomerId__c,'Different apCustomerId__c was expected on Stage Address.');
        }
        
        system.assertEquals(numOfAccts,lstAcctsToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsToAssert.size();i++) {
            system.assertEquals(insertbatch.StagedAccounts[i].apID__c,lstAcctsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected.');
            system.assertEquals(false,lstAcctsToAssert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to false.');
            system.assertEquals(insertbatch.StagedAccounts[i].apAccountName__c,lstAcctsToAssert[i].Name,'Different Name was expected.');
            system.assertEquals(insertbatch.StagedAccounts[i].apBillingStreet__c,lstAcctsToAssert[i].BillingStreet,'Different BillingStreet was expected.');
        }
        
        system.debug(loggingLevel.ERROR,lstAddressesToAssert);
        system.assertEquals(numOfAccts*numOfAddresses,lstAddressesToAssert.size(),'Different number of Adpoint_Address__c was expected.');
        for (Integer i = 0;i < lstAddressesToAssert.size();i++) {
            system.assertEquals(insertbatch.StagedAddresses[i].apCountry__c,lstAddressesToAssert[i].Country__c,'Different Country__c was expected.');
            system.assertEquals(insertbatch.StagedAddresses[i].apCity__c,lstAddressesToAssert[i].City__c,'Different apCity__c was expected.');
            system.assertEquals(insertbatch.StagedAddresses[i].apStreet1__c,lstAddressesToAssert[i].Street1__c,'Different Street1__c was expected.');
            system.assertEquals(insertbatch.StagedAddresses[i].apName__c,lstAddressesToAssert[i].Name,'Different Name was expected.');
            system.assertEquals(insertbatch.StagedAddresses[i].apID__c,lstAddressesToAssert[i].AdPoint_Id__c,'Different AdPoint_Id__c was expected.');
            system.assertEquals('test address 2',lstAddressesToAssert[i].Street2__c,'Different Street2__c was expected.');
            system.assertEquals(false,lstAddressesToAssert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to false.');
            if (i < numOfAddresses) {
                system.assertEquals(lstAcctsToAssert[0].Id,lstAddressesToAssert[i].Account__c,'Different Account__c was expected.');
            } else {
                system.assertEquals(lstAcctsToAssert[1].Id,lstAddressesToAssert[i].Account__c,'Different Account__c was expected.');
            }
        }
        
        for (Integer i = 0;i < lstAdpointStageAccountsToAssert.size();i++) {
            system.assertEquals(lstAcctsToAssert[i].Id,lstAdpointStageAccountsToAssert[i].SF_Account_Id__c,'Different SF ID was expected on Stage Account.');
        }
        
        for (Integer i = 0;i < lstAdpointStageAddressesToAssert.size();i++) {
            if (i < numOfAddresses) {
                system.assertEquals(lstAcctsToAssert[0].Id,lstAdpointStageAddressesToAssert[i].SF_Account_Id__c,'Different SF Account ID was expected on Stage Address.');
            } else {
                system.assertEquals(lstAcctsToAssert[1].Id,lstAdpointStageAddressesToAssert[i].SF_Account_Id__c,'Different SF Account ID was expected on Stage Address.');
            }
            system.assertEquals(lstAddressesToAssert[i].Id,lstAdpointStageAddressesToAssert[i].SF_Address_ID__c,'Different SF Address ID was expected on Stage Address.');
        }
        
        
        
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testPositiveAddressesInbound
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Adpoint_Stage_Account__c with 2 related Adpoint_Stage_Contact__c and AdPoint_Stage_CustomField__c according to defined Field Mapping.
    * 2. Fire the inbound synchronization.
    *    Expectations: 2 Accounts were created (with Adpoint ID and custom fields).
    *                  2 Contacts were created (with Adpoint ID and custom fields).
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testPositiveCustomFieldInbound(){
        String testingMethodName = 'testPositiveCustomFieldInbound';

        // CREATE TEST DATA
        //Create Field Mapping
        Integer numOfObject = 1;
        generateMapping();
        generateCustomFieldMapping();
        createCustomSettings();
                
        Id insertbatchId = AdPoint_ServiceHelper.generateInboundBatch(1);
        AdpointIntegrationServices.OutboundSyncBatch insertbatch = AdPoint_ServiceHelper.getBatch(insertbatchId);
        
        // Create 2 new Stage Accounts 
        for(Integer i = 0; i < numOfObject; i++){
            insertbatch.StagedAccounts.add(new AdPoint_Stage_Account__c(
                apAccountName__c='Test Stage Acct '+ i,
                apID__c = 'APACCT' + i,
                AdPoint_Integration_Batch__c = insertBatchid)
            );
        }        
        
        //Create Adpoint Stage Contacts
        for (Integer i = 0;i < numOfObject;i++) {
            insertbatch.StagedContacts.add(new AdPoint_Stage_Contact__c(
                AdPoint_Integration_Batch__c = insertBatchid,
                apID__c = 'APCON_' + i,
                apLastName__c = 'Test Lastname ' + i)
            );
        }
        //insert lstStageContacts;
        //Create Adpoint Stage Opportunities
        List<AdPoint_Stage_Opportunity__c> lstStageOpps = new List<AdPoint_Stage_Opportunity__c>();
        for (Integer i = 0;i < numOfObject;i++) {
            insertbatch.StagedOpportunities.add(new AdPoint_Stage_Opportunity__c(
                AdPoint_Integration_Batch__c = insertBatchid,
                apID__c = 'APOPP_' + i,
                apName__c = 'Test Name ' + i,
                apStageName__c = 'Prospecting')
            );
        }
        
        String strCloseDate = String.valueOf(system.today().addDays(3));
        //Create Adpoint Stage Custom Fields
        for (Integer i = 0;i < numOfObject;i++) {
            insertbatch.StagedCustomFields.add(new AdPoint_Stage_CustomField__c(
                AdPoint_Integration_Batch__c = insertBatchid,
                apName__c = 'virtualField_1__c',
                apValue__c = 'test code EU' + i,
                apObjectType__c = 'Customer',
                apDataType__c = getObjectFieldDataType('Account','AccountNumber'),
                apRecordId__c = 'APACCT' + i)
            );
            insertbatch.StagedCustomFields.add(new AdPoint_Stage_CustomField__c(
                AdPoint_Integration_Batch__c = insertBatchid,
                apName__c = 'virtualField_2__c',
                apValue__c = 'Test Assistant' + i,
                apObjectType__c = 'Contact',
                apDataType__c = getObjectFieldDataType('Contact','AssistantName'),
                apRecordId__c = 'APCON_' + i)
            );
            insertbatch.StagedCustomFields.add(new AdPoint_Stage_CustomField__c(
                AdPoint_Integration_Batch__c = insertBatchid,
                apName__c = 'virtualField_5__c',
                apValue__c = '10.0'+i,
                apObjectType__c = 'Forecast',
                apDataType__c = getObjectFieldDataType('Opportunity','Amount'),
                apRecordId__c = 'APOPP_' + i)
            );
            insertbatch.StagedCustomFields.add(new AdPoint_Stage_CustomField__c(
                AdPoint_Integration_Batch__c = insertBatchid,
                apName__c = 'virtualField_6__c',
                apValue__c = 'true',
                apObjectType__c = 'Forecast',
                apDataType__c = getObjectFieldDataType('Opportunity','IsPrivate'),
                apRecordId__c = 'APOPP_' + i)
            );
            insertbatch.StagedCustomFields.add(new AdPoint_Stage_CustomField__c(
                AdPoint_Integration_Batch__c = insertBatchid,
                apName__c = 'virtualField_8__c',
                apValue__c = strCloseDate,
                apObjectType__c = 'Forecast',
                apDataType__c = getObjectFieldDataType('Opportunity','CloseDate'),
                apRecordId__c = 'APOPP_' + i)
            );
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            AdPoint_ServiceHelper.commitBatch(insertbatch); 
            
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        // prepare map of custom fields by adpoint id
        list<Account> lstAccountToAssert = [SELECT Adpoint_Id__c,AccountNumber FROM Account ORDER BY Adpoint_Id__c];
        system.assertEquals(numOfObject,lstAccountToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0; i < lstAccountToAssert.size(); i++) {
            system.assertEquals('test code EU' + i, lstAccountToAssert[i].AccountNumber, 'Unexpected values on account\'s custom field');
        }

        list<Contact> lstConToAssert = [SELECT Adpoint_Id__c,AssistantName FROM Contact ORDER BY Adpoint_Id__c];
        system.assertEquals(numOfObject,lstConToAssert.size(),'Different number of Contacts was expected.');
        for (Integer i = 0; i < lstConToAssert.size(); i++) {
            system.assertEquals('Test Assistant' + i, lstConToAssert[i].AssistantName, 'Unexpected value on contact\'s custom field');
        }

        list<Opportunity> lstOppToAssert = [SELECT Adpoint_Id__c,Amount,IsPrivate,CLoseDate FROM Opportunity ORDER BY Adpoint_Id__c];
        system.assertEquals(numOfObject,lstOppToAssert.size(),'Different number of Opportunities was expected.');
        for (Integer i = 0; i < lstOppToAssert.size(); i++) {
            system.assertEquals(Decimal.valueOf('10.0'+i), lstOppToAssert[i].Amount, 'Unexpected value on opportunity\'s custom field');
            system.assertEquals(true, lstOppToAssert[i].IsPrivate, 'Unexpected value on opportunity\'s custom field');
            system.assertEquals(Date.valueOf(strCloseDate), lstOppToAssert[i].CLoseDate, 'Unexpected value on opportunity\'s custom field');
        }

        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testPositiveCustomFieldInbound
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Accounts and 1 Client_Agency_Relationship__c between them.
    *    Expectations: AdPoint_Sync_Due__c is set to true before synchronization.
    * 2. Fire the outbound synchronization - all synced records get Adpoint ID.
    *    Expectations: 1 Adpoint_Stage_Batch__c was created.
    *                  2 Adpoint_Stage_Account__c were created (with Adpoint ID).
    *                  1 AdPoint_Stage_Account_Relationship__c was created.
    *                  Accounts are updated with Adpoint ID, AdPoint_Sync_Due__c is set to false.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testPositiveRelationshipOutbound(){
        String testingMethodName = 'testPositiveRelationshipOutbound';

        // CREATE TEST DATA
        //Create Field Mapping
        generateMapping();
        generateCustomFieldMapping();
        insert new List<AdPoint_Field_Mapping__c>{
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
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apAdpoint_Sync_Relationship__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'Adpoint_Sync_Relationship__c',
                Direction__c = 'Outbound'
            )
        };
        createCustomSettings();
        
        delete [SELECT Id FROM AdPoint_Field_Mapping__c WHERE AdPoint_Stage_Object__c  NOT IN ('AdPoint_Stage_Account_Relationship__c','AdPoint_Stage_Account__c')];
        
        // Create new 2 Accounts 
        for(Integer i = 0; i < numOfAccts; i++){
            Account tmpAcct = Adpoint_Test_Helper.CreateAccount('Test Acc '+ i);
            tmpAcct.Adpoint_Id__c = 'APSAID_' + i;
            tmpAcct.Adpoint_Sync_Due__c = false;
            lstAccounts.add(tmpAcct);
        }
        
        //lstAccounts[0].Adpoint_Sync_Relationship__c = true;
        lstAccounts[0].RecordTypeId = AdPoint_Settings.AccRecordTypeId;
        lstAccounts[1].RecordTypeId = AdPoint_Settings.AgencyAccRecordTypeId;
        system.runAs(synchUser) {
            insert lstAccounts;
        }
        
        list<Account> lstAcctsBeforeSync = [SELECT Id,Adpoint_Sync_Due__c FROM Account WHERE Id IN :lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsBeforeSync.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsBeforeSync.size();i++) {
            system.assertEquals(false,lstAcctsBeforeSync[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false.');
        }
        
        map<String,Account> mapAccountById = new map<String,Account>(lstAccounts);
        
        Client_Agency_Relationship__c objCARel = new Client_Agency_Relationship__c();
        objCARel.Client__c = lstAccounts[0].Id;
        objCARel.Agency__c = lstAccounts[1].Id;
        objCARel.Relationship_Status__c = 'Active';
        
        insert objCARel;
        
        lstAcctsBeforeSync = [SELECT Id,Adpoint_Sync_Due__c FROM Account WHERE Id IN :lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsBeforeSync.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsBeforeSync.size();i++) {
            system.assertEquals(true,lstAcctsBeforeSync[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to true.');
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            system.runAs(synchUser){
                AdpointIntegrationServices.OutboundSyncBatch batch = AdpointIntegrationServices.CreatePendingSyncBatch();
                system.debug(loggingLevel.ERROR,batch);
            
                for (Integer i = 0;i < numOfAccts;i++) {
                    batch.StagedAccounts[i].apID__c = 'APSAID_' + String.valueOf(mapAccountById.get(batch.StagedAccounts[i].SF_Account_Id__c).Name.right(1));
                }
                
                AdpointIntegrationServices.ConfirmBatch(batch);
            }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Stage_Batch__c> lstASBtoAssert = [SELECT Id,Integration_Directon__c,Total_Accounts_In_Batch__c,Total_Addresses_In_Batch__c FROM Adpoint_Stage_Batch__c];
        system.assertEquals(1,lstASBtoAssert.size(),'Different number of Adpoint_Stage_Batch__c was expected.');
        system.assertEquals('Outbound',lstASBtoAssert[0].Integration_Directon__c,'Different Integration_Directon__c was expected.');
        system.assertEquals(numOfAccts,lstASBtoAssert[0].Total_Accounts_In_Batch__c,'Different Total_Accounts_In_Batch__c was expected.');
        
        
        list<Adpoint_Stage_Account__c> lstASAtoAssert = [SELECT Id,AdPoint_Integration_Batch__c,SF_Account_Id__c,apID__c FROM Adpoint_Stage_Account__c]; //WHERE SF_Account_Id__c IN: lstAccounts ORDER BY SF_Account_Id__c];
        system.assertEquals(numOfAccts,lstASAtoAssert.size(),'Different number of Adpoint_Stage_Account__c was expected.');
        
        for (Integer i = 0;i < lstASAtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASAtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstAccounts[i].Id,lstASAtoAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSAID_'+i,lstASAtoAssert[i].apID__c,'Different SF_Account_Id__c was expected.');
        }
        
        list<AdPoint_Stage_Account_Relationship__c> lstASRtoAssert = [SELECT Id,AdPoint_Integration_Batch__c,Account_From_Stage__c,Account_From_sfdc__c,Account_To_Stage__c,Account_To_sfdc__c FROM AdPoint_Stage_Account_Relationship__c]; //WHERE SF_Account_Id__c IN: lstAccounts ORDER BY SF_Account_Id__c];
        system.assertEquals(1,lstASRtoAssert.size(),'Different number of AdPoint_Stage_Account_Relationship__c was expected.');
        
        system.assertEquals(lstASBtoAssert[0].Id,lstASRtoAssert[0].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
        system.assertEquals(lstAccounts[0].Id,lstASRtoAssert[0].Account_From_sfdc__c,'Different Account_From_sfdc__c was expected.');
        system.assertEquals(lstAccounts[1].Id,lstASRtoAssert[0].Account_To_sfdc__c,'Different Account_To_sfdc__c was expected.');
        system.assertEquals(lstASAtoAssert[0].Id,lstASRtoAssert[0].Account_From_Stage__c,'Different Account_From_Stage__c was expected.');
        //system.assertEquals(lstASAtoAssert[1].Id,lstASRtoAssert[0].Account_To_Stage__c,'Different Account_To_Stage__c was expected.');
        
        
        list<Account> lstAcctsToAssert = [SELECT Id,Adpoint_Id__c,AdPoint_Sync_Due__c FROM Account WHERE Id IN: lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsToAssert.size();i++) {
            system.assertEquals(false,lstAcctsToAssert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to false after synchronization.');
            system.assertEquals('APSAID_'+i,lstAcctsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c on Account was expected.');
        }
        
        
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testPositiveRelationshipOutbound
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Accounts with 2 related Contact and Opportunities.
    *    Expectations: AdPoint_Sync_Due__c is set to true before synchronization.
    * 2. Fire the outbound synchronization - all synced records get Adpoint ID except for Opportunities.
    *    Expectations: 1 Adpoint_Stage_Batch__c was created.
    *                  2 Adpoint_Stage_Account__c were created (with Adpoint ID).
    *                  2 Adpoint_Stage_Contact__c were created (with Adpoint ID).
    *                  2 AdPoint_Stage_Opportunity__c were created (without Adpoint ID).
    *                  AdPoint_Stage_CustomField__c records were created according to defined Field Mapping.
    *                  Accounts, Contacts are updated with Adpoint ID, AdPoint_Sync_Due__c is set to true (Opp is related to Acct and also Contact).
    *                  Opportunitites have AdPoint_Sync_Due__c set to true.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testNegativeOutboundOppNotOK(){
        String testingMethodName = 'testNegativeOutboundOppNotOK';

        // CREATE TEST DATA
        //Create Field Mapping
        generateMapping();
        generateCustomFieldMapping();
        createCustomSettings();
        
        delete [SELECT Id FROM AdPoint_Field_Mapping__c WHERE AdPoint_Stage_Object__c  NOT IN ('AdPoint_Stage_Opportunity__c','AdPoint_Stage_Account__c','AdPoint_Stage_Contact__c','AdPoint_Stage_CustomField__c')];
        
        // Create new 2 Accounts 
        
        for(integer i = 0; i < numOfAccts; i++){
            Account objAcct = new Account();
                objAcct.Name='Test Acc '+ i;
                objAcct.Validated_Account__c = true;
                objAcct.AccountNumber = 'test code EU' + i;
                objAcct.AdPoint_Sync_Due__c = true;
                objAcct.BillingCountry = 'Slovakia';
                objAcct.BillingStreet = 'Sturova 27';
                objAcct.BillingCity = 'Kosice';
                objAcct.BillingPostalCode = '04001';
                objAcct.Phone = '+421556804111';
                objAcct.Segment__c = 'Assurance';
                objAcct.Action_Calligram__c = 'Mise à jour';
                objAcct.NumberOfEmployees = 100 + i;
            lstAccounts.add(objAcct);
        }
        insert lstAccounts;
        
        map<String,Account> mapAccountById = new map<String,Account>(lstAccounts);
        system.debug(loggingLevel.ERROR,mapAccountById);
        
        for (Integer i = 0;i < numOfContacts;i++) {
            Contact objContact =  new Contact();
                objContact.AccountId = lstAccounts[i].id;
                objContact.LastName='Test Contact '+ i;
                objContact.Email = 'jj@example.com';
                objContact.Title = 'title';
                objContact.Phone = '+3210227469';
                objContact.Salutation = 'jasnost';
                objContact.MailingCountry = 'Slovakia';
                objContact.REF_Function_MKT__c = 'Owner';
                objContact.AssistantName = 'Test Assistant' + i;
                objContact.AdPoint_Id__c = 'APSConID_' + i;
            lstContacts.add(objContact);
        }
        insert lstContacts;
        
        map<String,Contact> mapContactById = new map<String,Contact>(lstContacts);
        
        for (Integer i = 0;i < numOfOpps;i++) {
            Opportunity objOpp = new Opportunity();
                objOpp.Name = 'Test Opp' + i;
                objOpp.Amount = 1000 + i;
                objOpp.StageName = 'Prospecting';
                objOpp.CloseDate = system.today().addDays(10);
                objOpp.Enterprise_Contact_Quote__c = lstContacts[i].Id;
                objOpp.Adpoint_Never_Sync__c = false;
                objOpp.AccountId = lstAccounts[i].Id;
                objOpp.IsPrivate = false;
            lstOpps.add(objOpp);
        }
        
        insert lstOpps;
        
        list<Opportunity> lstOppsAfterInsert = [SELECT Id,Name,Amount,isPrivate,AdPoint_Sync_Due__c FROM Opportunity WHERE Id IN: lstOpps ORDER BY Id];
        for (Integer i = 0;i < lstOppsAfterInsert.size();i++) {
            system.assertEquals(true,lstOppsAfterInsert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true befor sync.');
        }
        map<String,Opportunity> mapOppById = new map<String,Opportunity>(lstOppsAfterInsert);
        
        list<Account> lstAcctsToAssertBeforeSync = [SELECT Id,AdPoint_Never_Sync__c,AdPoint_Sync_Conditions__c,AdPoint_Sync_Due__c FROM Account WHERE ID IN:lstAccounts ORDER BY Id];
        system.debug(loggingLevel.ERROR,lstAcctsToAssertBeforeSync);
        for (Integer i = 0;i < lstAcctsToAssertBeforeSync.size();i++) {
            system.assertEquals(false,lstAcctsToAssertBeforeSync[i].AdPoint_Never_Sync__c,'Different value of AdPoint_Never_Sync__c was expected.');
            system.assertEquals(null,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Conditions__c,'Different value of AdPoint_Sync_Conditions__c was expected.');
            system.assertEquals(true,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Due__c,'Different value of AdPoint_Sync_Due__c was expected.');
        }
        
        list<Contact> lstContactsBeforeSync = [SELECT AdPoint_Sync_Due__c FROM Contact WHERE Id IN :lstContacts];
        for (Integer i = 0;i < lstContactsBeforeSync.size();i++) {
            system.assertEquals(true,lstContactsBeforeSync[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true befor sync.');
        }
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            system.runAs(synchUser){
                
                AdpointIntegrationServices.OutboundSyncBatch batch = AdpointIntegrationServices.CreatePendingSyncBatch();
                system.debug(loggingLevel.ERROR,batch);
            
                for (Integer i = 0;i < numOfAccts;i++) {
                    batch.StagedAccounts[i].apID__c = 'APSAID_' + String.valueOf(mapAccountById.get(batch.StagedAccounts[i].SF_Account_Id__c).Name.right(1));
                }
    
                AdpointIntegrationServices.ConfirmBatch(batch);
            }
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Stage_Batch__c> lstASBtoAssert = [SELECT Id,Contains_Errors__c,Integration_Directon__c,Total_Accounts_In_Batch__c,Total_Addresses_In_Batch__c,Total_Contacts_In_Batch__c FROM Adpoint_Stage_Batch__c];
        system.assertEquals(1,lstASBtoAssert.size(),'Different number of Adpoint_Stage_Batch__c was expected.');
        system.assertEquals('Outbound',lstASBtoAssert[0].Integration_Directon__c,'Different Integration_Directon__c was expected.');
        system.assertEquals(numOfAccts,lstASBtoAssert[0].Total_Accounts_In_Batch__c,'Different Total_Accounts_In_Batch__c was expected.');
        system.assertEquals(numOfContacts,lstASBtoAssert[0].Total_Contacts_In_Batch__c,'Different Total_Addresses_In_Batch__c was expected.');
        //system.assertEquals(true,lstASBtoAssert[0].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        
        list<Adpoint_Stage_Account__c> lstASAtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Account_Id__c FROM Adpoint_Stage_Account__c WHERE SF_Account_Id__c IN: lstAccounts ORDER BY SF_Account_Id__c];
        system.assertEquals(numOfAccts,lstASAtoAssert.size(),'Different number of Adpoint_Stage_Account__c was expected.');
        
        for (Integer i = 0;i < lstASAtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASAtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstAccounts[i].Id,lstASAtoAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSAID_' + i,lstASAtoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASAtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        list<Adpoint_Stage_Contact__c> lstASCtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Contact_Id__c FROM Adpoint_Stage_Contact__c WHERE SF_Contact_Id__c IN: lstContacts ORDER BY SF_Contact_Id__c];
        system.assertEquals(numOfContacts,lstContacts.size(),'Different number of Adpoint_Stage_Contact__c was expected.');
        
        for (Integer i = 0;i < lstASCtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASCtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstContacts[i].Id,lstASCtoAssert[i].SF_Contact_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSConID_' + i,lstASCtoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASCtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        list<AdPoint_Stage_Opportunity__c> lstASOpptoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Opportunity_ID__c FROM AdPoint_Stage_Opportunity__c WHERE SF_Opportunity_ID__c IN: lstOpps ORDER BY SF_Opportunity_ID__c];
        system.assertEquals(numOfOpps,lstASOpptoAssert.size(),'Different number of Adpoint_Stage_Opportunity__c was expected.');
        
        for (Integer i = 0;i < lstASOpptoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASOpptoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstOpps[i].Id,lstASOpptoAssert[i].SF_Opportunity_ID__c,'Different Opportunity__c was expected.');
            system.assertEquals(null,lstASOpptoAssert[i].apID__c,'Different apID__c was expected.');
            //system.assertEquals(true,lstASOpptoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        Account mappedAccount = new Account();
        Contact mappedContact = new Contact();
        Opportunity mappedOpp = new Opportunity();
        list<AdPoint_Stage_CustomField__c> lstASCFtoAssert = [SELECT Id,AdPoint_Integration_Batch__c,SF_Record_Id__c,apName__c,apDataType__c,apObjectType__c,apValue__c FROM AdPoint_Stage_CustomField__c ORDER BY SF_Record_Id__c,apName__c];
        system.assertEquals(2*numOfAccts + numOfContacts + 3*numOfOpps,lstASCFtoAssert.size(),'Different number of AdPoint_Stage_CustomField__c was expected.');
        system.debug(loggingLevel.ERROR,lstASCFtoAssert);
        
        map<String,AdPoint_Stage_CustomField__c> mapCustomFieldByKey = new map<String,AdPoint_Stage_CustomField__c>();
        
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            mapCustomFieldByKey.put(lstASCFtoAssert[i].SF_Record_Id__c + lstASCFtoAssert[i].apName__c,lstASCFtoAssert[i]);
        }
        
        Integer countAccounts = 0;
        Integer countContacts = 0;
        Integer countOpps = 0;
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            system.assertNotEquals(null,lstASCFtoAssert[i].apObjectType__c,'apObjectType__c is null on AdPoint_Stage_CustomField__c.');
            if (lstASCFtoAssert[i].apObjectType__c == 'Customer') {
                countAccounts++;
                mappedAccount = mapAccountById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedAccount.AccountNumber,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(String.valueOf(mappedAccount.NumberOfEmployees),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','AccountNumber'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','NumberOfEmployees'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            } else if (lstASCFtoAssert[i].apObjectType__c == 'Contact') {
                countContacts++;
                mappedContact = mapContactById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedContact.AssistantName,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Contact','AssistantName'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            } else if (lstASCFtoAssert[i].apObjectType__c == 'Forecast') {
                countOpps++;
                mappedOpp = mapOppById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(String.valueOf(mappedOpp.Amount),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_5__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(String.valueOf(mappedOpp.IsPrivate),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_6__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(null,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_7__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','Amount'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_5__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','isPrivate'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_6__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','LeadSource'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_7__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            }
        }
        
        system.assertEquals(2*numOfAccts,countAccounts,'Different number of Custom Fields for Account was expected.');
        system.assertEquals(numOfContacts,countContacts,'Different number of Custom Fields for Contact was expected.');
        system.assertEquals(3*numOfOpps,countOpps,'Different number of Custom Fields for Contact was expected.');
        
        list<Account> lstAcctsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Account WHERE Id IN: lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsToAssert.size();i++) {
            system.assertEquals(true,lstAcctsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals('APSAID_' + i,lstAcctsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Account.');
        }
        
        list<Contact> lstContactsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c,AdPoint_Sync_Conditions__c FROM Contact WHERE Id IN: lstContacts ORDER BY Id];
        system.assertEquals(numOfContacts,lstContactsToAssert.size(),'Different number of Contacts was expected.');
        for (Integer i = 0;i < lstContactsToAssert.size();i++) {
            system.assertEquals(true,lstContactsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization. '+lstContactsToAssert[i].AdPoint_Sync_Conditions__c);
            system.assertEquals('APSConID_' + i,lstContactsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Contacts.');
        }
        
        list<Opportunity> lstOppsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Opportunity WHERE Id IN: lstOpps ORDER BY Id];
        system.assertEquals(numOfOpps,lstOppsToAssert.size(),'Different number of Opps was expected.');
        for (Integer i = 0;i < lstOppsToAssert.size();i++) {
            system.assertEquals(true,lstOppsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals(null,lstOppsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Opp.');
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testNegativeOutboundOppNotOK
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Accounts with 2 related Contact and Opportunities.
    *    Expectations: AdPoint_Sync_Due__c is set to true before synchronization.
    * 2. Fire the outbound synchronization - all synced records get Adpoint ID except for Accounts.
    *    Expectations: 1 Adpoint_Stage_Batch__c was created.
    *                  2 Adpoint_Stage_Account__c were created (without Adpoint ID).
    *                  2 Adpoint_Stage_Contact__c were created (with Adpoint ID).
    *                  2 AdPoint_Stage_Opportunity__c were created (with Adpoint ID).
    *                  AdPoint_Stage_CustomField__c records were created according to defined Field Mapping.
    *                  Contacts and Opportunities are updated with Adpoint ID, AdPoint_Sync_Due__c is set to false.
    *                  Accounts have AdPoint_Sync_Due__c set to true.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testNegativeOutboundAcctNotOK(){
        String testingMethodName = 'testNegativeOutboundAcctNotOK';

        // CREATE TEST DATA
        //Create Field Mapping
        generateMapping();
        generateCustomFieldMapping();
        createCustomSettings();
        
        delete [SELECT Id FROM AdPoint_Field_Mapping__c WHERE AdPoint_Stage_Object__c  NOT IN ('AdPoint_Stage_Opportunity__c','AdPoint_Stage_Account__c','AdPoint_Stage_Contact__c','AdPoint_Stage_CustomField__c')];
        
        // Create new 2 Accounts 
        
        for(integer i = 0; i < numOfAccts; i++){
            Account objAcct = new Account();
                objAcct.Name='Test Acc '+ i;
                objAcct.Validated_Account__c = true;
                objAcct.AccountNumber = 'test code EU' + i;
                objAcct.AdPoint_Sync_Due__c = true;
                objAcct.BillingCountry = 'Slovakia';
                objAcct.BillingStreet = 'Sturova 27';
                objAcct.BillingCity = 'Kosice';
                objAcct.BillingPostalCode = '04001';
                objAcct.Phone = '+421556804111';
                objAcct.Segment__c = 'Assurance';
                objAcct.Action_Calligram__c = 'Mise à jour';
                objAcct.NumberOfEmployees = 100 + i;
            lstAccounts.add(objAcct);
        }
        insert lstAccounts;
        
        map<String,Account> mapAccountById = new map<String,Account>(lstAccounts);
        system.debug(loggingLevel.ERROR,mapAccountById);
        
        for (Integer i = 0;i < numOfContacts;i++) {
            Contact objContact =  new Contact();
                objContact.AccountId = lstAccounts[i].id;
                objContact.LastName='Test Contact '+ i;
                objContact.Email = 'jj@example.com';
                objContact.Title = 'title';
                objContact.Phone = '+3210227469';
                //objContact.REF_Function_MKT__c = 'Account Director';
                objContact.AssistantName = 'Test Assistant' + i;
                objContact.AdPoint_Id__c = 'APSConID_' + i;
            lstContacts.add(objContact);
        }
        insert lstContacts;
        
        map<String,Contact> mapContactById = new map<String,Contact>(lstContacts);
        
        for (Integer i = 0;i < numOfOpps;i++) {
            Opportunity objOpp = new Opportunity();
                objOpp.Name = 'Test Opp' + i;
                objOpp.Amount = 1000 + i;
                objOpp.StageName = 'Prospecting';
                objOpp.CloseDate = system.today().addDays(10);
                objOpp.Enterprise_Contact_Quote__c = lstContacts[i].Id;
                objOpp.Adpoint_Never_Sync__c = false;
                objOpp.AccountId = lstAccounts[i].Id;
                objOpp.IsPrivate = false;
            lstOpps.add(objOpp);
        }
        
        insert lstOpps;
        
        list<Opportunity> lstOppsAfterInsert = [SELECT Id,Name,Amount,isPrivate,AdPoint_Sync_Due__c FROM Opportunity WHERE Id IN: lstOpps ORDER BY Id];
        for (Integer i = 0;i < lstOppsAfterInsert.size();i++) {
            system.assertEquals(true,lstOppsAfterInsert[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true befor sync.');
        }
        map<String,Opportunity> mapOppById = new map<String,Opportunity>(lstOppsAfterInsert);
        
        list<Account> lstAcctsToAssertBeforeSync = [SELECT Id,AdPoint_Never_Sync__c,AdPoint_Sync_Conditions__c,AdPoint_Sync_Due__c FROM Account WHERE ID IN:lstAccounts ORDER BY Id];
        system.debug(loggingLevel.ERROR,lstAcctsToAssertBeforeSync);
        for (Integer i = 0;i < lstAcctsToAssertBeforeSync.size();i++) {
            system.assertEquals(false,lstAcctsToAssertBeforeSync[i].AdPoint_Never_Sync__c,'Different value of AdPoint_Never_Sync__c was expected.');
            system.assertEquals(null,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Conditions__c,'Different value of AdPoint_Sync_Conditions__c was expected.');
            system.assertEquals(true,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Due__c,'Different value of AdPoint_Sync_Due__c was expected.');
        }
        
        list<Contact> lstContactsBeforeSync = [SELECT AdPoint_Sync_Due__c FROM Contact WHERE Id IN :lstContacts];
        for (Integer i = 0;i < lstContactsBeforeSync.size();i++) {
            system.assertEquals(true,lstContactsBeforeSync[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true befor sync.');
        }
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            system.runAs(synchUser){
                
                AdpointIntegrationServices.OutboundSyncBatch batch = AdpointIntegrationServices.CreatePendingSyncBatch();
                system.debug(loggingLevel.ERROR,batch);
                
                for (Integer i = 0;i < numOfContacts;i++) {
                    batch.StagedContacts[i].apID__c = 'APSConID_'+ String.valueOf(mapContactById.get(batch.StagedContacts[i].SF_Contact_Id__c).LastName.right(1));
                }
                
                for (Integer i = 0;i < numOfOpps;i++) {
                    batch.StagedOpportunities[i].apID__c = 'APSOppID_'+ String.valueOf(mapOppById.get(batch.StagedOpportunities[i].SF_Opportunity_ID__c).Name.right(1));
                }
    
                AdpointIntegrationServices.ConfirmBatch(batch);
            }
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Stage_Batch__c> lstASBtoAssert = [SELECT Id,Contains_Errors__c,Integration_Directon__c,Total_Accounts_In_Batch__c,Total_Addresses_In_Batch__c,Total_Contacts_In_Batch__c FROM Adpoint_Stage_Batch__c];
        system.assertEquals(1,lstASBtoAssert.size(),'Different number of Adpoint_Stage_Batch__c was expected.');
        system.assertEquals('Outbound',lstASBtoAssert[0].Integration_Directon__c,'Different Integration_Directon__c was expected.');
        system.assertEquals(numOfAccts,lstASBtoAssert[0].Total_Accounts_In_Batch__c,'Different Total_Accounts_In_Batch__c was expected.');
        system.assertEquals(numOfContacts,lstASBtoAssert[0].Total_Contacts_In_Batch__c,'Different Total_Addresses_In_Batch__c was expected.');
        //system.assertEquals(true,lstASBtoAssert[0].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        
        list<Adpoint_Stage_Account__c> lstASAtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Account_Id__c FROM Adpoint_Stage_Account__c WHERE SF_Account_Id__c IN: lstAccounts ORDER BY SF_Account_Id__c];
        system.assertEquals(numOfAccts,lstASAtoAssert.size(),'Different number of Adpoint_Stage_Account__c was expected.');
        
        for (Integer i = 0;i < lstASAtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASAtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstAccounts[i].Id,lstASAtoAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals(null,lstASAtoAssert[i].apID__c,'Different apID__c was expected.');
            //system.assertEquals(true,lstASAtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        list<Adpoint_Stage_Contact__c> lstASCtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Contact_Id__c FROM Adpoint_Stage_Contact__c WHERE SF_Contact_Id__c IN: lstContacts ORDER BY SF_Contact_Id__c];
        system.assertEquals(numOfContacts,lstContacts.size(),'Different number of Adpoint_Stage_Contact__c was expected.');
        
        for (Integer i = 0;i < lstASCtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASCtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstContacts[i].Id,lstASCtoAssert[i].SF_Contact_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSConID_' + i,lstASCtoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASCtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        list<AdPoint_Stage_Opportunity__c> lstASOpptoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Opportunity_ID__c FROM AdPoint_Stage_Opportunity__c WHERE SF_Opportunity_ID__c IN: lstOpps ORDER BY SF_Opportunity_ID__c];
        system.assertEquals(numOfOpps,lstASOpptoAssert.size(),'Different number of Adpoint_Stage_Opportunity__c was expected.');
        
        for (Integer i = 0;i < lstASOpptoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASOpptoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstOpps[i].Id,lstASOpptoAssert[i].SF_Opportunity_ID__c,'Different Opportunity__c was expected.');
            system.assertEquals('APSOppID_' + i,lstASOpptoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASOpptoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        }
        
        Account mappedAccount = new Account();
        Contact mappedContact = new Contact();
        Opportunity mappedOpp = new Opportunity();
        list<AdPoint_Stage_CustomField__c> lstASCFtoAssert = [SELECT Id,AdPoint_Integration_Batch__c,SF_Record_Id__c,apName__c,apDataType__c,apObjectType__c,apValue__c FROM AdPoint_Stage_CustomField__c ORDER BY SF_Record_Id__c,apName__c];
        system.assertEquals(2*numOfAccts + numOfContacts + 3*numOfOpps,lstASCFtoAssert.size(),'Different number of AdPoint_Stage_CustomField__c was expected.');
        system.debug(loggingLevel.ERROR,lstASCFtoAssert);
        
        map<String,AdPoint_Stage_CustomField__c> mapCustomFieldByKey = new map<String,AdPoint_Stage_CustomField__c>();
        
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            mapCustomFieldByKey.put(lstASCFtoAssert[i].SF_Record_Id__c + lstASCFtoAssert[i].apName__c,lstASCFtoAssert[i]);
        }
        
        Integer countAccounts = 0;
        Integer countContacts = 0;
        Integer countOpps = 0;
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            system.assertNotEquals(null,lstASCFtoAssert[i].apObjectType__c,'apObjectType__c is null on AdPoint_Stage_CustomField__c.');
            if (lstASCFtoAssert[i].apObjectType__c == 'Customer') {
                countAccounts++;
                mappedAccount = mapAccountById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedAccount.AccountNumber,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(String.valueOf(mappedAccount.NumberOfEmployees),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','AccountNumber'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','NumberOfEmployees'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            } else if (lstASCFtoAssert[i].apObjectType__c == 'Contact') {
                countContacts++;
                mappedContact = mapContactById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedContact.AssistantName,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Contact','AssistantName'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            } else if (lstASCFtoAssert[i].apObjectType__c == 'Forecast') {
                countOpps++;
                mappedOpp = mapOppById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(String.valueOf(mappedOpp.Amount),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_5__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(String.valueOf(mappedOpp.IsPrivate),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_6__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(null,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_7__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','Amount'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_5__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','isPrivate'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_6__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Opportunity','LeadSource'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_7__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            }
        }
        
        system.assertEquals(2*numOfAccts,countAccounts,'Different number of Custom Fields for Account was expected.');
        system.assertEquals(numOfContacts,countContacts,'Different number of Custom Fields for Contact was expected.');
        system.assertEquals(3*numOfOpps,countOpps,'Different number of Custom Fields for Contact was expected.');
        
        list<Account> lstAcctsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Account WHERE Id IN: lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsToAssert.size();i++) {
            system.assertEquals(true,lstAcctsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals(null,lstAcctsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Account.');
        }
        
        list<Contact> lstContactsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Contact WHERE Id IN: lstContacts ORDER BY Id];
        system.assertEquals(numOfContacts,lstContactsToAssert.size(),'Different number of Contacts was expected.');
        for (Integer i = 0;i < lstContactsToAssert.size();i++) {
            system.assertEquals(false,lstContactsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals('APSConID_' + i,lstContactsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Contacts.');
        }
        
        list<Opportunity> lstOppsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Opportunity WHERE Id IN: lstOpps ORDER BY Id];
        system.assertEquals(numOfOpps,lstOppsToAssert.size(),'Different number of Opps was expected.');
        for (Integer i = 0;i < lstOppsToAssert.size();i++) {
            system.assertEquals(false,lstOppsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            system.assertEquals('APSOppID_' + i,lstOppsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Opp.');
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testNegativeOutboundAcctNotOK
    
    /**
    * The purpose of this method is to test functionality of Adpoint_Service_Helper_Tests.cls 
    * and verify that behaviour of this trigger produce expected results.
    * Scenario: Create test data and fire the outbound synchronization with Adpoint.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create 2 Accounts with 2 related Contacts.
    *    Expectations: AdPoint_Sync_Due__c is set to true before synchronization.
    * 2. Fire the outbound synchronization - all synced records get Adpoint ID except for 1 Contact.
    *    Expectations: 1 Adpoint_Stage_Batch__c was created.
    *                  2 Adpoint_Stage_Account__c were created (with Adpoint ID).
    *                  2 Adpoint_Stage_Contact__c were created (one with Adpoint ID, the other without Adpoint ID).
    *                  AdPoint_Stage_CustomField__c records were created according to defined Field Mapping.
    *                  1 Account and 1 Contact are updated with Adpoint ID, AdPoint_Sync_Due__c is set to false.
    *                  Second Account is updated with Adpoint ID, but AdPoint_Sync_Due__c is set to true.
    *                  Second Contact has AdPoint_Sync_Due__c set to true.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    @isTest static void testNegativeOutboundChildNotOK(){
        String testingMethodName = 'testNegativeOutboundChildNotOK';

        // CREATE TEST DATA
        //Create Field Mapping
        generateMapping();
        generateCustomFieldMapping();
        createCustomSettings();
        
        delete [SELECT Id FROM AdPoint_Field_Mapping__c WHERE AdPoint_Stage_Object__c  NOT IN ('AdPoint_Stage_Opportunity__c','AdPoint_Stage_Account__c','AdPoint_Stage_Contact__c','AdPoint_Stage_CustomField__c')];
        
        // Create new 2 Accounts 
        
        for(integer i = 0; i < numOfAccts; i++){
            Account objAcct = new Account();
                objAcct.Name='Test Acc '+ i;
                objAcct.Validated_Account__c = true;
                objAcct.AdPoint_Sync_Due__c = true;
                objAcct.NumberOfEmployees = 100 + i;
                objAcct.BillingCountry = 'Slovakia';
                objAcct.BillingStreet = 'Sturova 27';
                objAcct.BillingCity = 'Kosice';
                objAcct.BillingPostalCode = '04001';
                objAcct.Phone = '+421556804111';
                objAcct.Segment__c = 'Assurance';
                objAcct.Action_Calligram__c = 'Mise à jour';
            lstAccounts.add(objAcct);
        }
        insert lstAccounts;
        
        map<String,Account> mapAccountById = new map<String,Account>(lstAccounts);
        system.debug(loggingLevel.ERROR,mapAccountById);
        
        for (Integer i = 0;i < numOfContacts;i++) {
            Contact objContact =  new Contact();
                objContact.AccountId = lstAccounts[i].id;
                objContact.LastName='Test Contact '+ i;
                objContact.Email = 'jj@example.com';
                objContact.Title = 'title';
                objContact.Phone = '+3210227469';
                //objContact.REF_Function_MKT__c = 'Account Director';
                objContact.AssistantName = 'Test Assistant' + i;
                //objContact.AdPoint_Id__c = 'APSConID_' + i;
            lstContacts.add(objContact);
        }
        insert lstContacts;
        
        map<String,Contact> mapContactById = new map<String,Contact>(lstContacts);
        
        
        list<Account> lstAcctsToAssertBeforeSync = [SELECT Id,AdPoint_Never_Sync__c,AdPoint_Sync_Conditions__c,AdPoint_Sync_Due__c FROM Account WHERE ID IN:lstAccounts ORDER BY Id];
        system.debug(loggingLevel.ERROR,lstAcctsToAssertBeforeSync);
        for (Integer i = 0;i < lstAcctsToAssertBeforeSync.size();i++) {
            system.assertEquals(false,lstAcctsToAssertBeforeSync[i].AdPoint_Never_Sync__c,'Different value of AdPoint_Never_Sync__c was expected.');
            system.assertEquals(null,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Conditions__c,'Different value of AdPoint_Sync_Conditions__c was expected.');
            system.assertEquals(true,lstAcctsToAssertBeforeSync[i].AdPoint_Sync_Due__c,'Different value of AdPoint_Sync_Due__c was expected.');
        }
        
        list<Contact> lstContactsBeforeSync = [SELECT AdPoint_Sync_Due__c FROM Contact WHERE Id IN :lstContacts];
        for (Integer i = 0;i < lstContactsBeforeSync.size();i++) {
            system.assertEquals(true,lstContactsBeforeSync[i].AdPoint_Sync_Due__c,'AdPoint_Sync_Due__c is not set to true befor sync.');
        }
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        //RUN TEST
        Test.startTest();
        
            system.runAs(synchUser){
                
                AdpointIntegrationServices.OutboundSyncBatch batch = AdpointIntegrationServices.CreatePendingSyncBatch();
                system.debug(loggingLevel.ERROR,batch);
            
                for (Adpoint_Stage_Account__c tmp : batch.StagedAccounts) {
                    system.debug(LoggingLevel.ERROR, tmp.SF_Account_Id__c);
                    tmp.apID__c = 'APSAID_' + mapAccountById.get(tmp.SF_Account_Id__c).Name.right(1);
                }
                
                for (Integer i = 0;i < numOfContacts;i++) {
                    if (mapContactById.get(batch.StagedContacts[i].SF_Contact_Id__c).LastName.right(1) == '0') {
                        batch.StagedContacts[i].apID__c = 'APSConID_'+ mapContactById.get(batch.StagedContacts[i].SF_Contact_Id__c).LastName.right(1);
                    }
                }
    
                AdpointIntegrationServices.ConfirmBatch(batch);
            }
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        Test.stopTest();

        //ASSERTS
        list<Adpoint_Stage_Batch__c> lstASBtoAssert = [SELECT Id,Contains_Errors__c,Integration_Directon__c,Total_Accounts_In_Batch__c,Total_Addresses_In_Batch__c,Total_Contacts_In_Batch__c FROM Adpoint_Stage_Batch__c];
        system.assertEquals(1,lstASBtoAssert.size(),'Different number of Adpoint_Stage_Batch__c was expected.');
        system.assertEquals('Outbound',lstASBtoAssert[0].Integration_Directon__c,'Different Integration_Directon__c was expected.');
        system.assertEquals(numOfAccts,lstASBtoAssert[0].Total_Accounts_In_Batch__c,'Different Total_Accounts_In_Batch__c was expected.');
        system.assertEquals(numOfContacts,lstASBtoAssert[0].Total_Contacts_In_Batch__c,'Different Total_Addresses_In_Batch__c was expected.');
        //system.assertEquals(true,lstASBtoAssert[0].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        
        
        list<Adpoint_Stage_Account__c> lstASAtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Account_Id__c FROM Adpoint_Stage_Account__c WHERE SF_Account_Id__c IN: lstAccounts ORDER BY SF_Account_Id__c];
        system.assertEquals(numOfAccts,lstASAtoAssert.size(),'Different number of Adpoint_Stage_Account__c was expected.');
        
        for (Integer i = 0;i < lstASAtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASAtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstAccounts[i].Id,lstASAtoAssert[i].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals('APSAID_' + i,lstASAtoAssert[i].apID__c,'Different apID__c was expected.');
            system.assertEquals(false,lstASAtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
        }
        
        list<Adpoint_Stage_Contact__c> lstASCtoAssert = [SELECT Id,Contains_Errors__c,apID__c,AdPoint_Integration_Batch__c,SF_Contact_Id__c FROM Adpoint_Stage_Contact__c WHERE SF_Contact_Id__c IN: lstContacts ORDER BY SF_Contact_Id__c];
        system.assertEquals(numOfContacts,lstContacts.size(),'Different number of Adpoint_Stage_Contact__c was expected.');
        
        for (Integer i = 0;i < lstASCtoAssert.size();i++) {
            system.assertEquals(lstASBtoAssert[0].Id,lstASCtoAssert[i].AdPoint_Integration_Batch__c,'Different AdPoint_Integration_Batch__c was expected.');
            system.assertEquals(lstContacts[i].Id,lstASCtoAssert[i].SF_Contact_Id__c,'Different SF_Account_Id__c was expected.');
            system.assertEquals(false,lstASCtoAssert[i].Contains_Errors__c,'Different value of Contains_Errors__c was expected.');
            if (i == 0) {
                system.assertEquals('APSConID_' + i,lstASCtoAssert[i].apID__c,'Different apID__c was expected.');
            } else {
                system.assertEquals(null,lstASCtoAssert[i].apID__c,'Different apID__c was expected.');              
            }
        }
        
        Account mappedAccount = new Account();
        Contact mappedContact = new Contact();
        list<AdPoint_Stage_CustomField__c> lstASCFtoAssert = [SELECT Id,AdPoint_Integration_Batch__c,SF_Record_Id__c,apName__c,apDataType__c,apObjectType__c,apValue__c FROM AdPoint_Stage_CustomField__c ORDER BY SF_Record_Id__c,apName__c];
        system.assertEquals(2*numOfAccts + numOfContacts,lstASCFtoAssert.size(),'Different number of AdPoint_Stage_CustomField__c was expected.');
        system.debug(loggingLevel.ERROR,lstASCFtoAssert);
        
        map<String,AdPoint_Stage_CustomField__c> mapCustomFieldByKey = new map<String,AdPoint_Stage_CustomField__c>();
        
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            mapCustomFieldByKey.put(lstASCFtoAssert[i].SF_Record_Id__c + lstASCFtoAssert[i].apName__c,lstASCFtoAssert[i]);
        }
        
        Integer countAccounts = 0;
        Integer countContacts = 0;
        for (Integer i = 0;i < lstASCFtoAssert.size();i++) {
            system.assertNotEquals(null,lstASCFtoAssert[i].apObjectType__c,'apObjectType__c is null on AdPoint_Stage_CustomField__c.');
            if (lstASCFtoAssert[i].apObjectType__c == 'Customer') {
                countAccounts++;
                mappedAccount = mapAccountById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedAccount.AccountNumber,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(String.valueOf(mappedAccount.NumberOfEmployees),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','AccountNumber'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_1__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Account','NumberOfEmployees'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_4__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            } else if (lstASCFtoAssert[i].apObjectType__c == 'Contact') {
                countContacts++;
                mappedContact = mapContactById.get(lstASCFtoAssert[i].SF_Record_Id__c);
                system.assertEquals(mappedContact.AssistantName,mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apValue__c,'Field was not mapped correctly.');
                system.assertEquals(getObjectFieldDataType('Contact','AssistantName'),mapCustomFieldByKey.get(lstASCFtoAssert[i].SF_Record_Id__c + 'virtualField_2__c').apDataType__c,'Field apDataType__c was not mapped correctly.');
            }
        }
        
        system.assertEquals(2*numOfAccts,countAccounts,'Different number of Custom Fields for Account was expected.');
        system.assertEquals(numOfContacts,countContacts,'Different number of Custom Fields for Contact was expected.');
        
        list<Account> lstAcctsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Account WHERE Id IN: lstAccounts ORDER BY Id];
        system.assertEquals(numOfAccts,lstAcctsToAssert.size(),'Different number of Accounts was expected.');
        for (Integer i = 0;i < lstAcctsToAssert.size();i++) {
            if (i == 0) {
                system.assertEquals(false,lstAcctsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
            } else {
                system.assertEquals(true,lstAcctsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to true after synchronization.');         
            }
            system.assertEquals('APSAID_' + i,lstAcctsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Account.');
        }
        
        list<Contact> lstContactsToAssert = [SELECT Id,Adpoint_Sync_Due__c,Adpoint_Id__c FROM Contact WHERE Id IN: lstContacts ORDER BY Id];
        system.debug(loggingLevel.ERROR,lstContactsToAssert);
        system.assertEquals(numOfContacts,lstContactsToAssert.size(),'Different number of Contacts was expected.');
        for (Integer i = 0;i < lstContactsToAssert.size();i++) {
            if (i == 0) {
                system.assertEquals(false,lstContactsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to false after synchronization.');
                system.assertEquals('APSConID_' + i,lstContactsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Contacts.');
            } else {
                system.assertEquals(true,lstContactsToAssert[i].Adpoint_Sync_Due__c,'Adpoint_Sync_Due__c was not set to true after synchronization.');          
                system.assertEquals(null,lstContactsToAssert[i].Adpoint_Id__c,'Different Adpoint_Id__c was expected on Contacts.');
            }
        }
        
        //GOVERNOR_LIMITS
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows()); 
    }//end testNegativeOutboundChildNotOK
    
    static void generateCustomFieldMapping() {
        insert new List<AdPoint_Field_Mapping__c>{
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_1__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'AccountNumber',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_1__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'AccountNumber',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_4__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'NumberOfEmployees',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_4__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'NumberOfEmployees',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_2__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'AssistantName',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_2__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'AssistantName',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_5__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'Amount',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_5__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'Amount',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_6__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'IsPrivate',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_6__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'IsPrivate',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_7__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'LeadSource',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_7__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'LeadSource',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_8__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'CloseDate',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_1__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Street2__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c',       
                AdPoint_Stage_Object_Field__c = 'virtualField_1__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Street2__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'SF_Address_ID__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'SF_Account_ID__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Account__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apCountry__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Country__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apCity__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'City__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apStreet1__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Street1__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apName__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apID__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'AdPoint_Id__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apCountry__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Country__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apCity__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'City__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apStreet1__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Street1__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Address__c',       
                AdPoint_Stage_Object_Field__c = 'apName__c',
                SalesForce_Object__c = 'AdPoint_Address__c',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Inbound'
            )
        };
    }

    static void generateMapping() {
        Adpoint_Test_Helper.CreateFieldMappingData();
    }
        
}