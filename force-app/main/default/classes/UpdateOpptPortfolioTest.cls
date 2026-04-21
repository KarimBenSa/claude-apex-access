@isTest
private class UpdateOpptPortfolioTest{
    @isTest static void isFieldUpdated(){                                   
        Account dummyAcc = new Account();
        dummyAcc.Name = 'Dummy_Account';
        dummyAcc.SIRET__c = '53173990200017';
        dummyAcc.NAF_code2__c = '1254987';
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
        EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
      LocaleSidKey='en_US', ProfileId = p.Id, 
        TimeZoneSidKey='America/Los_Angeles', UserName='updateoppt@portf.test');
        u.Portfolio__c = 'ARTSTP - SECTEUR TAMPON PC ARTOIS';
		insert u;      
        insert dummyAcc;
        System.runAs(u) {
            test.startTest();
            Opportunity newOppt = new Opportunity();
            newOppt.Name = 'Dummy_Oppt';
            newOppt.AccountId = dummyAcc.Id;
            Date now = Date.today();
            now.addDays(2);
            newOppt.CloseDate = now;
            newOppt.StageName = 'Negotiation';
            insert newOppt;
            test.stopTest();
            Opportunity insertedOppt = [select Portfolio__c from Opportunity where Id = :newOppt.Id];
            User user = [select Portfolio__c from User where Id = :Userinfo.getUserId()];
            System.debug(System.LoggingLevel.DEBUG, user);
        System.debug(System.LoggingLevel.DEBUG, user.Portfolio__c);
        System.debug(System.LoggingLevel.DEBUG, insertedOppt.Portfolio__c);
        System.assert(user.Portfolio__c != null, 'User has no portfolio');
        System.assert(insertedOppt.Portfolio__c != null, 'Portfolio did not update');
        System.assertEquals(user.Portfolio__c, insertedOppt.Portfolio__c, 'Portfolio has wrong value');
        }
        
    }
    
    @isTest static void isFieldNotUpdated(){                                   
        Account dummyAcc = new Account();
        dummyAcc.Name = 'Dummy_Account';
        dummyAcc.SIRET__c = '53173990200017';
        dummyAcc.NAF_code2__c = '1254987';
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
        EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
      LocaleSidKey='en_US', ProfileId = p.Id, 
        TimeZoneSidKey='America/Los_Angeles', UserName='updateoppt@portf.test');
        u.Portfolio__c = 'ARTSTP - SECTEUR TAMPON PC ARTOIS';
		insert u;      
        insert dummyAcc;
        System.runAs(u) {
            test.startTest();
            Opportunity newOppt = new Opportunity();
            newOppt.Name = 'Dummy_Oppt';
            newOppt.AccountId = dummyAcc.Id;
            newOppt.Portfolio__c = 'CST2 - PUBLICITE COMMERCIALE';
            Date now = Date.today();
            now.addDays(2);
            newOppt.CloseDate = now;
            newOppt.StageName = 'Negotiation';
            insert newOppt;
            test.stopTest();
            Opportunity insertedOppt = [select Portfolio__c from Opportunity where Id = :newOppt.Id];
            User user = [select Portfolio__c from User where Id = :Userinfo.getUserId()];
            System.debug(System.LoggingLevel.DEBUG, user);
            System.debug(System.LoggingLevel.DEBUG, user.Portfolio__c);
            System.debug(System.LoggingLevel.DEBUG, insertedOppt.Portfolio__c);
            System.assert(user.Portfolio__c != null, 'User has no portfolio');
            System.assert(insertedOppt.Portfolio__c != null, 'Oppt has no portfolio');
            System.assertEquals('CST2 - PUBLICITE COMMERCIALE', insertedOppt.Portfolio__c, 'Portfolio should not have changed');
        }
    }
}