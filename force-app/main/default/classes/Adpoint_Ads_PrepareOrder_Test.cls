/**
* This class contains unit tests for validating the behavior of
* ‘AdPoint_Ads.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-Mar-18
*/
@isTest(seeAllData = false)

private class Adpoint_Ads_PrepareOrder_Test {

    static string runOnly = 'all'; // all 
    static Id oppRecordTypeId = AdPoint_Settings.OppRecordTypeId;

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
	} // createCustomSettings()

	/**
	*	This method checks, that when adtype, accid, newid, oppid and po is ok, while
	*	OrderID is not set,
	* 	Controller throws null pointer exception on prepareOrder() method
	*
	*	Also, this method checks this two cases:
	*	1. If prepareOrder is excecuted with contactid param/ It should work well (no exceptions, or smth)
	*	2. IF InvoicingOfficeID not equal to 3 - it should set PrepaymentRequiredCode to 0
	*/
	@isTest
	static void testLstOpportunitiesAdPointIsNullAndAdRequiersIsOKWithoutOrderID(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testLstOpportunitiesAdPointIsNullAndAdRequiersIsOKWithoutOrderID') return;
		
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = new Account(Name='acc' , RecordTypeID=clientRecordTypeId, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Validated_Account__c=true);
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID = a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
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
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Enterprise_Contact_Quote__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
     	insert op;
     		
     	String goodOppId = op.id;

		String validAdType = 'sample text';
		String badAccId = op.id;
		String goodConId = c.id;
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', goodConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('po', 'not null');

		Adpoint_Ads controller = new Adpoint_Ads();
		
		a.Credit_Status__c= 'GOOD';
		a.Payment_Type__c = 'INVOICE';
		update a;

		controller.prepareOrder(badAccId, goodOppId, goodConId);
		system.assertEquals(controller.newOrder.MarketID, 0);
		
		a.Credit_Status__c= 'PREPAY';
		a.Payment_Type__c = 'Pre-pay ad';
		update a;
		
		controller.prepareOrder(badAccId,goodOppid, goodConId);
		system.assertEquals(controller.newOrder.PrepaymentRequiredCode, 2);
		
		Test.stopTest();	
	} // testLstOpportunitiesAdPointIsNullAndAdRequiersIsOKWithoutOrderID()
	

	/**
	*	This method checks, that when adtype, accid, newid, oppid and po is ok, while
	*	OrderID is set, but AdId is not set
	*	What is edited should be null
	*/
	@isTest
	static void testLstOpportunitiesAdPointIsNullAndAdRequiersIsOKWithOrderID(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testLstOpportunitiesAdPointIsNullAndAdRequiersIsOKWithOrderID') return;
		
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = Adpoint_Test_Helper.CreateAccount('acct');
		a.recordTypeId = clientRecordTypeId;
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = Adpoint_Test_Helper.CreateContact('ln', a);
		c.AdPoint_Id__c = 'test contact';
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
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Enterprise_Contact_Quote__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
     	insert op;
     		
     	String goodOppId = op.id;

		String validAdType = 'sample text';
		String badAccId = '';
		String wrongConId = c.id;
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', 'not null');

		Adpoint_Ads controller = new Adpoint_Ads();

		system.assertEquals(controller.WhatIsEdited, null, 'adid was not specified - but WhatIsEdited is not null? How?');
		
		Test.stopTest();	
	} // testLstOpportunitiesAdPointIsNullAndAdRequiersIsOKWithOrderID()

	/**
	*	This method checks, that when adtype, accid, newid, oppid and po is ok, while 
	*	orderadid is not set, and OppLineItem Status is Confirmed
	*	WhatIsEdited should be 'OrderLine'
	*/
	@isTest
	static void testBadAdidWhatEditedIsOrderLine(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testBadAdidWhatEditedIsOrderLine') return;
		
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = Adpoint_Test_Helper.CreateAccount('acct');
		a.recordTypeId = clientRecordTypeId;
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = Adpoint_Test_Helper.CreateContact('ln', a);
		c.AdPoint_Id__c = 'test contact';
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
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );


		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Enterprise_Contact_Quote__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
		
										
     	insert op;

     	String goodOppId = op.id;
	
  		Product2 product2 = new Product2(Name='test', IsActive = true);

  		insert product2;
  	
     	PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false);
     	insert pbe;

     	OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='test', 
     														OpportunityID=goodOppId, 
     														Quantity=8, 
     														TotalPrice=800, 
     														PricebookEntryId=pbe.id,
     														Status__c = 'Confirmed');
		insert oli;
	
		String validAdType = 'sample text';
		String badAccId = '';
		String wrongConId = c.id;
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', 'not null');
		ApexPages.currentPage().getParameters().put('adid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();

		system.assertEquals('OrderLine',controller.WhatIsEdited, 'WhatIsEdited should be OrderLine. Check if you change logic in constructor, or etc');
		Test.stopTest();	
	} // testBadAdidWhatEditedIsOrderLine()

	/**
	*	This method checks, that when adtype, accid, newid, oppid and po is ok, while 
	*	orderadid is set, and OppLineItem Status is Confirmed,
	* 	Ad, adtype is setted to 'Digital',
	*	What is edited should be 'OrderLine'
	* 	And Canvas Operation should be 'EditAdOnline'
	*/
	@isTest
	static void testOrderAdidWhatEditedIsOrderLineAndAdTypeIsDigital() { if(runOnly != null && runOnly != 'all' && runOnly != 'testOrderAdidWhatEditedIsOrderLineAndAdTypeIsDigital') return;
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = Adpoint_Test_Helper.CreateAccount('acct');
		a.recordTypeId = clientRecordTypeId;
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = Adpoint_Test_Helper.CreateContact('ln', a);
		c.AdPoint_Id__c = 'test contact';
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
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Enterprise_Contact_Quote__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	String goodOppId = op.id;
  		
		String badAccId = '';
		String wrongConId = c.id;
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', 'not null');
		ApexPages.currentPage().getParameters().put('orderadid', 'test');
		ApexPages.currentPage().getParameters().put('adtype', 'Digital');
		ApexPages.currentPage().getParameters().put('adid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();

		system.assertEquals('OrderLine',controller.WhatIsEdited, 'WhatIsEdited should be OrderLine. Check if you change logic in constructor, or etc');
		system.assertEquals(controller.canvasOperation, 'EditAdOnline', 'adtype is Digital -> Canvas operation should be EditAdOnline');
		
		Test.stopTest();	
	} // testOrderAdidWhatEditedIsOrderLineAndAdTypeIsDigital()
	/**
	*	This method checks, that when adtype, accid, newid, oppid and po is ok, while 
	*	orderadid is set, and OppLineItem Status is Confirmed,
	* 	Ad, adtype is setted to 'Display',
	*	What is edited should be 'OrderLine'
	* 	And Canvas Operation should be 'EditAdDisplay'
	*/
	@isTest
	static void testOrderAdidWhatEditedIsOrderLineAndAdTypeIsDisplay(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testOrderAdidWhatEditedIsOrderLineAndAdTypeIsDisplay') return;
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = Adpoint_Test_Helper.CreateAccount('acct');
		a.recordTypeId = clientRecordTypeId;
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = Adpoint_Test_Helper.CreateContact('ln', a);
		c.AdPoint_Id__c = 'test contact';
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
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Enterprise_Contact_Quote__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	String goodOppId = op.id;

		String badAccId = '';
		String wrongConId = c.id;
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', 'not null');
		ApexPages.currentPage().getParameters().put('orderadid', 'test');
		ApexPages.currentPage().getParameters().put('adtype', 'Display');
		ApexPages.currentPage().getParameters().put('adid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();

		system.assertEquals('OrderLine',controller.WhatIsEdited, 'WhatIsEdited should be OrderLine. Check if you change logic in constructor, or etc');
		system.assertEquals(controller.canvasOperation, 'EditAdDisplay', 'adtype is Display -> Canvas operation should be EditAdDisplay');
		Test.stopTest();	
	} // testOrderAdidWhatEditedIsOrderLineAndAdTypeIsDisplay()
	/**
	*	This method checks, that when adtype, accid, newid, oppid and po is ok, while 
	*	orderadid is set, and OppLineItem Status is Confirmed,
	* 	Ad, adtype is setted to 'Insert',
	*	What is edited should be 'OrderLine'
	* 	And Canvas Operation should be 'EditAdInsert'
	*/
	@isTest
	static void testOrderAdidWhatEditedIsOrderLineAndAdTypeIsInsert() { if(runOnly != null && runOnly != 'all' && runOnly != 'testOrderAdidWhatEditedIsOrderLineAndAdTypeIsInsert') return;
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = Adpoint_Test_Helper.CreateAccount('acct');
		a.recordTypeId = clientRecordTypeId;
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = Adpoint_Test_Helper.CreateContact('ln', a);
		c.AdPoint_Id__c = 'test contact';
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
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Enterprise_Contact_Quote__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	String goodOppId = op.id;
  		
		String badAccId = '';
		String wrongConId = c.id;
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', 'not null');
		ApexPages.currentPage().getParameters().put('orderadid', 'test');
		ApexPages.currentPage().getParameters().put('adtype', 'Insert');
		ApexPages.currentPage().getParameters().put('adid', 'test');
		Adpoint_Ads controller = new Adpoint_Ads();
		
		system.assertEquals('OrderLine',controller.WhatIsEdited, 'WhatIsEdited should be OrderLine. Check if you change logic in constructor, or etc');
		system.assertEquals(controller.canvasOperation, 'EditAdInsert', 'adtype is Insert -> Canvas operation should be EditAdInsert');
		
		Test.stopTest();	
	}// testOrderAdidWhatEditedIsOrderLineAndAdTypeIsInsert()
	/**
	*	This method checks, that when adtype, accid, newid, oppid and po is ok, while 
	*	orderadid is set, and OppLineItem Status is Confirmed,
	* 	Ad, adtype is setted to 'Classified',
	*	What is edited should be 'OrderLine'
	* 	And Canvas Operation should be 'EditAdClassified'
	*/
	@isTest
	static void testOrderAdidWhatEditedIsOrderLineAndAdTypeIsClassified(){  if(runOnly != null && runOnly != 'all' && runOnly != 'testOrderAdidWhatEditedIsOrderLineAndAdTypeIsClassified') return;
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = Adpoint_Test_Helper.CreateAccount('acct');
		a.recordTypeId = clientRecordTypeId;
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = Adpoint_Test_Helper.CreateContact('ln', a);
		c.AdPoint_Id__c = 'test contact';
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
        								 Probability=Integer.valueOf('100'),
        								 Enterprise_Contact_Quote__c = c.Id,
        								 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
        								 Product__c = clientProd.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Enterprise_Contact_Quote__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	String goodOppId = op.id;

		String badAccId = '';
		String wrongConId = c.id;
		
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);
 
		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', wrongConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', 'not null');
		ApexPages.currentPage().getParameters().put('orderadid', 'test');
		ApexPages.currentPage().getParameters().put('adtype', 'Classified');
		ApexPages.currentPage().getParameters().put('adid', 'test');
		
		Adpoint_Ads controller = new Adpoint_Ads();

		system.assertEquals('OrderLine',controller.WhatIsEdited, 'WhatIsEdited should be OrderLine. Check if you change logic in constructor, or etc. '+ApexPages.getMessages());
		system.assertEquals(controller.canvasOperation, 'EditAdClassified', 'adtype is Classified -> Canvas operation should be EditAdClassified '+ApexPages.getMessages());
		
		Test.stopTest();	
	} // testOrderAdidWhatEditedIsOrderLineAndAdTypeIsClassified()
	/**
	*	This method checks, that prepareOrder() works correctly even without oppId specified - 
	* 	But with valid conid, accid 
	*/
	@isTest
	static void testPrepareOrderWithNullOppidAndNotNullAccID(){if(runOnly != null && runOnly != 'all' && runOnly != 'testPrepareOrderWithNullOppidAndNotNullAccID') return;
		
		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD', Payment_Type__c = 'INVOICE');
		insert a;

		Contact c = Adpoint_Test_Helper.CreateContact('ln', a);
		insert c;
		
		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;
			
		Test.startTest();

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.accid = a.Id;
		controller.conid = c.Id;
		controller.clientProd = clientProd;
		
		controller.PoRefNum = 'PoRef';
		controller.prepareOrder(a.Id, null, c.Id);
			
		system.assertNotEquals(null, controller.newOrder);
		system.assertEquals(0, controller.newOrder.AutoCalculatePrepayment);
		system.assertEquals(0, controller.newOrder.MarketID);

		controller.PoRefNum = null;
		controller.prepareOrder(a.Id, null, c.Id);
		system.assertEquals(null, controller.newOrder.RefNo1);
		Test.stopTest();	
	}// testPrepareOrderWithNullOppidAndNotNullAccID(

	/**
    * The purpose of this test method is to cover specific piece of code of Adpoint_Ads.cls class.
    */
    static testMethod void testCodeCoverage(){
        String unitTestName = 'testCodeCoverage';

    	// CREATE TEST DATA
    	Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = new Account(Name='acc' , RecordTypeID=clientRecordTypeId, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Validated_Account__c=true);
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID = a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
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
			 Probability=Integer.valueOf('100'),
			 Enterprise_Contact_Quote__c = c.Id,
			 AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
			 Product__c = clientProd.id,
			 //AdPoint_Invoicing_Address_ID__c = testValue,
			 //Portfolio__c = portfolioValue[0].getValue(),
			 PO_Reference__c = '213'
			 );

     	insert op;
     		
     	String goodOppId = op.id;

		String validAdType = 'sample text';
		String badAccId = op.id;
		String goodConId = c.id;
		
		//Set the currentpage
		Test.setCurrentPage(Page.Adpoint_Ads);
		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		//ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', goodConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('po', 'not null');

		//RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
			Adpoint_Ads controller = new Adpoint_Ads();
			controller.displayCanvas = 'addAd';
			controller.canvasOperation = 'EditAdOnline';
			controller.getCanvasParams();
			controller.getisSync();
			
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testCodeCoverage

}