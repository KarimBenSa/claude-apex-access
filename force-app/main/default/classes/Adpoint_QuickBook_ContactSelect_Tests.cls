/**
* This class contains unit tests for validating the behavior of ‘Adpoint_QuickBook_ContactSelect.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
*/

@isTest
public class Adpoint_QuickBook_ContactSelect_Tests
{   
    public static String goodAccID;
    public static String accIdWithMoreThan50Contacts;
    public static String accWithNoContacts;
    static integer numOfAcct = 1;
    static integer numOfContract = 3;
    static list<Account> listAccounts = new list<Account>();
    static list<Contract> listContracts = new list<Contract>();
    static Id acctRecordTypeId = AdPoint_Settings.AccRecordTypeId; 
    
    /*@testSetup*/ static void createTestData() {
        
        /*Create Account*/
        for(Integer i=0;i<numOfAcct;i++){
            Account objAcct = new Account();
                objAcct.Name = 'Account'+string.ValueOf(i);
                objAcct.RecordTypeId = acctRecordTypeId; 
                objAcct.Validated_Account__c = true; 
            listAccounts.add(objAcct);
                
        }
        insert listAccounts;
        
        /*Create Contract*/
        for(Integer i=0;i<numOfContract;i++){
            Contract objContract = new Contract();
                objContract.Status = 'Prepared';
                objContract.AccountID = listAccounts[0].id; 
                objContract.StartDate = system.today();
                objContract.ContractTerm = 4;   
                objContract.AdPoint_Id__c = Adpoint_Test_Helper.getUniqueId();                      
            listContracts.add(objContract);
                
        }
        insert listContracts;
        
    }

    /**
    *   If parameter 'adtype' is invalid (not set, or setted as empty string), page will show error message: 'Ad Type Is Missing'.
    */
    @isTest
    static void testBadAdType(){
        String badAdType = '';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_QuickBook_ContactSelect);

        ApexPages.currentPage().getParameters().put('adtype', badAdType);

        Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();
        List<ApexPages.Message> msgs = ApexPages.getMessages();

