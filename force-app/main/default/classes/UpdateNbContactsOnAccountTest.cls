/**
* 
* Test to validate the trigger UpdateNbContactsOnAccount
* Ensure that number of contacts is correct on account.
*/
@isTest
public class UpdateNbContactsOnAccountTest {
    static List<Contact> lstCont = new List<Contact>();
    
    static void init(){
        Account acc1 = new Account(Name='AccTest1',Phone='555',BillingCountry='Belgium');
        lstCont = new List<Contact>();
        insert acc1;
        
        Contact cont1 = new Contact (FirstName = 'cont1',LastName = 'test',AccountId = acc1.Id,Email = 'cont1@mail.com');
        Contact cont2 = new Contact (FirstName = 'cont2',LastName = 'test',AccountId = acc1.Id,Email = 'cont2@mail.com');
        lstCont.add(cont1);
        lstCont.add(cont2);
        insert lstCont;
    }
    // test on insert event contact
    static testMethod void testOnInserted() {
        init();
        Test.startTest();
        //check the number of contacts is correct on account
        Account acc1 =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:lstCont.get(0).AccountId ];
        System.assertEquals(2, acc1.Number_of_contacts__c);
        Test.stopTest();                
    }
    // test on update event contact
    static testMethod void testOnUpdated() {
        init();
        Account acc2 = new Account(Name='AccTest2',Phone='555',BillingCountry='Belgium');
        insert acc2;
        Test.startTest();
        
        Contact cont1 = lstCont.get(0);
        Account previousAccount =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:cont1.AccountId ];
        
        //we change the company for the contact
        cont1.AccountId = acc2.Id;
        update cont1;
        previousAccount =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:previousAccount.Id ];
        acc2 =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:acc2.Id ];
        
        System.assertEquals(1, previousAccount.Number_of_contacts__c);
        System.assertEquals(1, acc2.Number_of_contacts__c);
        
        Test.stopTest();                
        
        
    }    
    // test on delete event contact
    static testMethod void testOnDeleted() {
        init();
        Test.startTest();
        delete lstCont.get(0);
        
        //check the number of contacts is correct on account
        Account acc1 =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:lstCont.get(0).AccountId ];
        System.assertEquals(1, acc1.Number_of_contacts__c);
        Test.stopTest();                
        
    }
    // test on delete when no contacts on account exist.
    static testMethod void testOnDeleted2(){
        init();
        delete lstCont.get(0);
        delete lstCont.get(1);
        
        Test.startTest();
        
        Account acc1 =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:lstCont.get(0).AccountId ];
        
        System.assertEquals(0, acc1.Number_of_contacts__c);
        Test.stopTest();                
    }
    
    // test on Undelete event contact
    static testMethod void testOnUnDeleted() {
        init();
        Test.startTest();
        delete lstCont.get(0);
        Account acc1 =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:lstCont.get(0).AccountId ];
        
        System.assertEquals(1, acc1.Number_of_contacts__c);
        undelete lstCont.get(0);
        acc1 =  [SELECT ID ,Number_of_contacts__c FROM ACCOUNT WHERE ID=:lstCont.get(0).AccountId ];
        System.assertEquals(2, acc1.Number_of_contacts__c);
        Test.stopTest();                
        
    }
    
    
    
    
}