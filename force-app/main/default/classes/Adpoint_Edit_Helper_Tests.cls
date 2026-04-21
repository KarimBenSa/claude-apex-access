/**
* This class contains unit tests for validating the behavior of ‘Adpoint_Edit_Helper.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 11, 2015
* Changes: Jun 8, 2015		Add new test method testErrorMessageForEditOrder()
*/

@isTest
private class Adpoint_Edit_Helper_Tests{
	
	static Id oppRecordTypeId = AdPoint_Settings.OppRecordTypeId;
	
	/**
	*	This method checks, that without id parameter on page, it will catch the exception, and put apexpages message: 'Id is missing.'.
	*/
	@isTest
	static void testConstructorWithoutID(){
		
		Test.startTest();
		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);
		
		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		
		for(Apexpages.Message msg:msgs){
        	if (msg.getDetail().contains('Id is missing.')) isMsgShown = true;
    	}

    	system.assert(isMsgShown, 'Message should be shown and exception must be caught');

		Test.stopTest();	
	}// testConstructorWithoutID()

	/**
	*	This method checks, that with id parameter on page, it will set recordId field to external parameter.
	*/
	@isTest
	static void testConstructorWithID(){
		Test.startTest();

		ApexPages.currentPage().getParameters().put('id', 'testId');

		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);
		
    	system.assertEquals(controller.recordId, 'testId');

		Test.stopTest();	
	}// testConstructorWithID()

	/**
	*	This method assures, that with invalid id parameter on page, when we call doRedirect message it returns null.
	*/
	@isTest
	static void testDoRediredWithInvalidID(){
		
		Test.startTest();

		ApexPages.currentPage().getParameters().put('id', 'testId');

		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);
    	system.assertEquals(controller.doRedirect(), null);

		Test.stopTest();	
	}// testDoRediredWithInvalidID()

	/**
	*	This method assures, that with OLI id parameter on page, when we call doRedirect message it returns null. OLI's Status is Confirmed.
	*/
	@isTest
	static void testDoRediredWithConfirmedOLI_ID(){
		
		Test.startTest();

		// Prepare data:
		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;


		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
        								 Product__c = cliPr.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',
										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	Product2 product2 = new Product2(Name='test',	 IsActive = true);

  		insert product2;
  	
     	PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false);
     	insert pbe;

     	OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='9443', 
     														OpportunityID=op.id, 
     														Quantity=8, 
     														TotalPrice=800, 
     														PricebookEntryId=pbe.id,
     														Status__c = 'Confirmed');
		insert oli;

		ApexPages.currentPage().getParameters().put('id', oli.Id);

		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);


    	system.assertEquals(controller.doRedirect(), null);

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		
		for(Apexpages.Message msg:msgs){
        	if (msg.getDetail().contains('Ad was already booked, so you are unable to edit it on pipeline level. ')) isMsgShown = true;
    	}

    	system.assert(isMsgShown, 'OLI status is Confirmed, but it returns not null pagereference');

		Test.stopTest();	
	}// testDoRediredWithConfirmedOLI_ID()

	/**
	*	This method assures, that with OLI id parameter on page,  when we call doRedirect message it returns valid pagereference. OLI's Status isn't Confirmed.
	*/
	@isTest
	static void testDoRediredWithNotConfirmedOLI_ID(){
		
		Test.startTest();

		// Prepare data:
		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;


		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
        								 Product__c = cliPr.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',
										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	Product2 product2 = new Product2(Name='test',	 IsActive = true);

  		insert product2;
  	
     	PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false);
     	insert pbe;

     	OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='9443', 
     														OpportunityID=op.id, 
     														Quantity=8, 
     														TotalPrice=800, 
     														PricebookEntryId=pbe.id,
     														Status__c = 'Test');
		insert oli;

		ApexPages.currentPage().getParameters().put('id', oli.Id);

		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);


		Pagereference pr = new Pagereference('/apex/Adpoint_Ads');
		pr.getParameters().put('adid', oli.Adpoint_Id__c);
		pr.getParameters().put('oppid', oli.OpportunityId);
		pr.getParameters().put('adtype', oli.Ad_Type__c);
		pr.getParameters().put('orderid', oli.AdPoint_Order_Id__c);
		pr.setRedirect(true);

    	system.assertEquals(controller.doRedirect().getParameters().get('adid'), pr.getParameters().get('adid'));
    	system.assertEquals(controller.doRedirect().getParameters().get('oppid'), pr.getParameters().get('oppid'));
    	system.assertEquals(controller.doRedirect().getParameters().get('adtype'), pr.getParameters().get('adtype'));
    	system.assertEquals(controller.doRedirect().getParameters().get('orderid'), pr.getParameters().get('orderid'));

		Test.stopTest();	
	} // testDoRediredWithNotConfirmedOLI_ID()

	/**
	*	This method assures, that with AdPoint_Order_Line__c id parameter on page, when we call doRedirect message it returns valid pagereference. Account__c is null.
	*/
	@isTest
	static void testDoRediredWithOrderLineWithNullAccount_c(){
		
		Test.startTest();

		// Prepare data:
		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;


		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
        								 Product__c = cliPr.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',
										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	Adpoint_Order_Header__c order = new Adpoint_Order_Header__c(
     		AdPoint_Id__c = '994',
     		Opportunity__c = op.id,
     		Name = 'Test'
     		);

     	insert order;

		 AdPoint_Order_Line__c tempAd = new AdPoint_Order_Line__c(
				AdPoint_Id__c = '994', 
				AdPoint_Order__c = order.id, 
				Ad_Name__c = 'adname',
				Opportunity__c = op.id
			);	
		 insert tempAd;

		ApexPages.currentPage().getParameters().put('id', tempAd.Id);

		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);

		Pagereference pr = new Pagereference('/apex/Adpoint_Ads');
		pr.getParameters().put('orderadid', tempAd.Adpoint_Id__c);
		pr.getParameters().put('oppid', tempAd.Opportunity__c);
		pr.getParameters().put('adtype', tempAd.Ad_Type__c);
		pr.setRedirect(true);

    	system.assertEquals(controller.doRedirect().getParameters().get('orderadid'), pr.getParameters().get('orderadid'));
    	system.assertEquals(controller.doRedirect().getParameters().get('oppid'), pr.getParameters().get('oppid'));
    	system.assertEquals(controller.doRedirect().getParameters().get('adtype'), pr.getParameters().get('adtype'));
    
		Test.stopTest();	
	}// testDoRediredWithOrderLineWithNullAccount_c()

	/**
	*	This method assures, that with AdPoint_Order_Line__c id parameter on page, when we call doRedirect message it returns valid pagereference. Account__c is not null.
	*/
	@isTest
	static void testDoRediredWithOrderLineWithNotNullAccount_c(){
		
		Test.startTest();

		// Prepare data:
		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;


		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		//2016-Dec-2 Alzbeta Sarnikova: changed oppRecordTypeId from Opportunity Vlan to Opportunity Rossel Quick Booking
		oppRecordTypeId = AdPoint_Settings.QuickBookingOppRecordTypeId;
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
        								 Product__c = cliPr.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',
										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	Adpoint_Order_Header__c order = new Adpoint_Order_Header__c(
     		AdPoint_Id__c = '994',
     		Opportunity__c = op.id,
     		Contact__c = c.id,
     		Name = 'Test'
     		);

     	insert order;

		 AdPoint_Order_Line__c tempAd = new AdPoint_Order_Line__c(
				AdPoint_Id__c = '994', 
				AdPoint_Order__c = order.id, 
				Ad_Name__c = 'adname',
				Account__c = a.id,

				Opportunity__c = op.id
			);	
		insert tempAd;


		ApexPages.currentPage().getParameters().put('id', tempAd.Id);

		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);

		Pagereference pr = new Pagereference('/apex/Adpoint_Ads');
		pr.getParameters().put('orderadid', tempAd.Adpoint_Id__c);
		pr.getParameters().put('accid', tempAd.Account__c);
		pr.getParameters().put('adtype', tempAd.Ad_Type__c);
		pr.setRedirect(true);

    	system.assertEquals(controller.doRedirect().getParameters().get('orderadid'), pr.getParameters().get('orderadid'));
    	system.assertEquals(controller.doRedirect().getParameters().get('accid'), pr.getParameters().get('accid'));
    	system.assertEquals(controller.doRedirect().getParameters().get('adtype'), pr.getParameters().get('adtype'));
    
		Test.stopTest();	
	}// testDoRediredWithOrderLineWithNotNullAccount_c()
	/**
	*	The purpose is to test the NEGATIVE behavior/case of Adpoint_Edit_Helper controller, where  AdPoint_Id__c is set to "orderadid" and after call method doRedirect() the error messages are correctly produced.
	*/
	@isTest
	static void testErrorMessageForEditOrder(){
		
		Test.startTest();

		// Prepare data:
		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;


		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
        								 Product__c = cliPr.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',
										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	Adpoint_Order_Header__c order = new Adpoint_Order_Header__c(
     		AdPoint_Id__c = '994',
     		Opportunity__c = op.id,
     		Contact__c = c.id,
     		Name = 'Test'
     		);

     	insert order;

		ApexPages.currentPage().getParameters().put('id', order.Id);

		Adpoint_Order_Header__c ad = new Adpoint_Order_Header__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);

		Pagereference pr = new Pagereference('/apex/Adpoint_Ads');
		pr.getParameters().put('orderadid', order.AdPoint_Id__c);
		pr.setRedirect(true);
		controller.doRedirect();
		
		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		
		for(Apexpages.Message msg:msgs){
        	if (msg.getDetail().contains('You are not allowed to edit Order. ')) isMsgShown = true;
    	}

    	system.assert(isMsgShown, 'Message "You are not allowed to edit Order." was not shown.');
    	
		Test.stopTest();	
	}// testErrorMessageForEditOrder()

	/**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id.
    * Expectations: Adpoint Canvas will be shown, Page Title will be 'Edit Contract'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveDoRedirectContract() {
        String unitTestName = 'testPositiveDoRedirectContract';
        
        Integer numOfAcct = 1;
        Integer numOfContract = 1;
        List<Account> listAccounts = new List<Account>();
        List<Contract> listContracts = new List<Contract>();
        
        //CREATE TEST DATA
        /*Create Account*/
        for(Integer i=0;i<numOfAcct;i++){
        	Account objAcct = new Account();
        		objAcct.Name = 'Account'+string.ValueOf(i);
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
        
        ApexPages.currentPage().getParameters().put('id', listContracts[0].Id);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            
			ApexPages.StandardController ctr = new ApexPages.StandardController(listContracts[0]);
		
			Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);
			controller.doRedirect();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assertEquals(controller.doRedirect().getParameters().get('accid'), listContracts[0].AccountId,'Different Account ID was expected.');
    	system.assertEquals(controller.doRedirect().getParameters().get('ContractID'), listContracts[0].AdPoint_Id__c,'Different Contract ID was expected.');
    	//system.assertEquals('8',controller.doRedirect().getParameters().get('ContractIDx'),'Different ContractIDx was expected.'); //2017-Jul-12 Alzbeta Sarnikova commented as there was no ContractIDx parameter found in controller
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveDoRedirectContract
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id.
    * Expectations: Adpoint Canvas will be shown, Page Title will be 'Edit Contract'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeDoRedirectContract() {
        String unitTestName = 'testNegativeDoRedirectContract';
        
        Integer numOfAcct = 1;
        Integer numOfContract = 1;
        List<Account> listAccounts = new List<Account>();
        List<Contract> listContracts = new List<Contract>();
        
        //CREATE TEST DATA
        /*Create Account*/
        for(Integer i=0;i<numOfAcct;i++){
        	Account objAcct = new Account();
    		objAcct.Name = 'Account'+string.ValueOf(i);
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
				objContract.AdPoint_Id__c = null;			 			
        	listContracts.add(objContract);
        		
        }
        insert listContracts;
        
        ApexPages.currentPage().getParameters().put('id', listContracts[0].Id);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            
			ApexPages.StandardController ctr = new ApexPages.StandardController(listContracts[0]);
		
			Adpoint_Edit_Helper controller = new Adpoint_Edit_Helper(ctr);
			controller.doRedirect();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        Boolean getMessage = false;
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Contract is not synced with AdPoint. Unable to edit Contract')){
					getMessage = true;
				}
			}
			
			system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeDoRedirectContract
}