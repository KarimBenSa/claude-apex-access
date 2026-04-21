//2018-Jul-16   Alzbeta Sarnikova: changed field mapping
@isTest
private class AdPoint_Navigator_Tests {
 
//
    private static Account acc;
    private static Contact con;
    private static Opportunity opp;
    
    private static Id batchid;
    //private static boolean setupRun = false;

    static testMethod void TestCountAccountsToSync() {
        //setup();
        integer theCount = AdPoint_Navigator.getCountOfAccountsToSync();
        //System.assert(theCount > 0); 
    }

    static testMethod void TestGetAccountsToSync() {
        Account[] accs  = AdPoint_Navigator.getAccountDataForOutboundSync([SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1].Id);
        System.assert(accs.Size() > 0);
    }
    
    
    static testMethod void TestGetBatch() {
        
        insert new List<AdPoint_Field_Mapping__c>{
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apAccountName__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(// required becouse null pointer
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apID__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'AdPoint_id__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(// required becouse null pointer
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'apLastname__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'LastName',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(// required becouse null pointer
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',       
                AdPoint_Stage_Object_Field__c = 'apClosingDate__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'CloseDate',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(// required becouse null pointer
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Account_Relationship__c',      
                AdPoint_Stage_Object_Field__c = 'Account_From_sfdc__c',
                SalesForce_Object__c = 'Client_Agency_Relationship__c',
                SalesForce_Object_Field__c = 'Client__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(// required becouse null pointer
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Account_Relationship__c',
                AdPoint_Stage_Object_Field__c = 'Account_To_sfdc__c',
                SalesForce_Object__c = 'Client_Agency_Relationship__c',
                SalesForce_Object_Field__c = 'Agency__c',
                Direction__c = 'Outbound'
            )
        };
        
        Test.startTest();
        Account myacc = AdPoint_Test_Helper.CreateAccount('test account'); 
        insert myacc;
            
        Id thisBatchid = AdPoint_ServiceHelper.generateOutboundBatch(3,myacc.Id);
        Test.stopTest();
    }

    static testMethod void TestGetFieldMappings() {
        //setup();
        map<string,string> fieldMappings = AdPoint_Navigator.getStagingTableFieldMappings('AdPoint_Stage_Contact__c', true);            
        //System.assert(fieldMappings.Keyset().Size() > 0); 
    }
    

    static testMethod void Coverage()
    {
        //setup();
        acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        AdPoint_Navigator.getAccountsAndAdPointIds(new string[] {Acc.Id + ''});
        AdPoint_Navigator.getPreSyncedAccounts(new string[] {Acc.Id + ''});
        AdPoint_Navigator.getPreSyncedContacts(new string[] {[SELECT Id FROM Contact WHERE AccountId = :Acc.Id LIMIT 1].Id + ''});
        AdPoint_Navigator.getPreSyncedOppOrtunities(new string[] {[SELECT Id FROM Opportunity WHERE AccountId = :Acc.Id LIMIT 1].Id + ''});
        AdPoint_Navigator.getAccountSyncStatus(new string[] {Acc.Id + ''}, true);
        AdPoint_Navigator.getAccountSyncStatus(new string[] {Acc.Id + ''}, false);
        AdPoint_Navigator.getOrderHeaderByAdPointId('134');
        AdPoint_Navigator.getBatchesToDelete();
    }   
    
    
    @TestSetup
    private static void setup()
    {
    
        //if (setupRun)
        //  return;
    
        acc = new Account( 
                                    Name = 'Test Account',
                                    AdPoint_Sync_Due__c = true,
                                    BillingCountry = 'Slovakia',
                                    BillingStreet = 'Sturova 27',
                                    BillingCity = 'Kosice',
                                    BillingPostalCode = '04001',
                                    Phone = '+421556804111',
                                    Segment__c = 'Assurance',
                                    Action_Calligram__c = 'Mise à jour'
                                    );
                                                                                            
                                                        
        upsert Acc;
        
        con = new Contact (
                                    FirstName = 'Joe',
                                    LastName = 'Smith',
                                    Title = 'Mr.',
                                    AccountId = Acc.Id,
                                    Email = 'test@test.com',
                                    Salutation = 'jasnost',
                                    MailingCountry = 'Slovakia',
                                    REF_Function_MKT__c = 'Owner',                                                     
                                    AdPoint_Sync_Due__c = true
                                    );
        
        
        upsert con;
        
        upsert new Opportunity (
                                    AccountId = acc.id,
                                    Name = 'test Opp',
                                    StageName = 'New',
                                    CloseDate = Date.Today(),
                                    Account_Contact__c  = con.id,
                                    AdPoint_Sync_Due__c = true
                                    );

        //2018-Jul-16   Alzbeta Sarnikova: changed field mapping                                        
        /*insert new List<AdPoint_Field_Mapping__c>{
            new   AdPoint_Field_Mapping__c(
                                            AdPoint_Stage_Object__c = 'AdPoint_Stage_Account__c',
                                            AdPoint_Stage_Object_field__c = 'apAccountname__c',
                                            Direction__c = 'Outbound',
                                            SalesForce_Object__c = 'Account',
                                            SalesForce_Object_Field__c = 'Name'),
            new  AdPoint_Field_Mapping__c(
                                            AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                                            AdPoint_Stage_Object_field__c = 'apFirstName__c',
                                            Direction__c = 'Outbound',
                                            SalesForce_Object__c = 'Contact',
                                            SalesForce_Object_Field__c = 'FirstName')
            ,new  AdPoint_Field_Mapping__c(
                                            AdPoint_Stage_Object__c = 'Adpoint_Stage_Account_Relationship__c',
                                            AdPoint_Stage_Object_field__c = 'Type__c',
                                            Direction__c = 'Outbound',
                                            SalesForce_Object__c = 'Client_Agency_Relationship__c',
                                            SalesForce_Object_Field__c = 'Self_Service_Relationships__c')
        };
        */
        generateMapping();
        
        batchid = AdPoint_ServiceHelper.generateOutboundBatch(3,null);
        
        //setupRun = true;  
            
    }
    
    static void generateMapping() {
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
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingCity__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCity',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingCountry__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCountry',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingZip__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingPostalCode',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingStreet__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingStreet',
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
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'apEmail__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Email',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'apPhone__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Phone',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',       
                AdPoint_Stage_Object_Field__c = 'SF_Opportunity_id__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',       
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',       
                AdPoint_Stage_Object_Field__c = 'apClosingDate__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'CloseDate',
                Direction__c = 'Outbound'
            ),
            // inbound
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'apLastname__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'LastName',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'apFirstname__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'FirstName',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'apEmail__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Email',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',       
                AdPoint_Stage_Object_Field__c = 'apId__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Adpoint_Id__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apAccountName__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingCity__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCity',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingCountry__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCountry',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingZip__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingPostalCode',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apBillingStreet__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingStreet',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',       
                AdPoint_Stage_Object_Field__c = 'apID__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'AdPoint_id__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',       
                AdPoint_Stage_Object_Field__c = 'apId__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AdPoint_Id__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',       
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',       
                AdPoint_Stage_Object_Field__c = 'apClosingDate__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'CloseDate',
                Direction__c = 'Inbound'
            )
        };
    }
}