        boolean isMsgShown = false;
         for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Ad type is missing.')) isMsgShown = true;
        }

        system.assert(isMsgShown, 'Error about missing ad type was not fire');
        Test.stopTest();    
    }// testBadAdType()

    /**
    *   If parameter 'accId' is invalid (not set, or setted as empty string), and param 'adtype' is valid, page will show error message: 'Account Id  is missing.'.
    */  
    @isTest
    static void testBadAccIdType(){
        String badAccID = '';
        String someAdType = 'notnull';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_QuickBook_ContactSelect);

        ApexPages.currentPage().getParameters().put('accid', badAccID);
        ApexPages.currentPage().getParameters().put('adtype', someAdType);

        Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();
        List<ApexPages.Message> msgs = ApexPages.getMessages();

        boolean isMsgShown = false;
         for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Account Id  is missing.')) isMsgShown = true;
        }

        system.assert(isMsgShown, 'Error about missing Account ID was not fire');
        Test.stopTest();    
    }// testBadAccIdType()


    /**
    *   If parameter 'accId' is valid, but the account, that we pass through the page param has not contacts, and not really valid for Contact Select logic.  
    *   To pass this test, controller field shomMessage must equals: 'No Contacts found.<br>'.
    */  
    @isTest
    static void testSearchContactsForEmptyConAccount(){

        Account a = new Account(Name='NoContacts');
        insert a;
        accWithNoContacts = a.id;

        String someAdType = 'notnull';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_QuickBook_ContactSelect);

        ApexPages.currentPage().getParameters().put('accid', accWithNoContacts);
        ApexPages.currentPage().getParameters().put('adtype', someAdType);

        Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();
        
        system.assertEquals('No Contacts found.<br>', controller.ContactsShowMessage, 'How can we find contacts of the account with no contacts related to it?');
        Test.stopTest();
    }// testSearchContactsForEmptyConAccount()
    
    /**
    *   This method checks, that when parameters is valid, but the account, that we pass through the page param has more than 50 contacts, and not really valid for Contact Select logic.  
    *   To pass this test, controller field shomMessage must equals: 'There is more then 50 contact. Please be more specific for search.<br>'.
    */
    @isTest
    static void testSearchContactsForAccountWithAlotOfContacts(){

        Account b = new Account(Name='MoreThan50Contacts');
        insert b;
        
        List<Contact> contacts = new List<Contact>();
        accIdWithMoreThan50Contacts = b.id;
        for(Integer i = 1; i < 82; i++){
            contacts.add(new Contact(AccountId=accIdWithMoreThan50Contacts, LastName=String.valueOf(i)));
        }
        insert contacts;

        String someAdType = 'notnull';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_QuickBook_ContactSelect);

        ApexPages.currentPage().getParameters().put('accid', accIdWithMoreThan50Contacts);
        ApexPages.currentPage().getParameters().put('adtype', someAdType);

        Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();
        
        system.assertEquals('There is more than 50 contacts. Please be more specific for search.<br>', controller.ContactsShowMessage, 'Should not be working with account, that has more than 50 contacts');
        Test.stopTest();
    }// testSearchContactsForAccountWithAlotOfContacts()

    /**
    *   This method checks, that when parameters is valid and the account, that we pass through the page param is valid, and  valid for Contact Select logic.  
    *   To pass this test, controller field shomMessage must must be empty, but not null.
    */
    @isTest
    static void testSearchContactsForValidAccount(){

        Account b = new Account(Name='Valid');
        insert b;
        
        List<Contact> contacts = new List<Contact>();
        accIdWithMoreThan50Contacts = b.id;
        for(Integer i = 1; i < 32; i++){
            contacts.add(new Contact(AccountId=accIdWithMoreThan50Contacts, LastName=String.valueOf(i), FirstName=String.valueOf(i)));
        }
        insert contacts;

        String someAdType = 'notnull';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_QuickBook_ContactSelect);

        ApexPages.currentPage().getParameters().put('accid', accIdWithMoreThan50Contacts);
        ApexPages.currentPage().getParameters().put('adtype', someAdType);

        Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();

        controller.ContactsSearchString = '2';
        controller.searchContacts();    
        system.assertEquals('', controller.ContactsShowMessage, 'Message should be empty string, not null or string with length > 0');
        Test.stopTest();
    } // testSearchContactsForValidAccount()

    /**
    *   This method checks, that when Account has a Client Product wil be created a new pick list for Client Product Select Option with client product Id and client product Name.
    */
    /*@isTest 
    static void ClientAndBrand(){
        //changed record type from "Prospective Client" to "Enterprise Vlan"
        Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
        
        Account a = new Account(Name='Valid',
                                 RecordTypeId = clientRecordTypeId );
        insert a;
          
        Brand__c b = new Brand__c (Name = 'Test Brand',
                                Account__c = a.id);
        insert b;
        
        Client_product__c c = new Client_product__c (
                                    Name = 'Test Product Name',
                                    Account__c = a.id,
                                    Brand__c = b.id
                                    );
        insert c;
               
        String someAdType = 'notnull';

        Test.startTest();
        
        Test.setCurrentPage(Page.Adpoint_QuickBook_ContactSelect);

        ApexPages.currentPage().getParameters().put('accid', a.id);
        ApexPages.currentPage().getParameters().put('adtype', someAdType);

        Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();
        system.assertEquals(2, controller.pickListForClientProduct.size());  
        
        controller.POref = 'test1';
        controller.selectedClientProduct = 'test2';
        
        Test.stoptest();
          
    }// ClientAndBrand() */
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_QuickBook_ContactSelect.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id which has 3 Contracts. Click on Quick booking button.
    * Expectations: There will be 3 Contracts in popup.
    * 2. Type Contract Number of first Contract into filter.
    * Expectations: There will be 1 Contract in popup.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveSearchContracts() {
        String unitTestName = 'testPositiveSearchContracts';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        String someAdType = 'notnull';
        
        list<Contract> lstContractsInserted = [SELECT Id,ContractNumber FROM Contract WHERE Id = :listContracts[0].Id];
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_QuickBook_ContactSelect;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('adtype', someAdType);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();
            controller.searchContracts();
            system.assertEquals(numOfContract,controller.lstContracts.size(),'Different number of Contracts was expected.');
            controller.ContractsSearchString = String.ValueOf(lstContractsInserted[0].ContractNumber);
            controller.searchContracts();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assertEquals(1,controller.lstContracts.size(),'Different number of Contracts was expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveSearchContracts
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_QuickBook_ContactSelect.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id which has 25 Contracts. Click on Quick booking button.
    * Expectations: There will be 10 Contracts in popup end message will be displayed.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveSearchContracts25() {
        String unitTestName = 'testPositiveSearchContracts25';
        
        //CREATE TEST DATA
        numOfContract = 25;
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        String someAdType = 'notnull';
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_QuickBook_ContactSelect;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('adtype', someAdType);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_QuickBook_ContactSelect controller = new Adpoint_QuickBook_ContactSelect();
            controller.searchContracts();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assertEquals(10,controller.lstContracts.size(),'Different number of Contracts was expected.');
        system.assertEquals('There is more than 10 contracts. Please be more specific for search.<br>', controller.ContractsShowMessage, 'Different message was expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveSearchContracts25
    
}