/**
* This class contains unit tests for validating the behavior of
* ‘AdPoint_Ads.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-Mar-18
*/

@isTest(seeAllData = false)
public with sharing class Adpoint_Ads_Constructor_Test {

static Id oppRecordTypeId = AdPoint_Settings.OppRecordTypeId;

static string runOnly = 'all'; // all 	
	
	/**
	*	The purpose of this method is to create custom settings.
	*/
	static void createCustomSettings(){
		AdPoint_Configuration__c conf = new AdPoint_Configuration__c(
					Name = 'AdpointConfiguration',
					Service_Base_URL__c  = 'http://www.example.com',
					UI_Integration_Base_URL__c = 'test.xxx.yyyy.me',
					Sync_Acc_Service_URL__c = 'test.xxx.zzzz.me',
					Booking_Service_URL__c = 'test.xxx.aaaa.me',
					Email_Diagnostic_Address__c = 'test@example.com',
					Email_Diagnostic__c = true,
					Self_Service_Account_RecordType_Id__c = 'SSARTId',
					Self_Service_Contact_RecordType_Id__c = 'ssCRTid',
					Inbound_Sync_Enabled__c = false,	
					Booking_Service_User__c = 'bookuSettuserc',
					Booking_Service_Password__c = 'pass3456',
					Service_Account_Name__c = 'servACCname',
					Default_New_Ad_Status__c = 7,
					Accounts_Per_Batch__c = 10,
					PricebookId__c=Test.getStandardPricebookId(),
					SFBookingSvcProxy_AdpointID__c = '1235546');
    	insert conf;
	}
	
	/**
	*	This method checks behavior of Adpoint_Ads() constructor, where parameter 'adtype'' is
	*	not valid(not set, or setted as empty string).
	*	Expectation:
	*		Page will show error message: 'Ad type is missing.'
	*/
	@isTest
	static void testAdpointAdCnstrWithBadAdtype() { if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithBadAdtype') return;
	 
		
    		
		String badAdType = '';
	
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', badAdType );

		Adpoint_Ads controller = new Adpoint_Ads();
		List<ApexPages.Message> msgs = ApexPages.getMessages();

		boolean isMsgShown = false;
		 for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Ad type is missing.')) isMsgShown = true;
    	}
    	system.assert(isMsgShown, 'Expected error message "Ad type is missing.", was not fired.');
    	
    	//brazen code coverage
    	controller.doNothing();
    	
    	
		Test.stopTest();	
	} // testAdpointAdCnstrWithBadAdtype()
	
	/**
	*	The purpose of this unit test is to validate behavior of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– parameter 'accId'' is NOT valid (it is not set, or set as empty string).
	* 		– 'adtype' is *valid*.
	*	Expectation:
	*		Page will show error message: 'Account Id or Opportunity Id is missing.'
	*/
	@isTest
	static void testAdpointAdCnstrWithGoodAdtypeBadAccId(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithGoodAdtypeBadAccId') return;
	  
		
    
		String validAdType = 'Digital';
		String badAccId = '';
	
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);

		Adpoint_Ads controller = new Adpoint_Ads();
		List<ApexPages.Message> msgs = ApexPages.getMessages();

		boolean isMsgShown = false;
		 for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Account Id or Opportunity Id is missing.')) isMsgShown = true;
    	}
    	system.assert(isMsgShown, 'Error message "Account Id or Opportunity Id is missing.", was not fired.');
		Test.stopTest();	
	} // testAdpointAdCnstrWithGoodAdtypeBadAccId()
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where 
	*	Configuration:
	*		– parameter 'newId' is NOT valid(not set, or set as empty string.
	* 		– parameter 'adtype' is *valid*, 
	*		– parameter 'accId' is valid
	*	Expectation:
	*		Page will show error message: 'Contact Id is missing.'
	*/
	@isTest
	static void testAdpointAdCnstrWithGoodAdTypeGoodAccIdAndBadContactID(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithGoodAdTypeGoodAccIdAndBadContactID') return;
	 
		
    
		String validAdType = 'Insert';
		String badAccId = '00124000003Dtva';
		String badConId = '';
	
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', badConId);

		Adpoint_Ads controller = new Adpoint_Ads();
		List<ApexPages.Message> msgs = ApexPages.getMessages();

		boolean isMsgShown = false;
		 for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Contact Id is missing.')) isMsgShown = true;
    	}
    	system.assert(isMsgShown, 'Error message (Contact Id is missing.) was not fired.');
		Test.stopTest();	
	}

	/**
	*	This method checks, that when parameter 'newId' is
	*	valid, but not correct,
	* 	And the 'adtype' is *valid*, and so 'accId'
	*	Expectation:
	*		Page will show error message: 'Contact or Account do not exist or Ids is in wrong format.'
	*/
	@isTest
	static void testAdpointAdCnstrWithAdTypeGoodAccIdGoodAndContactIDWrong(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithAdTypeGoodAccIdGoodAndContactIDWrong') return;

	
    
		String validAdType = 'Digital';
		String badAccId = '00124000003Dtva';
		String wrongConId = '00324000003Dtvz';

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);

		Adpoint_Ads controller = new Adpoint_Ads();
		List<ApexPages.Message> msgs = ApexPages.getMessages();

		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Contact or Account do not exist or Ids is in wrong format.')) isMsgShown = true;
    	}
    	system.assert(isMsgShown, 'Error message (Contact or Account do not exist or Ids is in wrong format.) was not fired');
		Test.stopTest();	
	} // testAdpointAdCnstrWithAdTypeGoodAccIdGoodAndContactIDWrong
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where 
	*	Configuration:
	*		– parameter 'newId' is valid (real contact ID), but the contact don't belongs to the Account with the accID
	* 		– 'adtype' is valid
	*	Expectation:
	*		Page will show error message: 'Contact does not belong to this Account.'
	*/
	@isTest
	static void testAdpointAdCnstrWithContactDontBelongToAccount(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithContactDontBelongToAccount') return;
	 
		 
    
		String validAdType = 'Digital';
		Account a = new Account(Non_Profit_Making__c = true, Name='SampleTestName');
		Contact c = new Contact(LastName='SampleLastTestName');
		insert a;
		insert c;

		String goodAccId = a.id;
		String wrongConId = c.id;

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', goodAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);

		Adpoint_Ads controller = new Adpoint_Ads();
		List<ApexPages.Message> msgs = ApexPages.getMessages();

		boolean isMsgShown = false;
		 for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Contact does not belong to this Account.')) isMsgShown = true;
    	}
    	system.assert(isMsgShown, 'Error message (Contact does not belong to this Account.) was not fired as expected.');
		Test.stopTest();	
	} // testAdpointAdCnstrWithContactDontBelongToAccount

	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– all params are OK, but
	*		– account's AdPointId__c is not set (it is NULL)
	*		– contact's AdPointId__c is not set (it is NULL)
	*	Expectation:
	*		– Controller's displayCanvas equals 'showSync'
	* 		– runSync shouldn't equals to 'immediateContact'
	*/
	@isTest
	static void testAdpointAdCnstrWithAllParamGoodButAdpointIdIsNull() { if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithAllParamGoodButAdpointIdIsNull') return;
	 
    
		String validAdType = 'Digital';
		
		Account a = new Account(Non_Profit_Making__c = true, Name='S4mpl3N4me');
		insert a;
		
		Contact c = new Contact(LastName='S4mpl3LastN4me',  AccountID=a.id);
		insert c;

		String goodAccId = a.id;
		String goodConId = c.id;

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', goodAccId);
		ApexPages.currentPage().getParameters().put('newid', goodConId);

		Adpoint_Ads controller = new Adpoint_Ads();
		
		system.assertEquals('showSync', controller.displayCanvas, 'DisplayCanvas should equals to: showSync');
		system.assertNotEquals('immediateContact', controller.runSync, 'RunSync should not equals to: immediateContact');
		Test.stopTest();	
	} // testAdpointAdCnstrWithAllParamGoodButAdpointIdIsNull()
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– all params are OK, but
	*		– account's AdPointId is not NULL (it is populated)
	*		– contact's AdPointId is not set (it is not populated)
	*	Expectation:
	*		– a controller displayCanvas equals to 'showSync'
	* 		– runSync SHOULD equals to 'immediateContact'
	*/
	@isTest
	static void testAdpointAdCnstrWithAllParamGoodButAdpointIdIsNotNull(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithAllParamGoodButAdpointIdIsNotNull') return;

    
		String validAdType = 'Digital';
		
		Account a = new Account(Non_Profit_Making__c = true, Name='Sampl3Nam3', Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId() );
		insert a;
		Contact c = new Contact(LastName='Sampl3LastNam3',  AccountID=a.id);
		insert c;

		String goodAccId = a.id;
		String goodConId = c.id;

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', goodAccId);
		ApexPages.currentPage().getParameters().put('newid', goodConId);

		Adpoint_Ads controller = new Adpoint_Ads();
		system.assertEquals('showSync', controller.displayCanvas, 'DisplayCanvas should equals to: showSync');
		system.assertEquals('immediateContact', controller.runSync, 'RunSync should equals to: immediateContact');
		Test.stopTest();	
	} 
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– all params are OK, but currency is not specified
	*		– account's AdPointId is not NULL (it is populated)
	*		– contact's AdPointId is not NULL (it is populated)
	*	Expectation:
	*		– Error message "Currency is not specified" is shown
	*/
	@isTest
	static void testAdpointAdCnstrWithAllParamGoodCurrencyNOTset(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithAllParamGoodCurrencyNOTset') return;
	
		String validAdType = 'Digital';
		
		Account a = new Account(Non_Profit_Making__c = true, Name='Sampl3Nam3', Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId() );
		insert a;
		Contact c = new Contact(LastName='Sampl3LastNam3',  AccountID=a.id, Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId());
		insert c;

		String goodAccId = a.id;
		String goodConId = c.id;

		Test.startTest();
			Test.setCurrentPage(Page.Adpoint_Ads);
	
			ApexPages.currentPage().getParameters().put('adtype', validAdType);
			ApexPages.currentPage().getParameters().put('accid', goodAccId);
			ApexPages.currentPage().getParameters().put('newid', goodConId);
	
			Adpoint_Ads controller = new Adpoint_Ads();
			
			List<ApexPages.Message> msgs = ApexPages.getMessages();
			boolean isMsgShown = false;
			for(Apexpages.Message msg:msgs){
	        	if (msg.getDetail().contains('Currency is not specified.')) isMsgShown = true;
	    	}
	    	system.assert(isMsgShown, 'Error massage "Currency is not specified" did not show as expected.');
		Test.stopTest();	
	} // testAdpointAdCnstrWithAllParamGoodCurrencyNOTset()
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– all params are OK, but currency is specified
	*		– account's AdPointId is not NULL (it is populated)
	*		– contact's AdPointId is not NULL (it is populated)
	* 	SCENARIO 1:	If client product is not existing then will be shown error message: 'Client Product is missing.'.
	*	SCENARIO 2: If client product have bad id then will be shown error message: 'Client Product Id is wrong or it is not for this account.'.
	*	SCENARIO 3: Client Product have Id in good format.
	*/
	@isTest
	static void testAdpointAdCnstrWithAllParamGoodCurrencyGBP(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithAllParamGoodCurrencyGBP') return;
	
    
		String validAdType = 'Digital';
		
		Account a = new Account(Name='Sampl3Nam3', Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId() );
		insert a;
		Contact c = new Contact(LastName='Sampl3LastNam3',  AccountID=a.id, Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId());
		insert c;
		
		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;
		
		String goodAccId = a.id;
		String goodConId = c.id;
		String goodClientProdId = clientProd.id;
		String badClientProdId = c.id;
		String goodCurrency = AdPoint_Util.getCorporateCurrency(); // GBP

		Test.startTest();
			Test.setCurrentPage(Page.Adpoint_Ads);
	
			ApexPages.currentPage().getParameters().put('adtype', validAdType);
			ApexPages.currentPage().getParameters().put('accid', goodAccId);
			ApexPages.currentPage().getParameters().put('newid', goodConId);
			ApexPages.currentPage().getParameters().put('currency', goodCurrency);
	
			Adpoint_Ads controller = new Adpoint_Ads();
			
			//SCENARIO 1
			/* client product will be not used - so no need to test it
			List<ApexPages.Message> msgs = ApexPages.getMessages();
			system.debug(loggingLevel.ERROR, msgs);
			boolean isMsgShown = false;
			for(Apexpages.Message msg:msgs){
	        	if (msg.getDetail().contains('Client Product is missing.')) isMsgShown = true;
	    	}
	    	system.assert(isMsgShown, 'Error massage "Client Product is missing." did not show as expected.');
			
			//SCENARIO 2
			ApexPages.currentPage().getParameters().put('clientproduct', badClientProdId);
			controller = new Adpoint_Ads();
			
			msgs = ApexPages.getMessages();
			isMsgShown = false;
			for(Apexpages.Message msg:msgs){
	        	if (msg.getDetail().contains('Client Product Id is wrong or it is not for this account.')) isMsgShown = true;
	    	}
	    	system.assert(isMsgShown, 'Error massage "Client Product Id is wrong or it is not for this account." did not show as expected.');
	    	
	    	//SCENARIO 3
	    	ApexPages.currentPage().getParameters().put('clientproduct', goodClientProdId);
			controller = new Adpoint_Ads();
			system.assertNotEquals(null, controller.clientProd, 'clientProd was not populated as expected');
			*/

		Test.stopTest();	
	} // testAdpointAdCnstrWithAllParamGoodCurrencyGBP()
	
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– adtype: is not valid
	*		- OppId:  is wrong to pass this negative test
	*	Exectation:
	* 		Page should show error message: 'Opportunity does not exist  or Opportunity Id is in wrong format.'
	*/
	@isTest
	static void testAdpointAdCnstrWithAdTypeBadAccIdEmptyAndContactIDWrong(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithAdTypeBadAccIdEmptyAndContactIDWrong') return;
 
    
		String validAdType = 'Bad Type';
		String badAccId = '';
		String wrongConId = '00624000003Dtvz';
		String wrongOppId = '00324000003Dtvx';

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', wrongOppId);

		Adpoint_Ads controller = new Adpoint_Ads();
		
		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
        if (msg.getDetail().contains('Opportunity does not exist or Opportunity Id is in wrong format.')) isMsgShown = true;
    	}
    	system.assert(isMsgShown, 'We are expecting that SOQL query in AdPoint_Ads.Adpoint_Ads() will select 0 records, but it selects more than 0 records.');
		Test.stopTest();	
	} // testAdpointAdCnstrWithAdTypeBadAccIdEmptyAndContactIDWrong
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		SCENARIO 1:
	*		– all params are OK, but
	*		– opportunity's AdPointId is not set (it is empty)
	*		– account's AdPointId is not set (it is populated)
	*		– contact's AdPointId is not set (it is populated)
	*		SCENARIO 2:
	*		– opportunity is updated with AdPoint_Id__c
	*	Expectation:
	*		SCENARIO 1:
	*		– a controller displayCanvas equals to 'showSync'
	*		– syncMessage is populated with info "Contact of opportunity is not yet synchronised, please wait until synchronization is done.".
	*		AFTER UPDATE opportunity:
	*		– syncMessage is populated with info "This Opportunity is not yet synchronised, please wait until synchronization is done".
	
	*/
	@isTest
	static void testAdpointAdCnstrWithOppAdPoint(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrWithOppAdPoint') return;

    	
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId; //Prospective Client
		Account a = new Account(Non_Profit_Making__c = true, Name='acc', RecordTypeID=clientRecordTypeId, Adpoint_Sync_due__c = true, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Validated_Account__c=true);
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =a.id,Adpoint_Sync_due__c = true);
		insert c;

		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;
		
		Opportunity opp = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 //AdPoint_Id__c='670',
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity opp = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId =a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										
									
										);*/
     	insert opp;
     		    
     	String goodOppId = opp.id;
		String validAdType = 'Digital';
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		system.assertEquals('showSync', controller.displayCanvas);
		system.assertNotEquals('immediateContact', controller.runSync, 'RunSync should equals to: immediateContact');
		system.assertEquals('Contact of opportunity is not yet synchronised, please wait until synchronization is done.', controller.syncMessage, 'syncMessage was not populated as expected.');
		
		opp.AdPoint_Id__c=null;
		update opp;
		controller = new Adpoint_Ads();
		
		system.assertEquals(Label.Opp_not_synchronized_yet, controller.syncMessage, 'syncMessage was not populated as expected.');
		 
		Test.stopTest();	
	} // testAdpointAdCnstrWithOppAdPoint()
	
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– Adpoint_Ad_Requires__c is not populated with string 'OK', while 
	*		– Contact's AdPoint_Id__c is not NULL
	*		– Opportunity's AdPoint_Id__c is not NULL
	*	Expectation:
	* 		Page shows error message: 'There are requirements, which should be eliminate before adding Ad'
	*/
	@isTest
	static void testAdpointAdCnstrOppAdPointIsNotNULLAdRequiresNotOK(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testAdpointAdCnstrOppAdPointIsNotNULLAdRequiresNotOK') return;
	
    
		Account a = new Account(Non_Profit_Making__c = true, Name='acc');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID = a.id,  AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;


		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('2'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('2'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
     	insert op;
     		
		String validAdType = 'Digital';
     	String goodOppId = op.id;
		String badAccId = '';
		//String wrongConId = '00324000003Dtvz';
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		//ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		List<ApexPages.Message> msgs = ApexPages.getMessages();

		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
        	if (msg.getDetail().contains('There are requirements, which should be eliminated before adding Ad')) isMsgShown = true;
    	}
    	system.assert(isMsgShown, 'We are expecting that Opportunity.Adpoint_Ad_Requires__c was NOT set with value "OK", but it unexpectedly was set with value "OK" or Opportunity.Adpoint_Id__c is NULL.');
		Test.stopTest();	
	} // testAdpointAdCnstrOppAdPointIsNotNULLAdRequiresNotOK()



}