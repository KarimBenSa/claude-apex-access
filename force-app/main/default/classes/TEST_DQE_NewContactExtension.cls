@isTest
global class TEST_DQE_NewContactExtension{
    
     global class GenericMock implements HttpCalloutMock{
        public String json;
        public GenericMock(String myJSON){
            json=myJSON;
            
        }
       global HTTPResponse respond(HTTPRequest request) {
    	// Create a fake response
        HttpResponse response = new HttpResponse();
        response.setStatusCode(201);
        response.setHeader('Content-Type', 'application/json');
        response.setBody(json);
        return response; 
       }
   }
	@testSetup static void setup(){
		Account account = new Account(Name = 'test', Phone = '1234567', Non_Profit_Making__c = true,Type = 'Customer',BillingCountry='Belgium');
		insert account;
		Contact contact = new Contact(LastName = 'test', AccountId = account.Id, Ciblage_Preferred_Contact__c = true);
		insert contact;
	}

	@isTest static void testCheckEmail(){
		Contact contact = [SELECT Id, MailingStreet, MailingPostalCode, MailingCity, MailingCountry FROM Contact WHERE LastName = 'test'];
		ApexPages.currentPage().getParameters().put('id', contact.Id);
		ApexPages.StandardController stdContact = new ApexPages.StandardController(contact);
		DQE_NewContactExtension dqeController = new DQE_NewContactExtension(stdContact);

		Test.setMock(HttpCalloutMock.class, new statusEmailMock());
		Test.startTest();
			dqeController.email = 'test@test.com';
			dqeController.checkEmail();
		Test.stopTest();
	}

	@isTest static void testCheckPhone(){
		Contact contact = [SELECT Id, MailingStreet, MailingPostalCode, MailingCity, MailingCountry FROM Contact WHERE LastName = 'test'];
		ApexPages.currentPage().getParameters().put('id', contact.Id);
		ApexPages.StandardController stdContact = new ApexPages.StandardController(contact);
		DQE_NewContactExtension dqeController = new DQE_NewContactExtension(stdContact);

		Test.setMock(HttpCalloutMock.class, new successValidatePhone ());
		Test.startTest();
			dqeController.accountName = 'test';
			dqeController.phone = '023335566';
			dqeController.checkPhone();
		Test.stopTest();

	}

	@isTest static void testCheckPhone2(){
		Contact contact = [SELECT Id, MailingStreet, MailingPostalCode, MailingCity, MailingCountry FROM Contact WHERE LastName = 'test'];
		ApexPages.currentPage().getParameters().put('id', contact.Id);
		ApexPages.StandardController stdContact = new ApexPages.StandardController(contact);
		DQE_NewContactExtension dqeController = new DQE_NewContactExtension(stdContact);

		Test.setMock(HttpCalloutMock.class, new GenericMock ('{"1": {"TelOrigine": "0475666666", "Tel": "04 75 66 66 66", "IdError": 0}}'));
		Test.startTest();
			dqeController.accountName = 'test';
			dqeController.phone = '023335566';
			dqeController.checkPhone();
		Test.stopTest();

	}
    
    
	@isTest static void testCheckMobile(){
		Contact contact = [SELECT Id, MailingStreet, MailingPostalCode, MailingCity, MailingCountry FROM Contact WHERE LastName = 'test'];
		ApexPages.currentPage().getParameters().put('id', contact.Id);
		ApexPages.StandardController stdContact = new ApexPages.StandardController(contact);
		DQE_NewContactExtension dqeController = new DQE_NewContactExtension(stdContact);

		Test.setMock(HttpCalloutMock.class, new GenericMock ('{"1": {"TelOrigine": "0475666666", "Tel": "04 75 66 66 66", "IdError": 2}}'));
		Test.startTest();
			dqeController.accountName = 'test';
			dqeController.mobile = '023335566';
			dqeController.checkMobile();
		Test.stopTest();

	}
    
    @isTest static void testCheckMobile2(){
		Contact contact = [SELECT Id, MailingStreet, MailingPostalCode, MailingCity, MailingCountry FROM Contact WHERE LastName = 'test'];
		ApexPages.currentPage().getParameters().put('id', contact.Id);
		ApexPages.StandardController stdContact = new ApexPages.StandardController(contact);
		DQE_NewContactExtension dqeController = new DQE_NewContactExtension(stdContact);

		Test.setMock(HttpCalloutMock.class, new GenericMock ('{"1": {"TelOrigine": "0475666666", "Tel": "04 75 66 66 66", "IdError": 0}}'));
		Test.startTest();
		dqeController.accountName = 'test';
		dqeController.mobile = '023335566';
		dqeController.checkMobile();
		dqeController.accountBillingAddress();
		dqeController.emailValidateDQE = dqeController.phoneValidateDQE = dqeController.mobileValidateDQE = true; 
		dqeController.save();
		ApexPages.currentPage().getParameters().put('id', null);
		dqeController.accountBillingAddress();
		Test.stopTest();

	}
}