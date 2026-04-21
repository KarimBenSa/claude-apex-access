@isTest
private class AccountDeleteTriggersTest {

    static testMethod void TestTrigger() {
        
        Account A = new account(Non_Profit_Making__c = true);
        A.Name = 'test Account A';
        
        Account B = new account(Non_Profit_Making__c = true);
        B.Name = 'test Account B';

        Account C = new account(Non_Profit_Making__c = true);
        C.Name = 'test Account C';

            insert A;
            insert B;
            insert C;
            
            delete A;         
            merge B  C;
            
            delete B;
            

        
    }
}