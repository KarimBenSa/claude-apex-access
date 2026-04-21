/**
* This class contains unit tests for validating the behavior of
* ‘AdPoint_Ads.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-Mar-18
*/
@isTest(seeAllData = false)
private class Adpoint_Ads_GetRetryURL_Test {
	static boolean useMultipleCurrencies = AdPoint_Util.isMultiCurrencyOrganizationSetToTrue();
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
	*	This method checks, that .getRetryURL() returns a valid string, if all params are specified
	*/
	@isTest
	static void testGetRetryURLWithAllParamsAreSpecified(){if(runOnly != null && runOnly != 'all' && runOnly != 'testGetRetryURLWithAllParamsAreSpecified') return;




		JSONGenerator genNewAdsFromAp = JSON.createGenerator(false);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeStringField('test', 'test');
     	genNewAdsFromAp.writeEndObject();

		Test.startTest();

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.adtype = 'adtype';
		controller.accid = '0AC0000000000Aj';
		controller.apOrderId = 'orderid';
		controller.adForEdit = 'adid';


		system.Assert(controller.getRetryURL().contains('apex/Adpoint_Ads?'));
		system.Assert(controller.getRetryURL().contains('adtype='));
		system.Assert(controller.getRetryURL().contains('orderid='));
		system.Assert(controller.getRetryURL().contains('adid='));

		controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		system.Assert(controller.getRetryURL().contains('apex/Adpoint_Ads?'));


		Test.stopTest();
	}

	/**
	*	The purpose of this unit test method is to checks Adpoint_Ads.getRetryURL(), if it returns expected retURL string.
	*	Configuration:
	*		– newAds contains only one Ad;
	*/
	@isTest
	static void testGetRetryURLWithCertainParamsAreSpecified(){
		if(runOnly != null && runOnly != 'all' && runOnly != 'testGetRetryURLWithCertainParamsAreSpecified') return;



		Test.startTest();
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(false);
		genNewAdsFromAp.writeStartObject();
     	genNewAdsFromAp.writeStringField('OrderItemID', '9473');
		genNewAdsFromAp.writeStringField('test', 'test');
     	genNewAdsFromAp.writeEndObject();

		system.debug(loggingLevel.Error,'getRetryURL: START adid=');
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.oppId = '0AC0000000000Aj';
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		system.Assert(controller.getRetryURL().contains('apex/Adpoint_Ads?'));
		system.Assert(controller.getRetryURL().contains('oppid='));
		system.Assert(controller.getRetryURL().contains('adid='), 'Actual: '+ controller.getRetryURL());
		system.Assert(controller.getRetryURL().contains('9473'));

		//SCENARIO2
		genNewAdsFromAp = JSON.createGenerator(false);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeStringField('test', 'test');
     	genNewAdsFromAp.writeEndObject();
     	controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		Test.stopTest();
	}
	/**
	*	The purpose of this unit test method is to checks Adpoint_Ads.getRetryURL(), if it returns expected retURL string.
	*	 Configuration:
	*	 	– controller.newAds contains more than one Ad;
	*	 	– controller.newAds contains '"OrderItemID":';
	*/
	@isTest
	static void testGetRetryURLWithNewAdsWithSizeBiggerThanOne(){
		if(runOnly != null && runOnly != 'all' && runOnly != 'testGetRetryURLWithNewAdsWithSizeBiggerThanOne') return;
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		createCustomSettings();
		string validAdType = 'Digital';

		string prodExtId = Adpoint_Test_Helper.getUniqueId();
		string oliExtId = Adpoint_Test_Helper.getUniqueId();

		Account a = new Account(Non_Profit_Making__c = true, Name='acc', Validated_Account__c = Boolean.valueOf(true));
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;

		Opportunity op = new Opportunity(Name='opp',
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20),
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'
										//CurrencyIsoCode= AdPoint_Util.getCorporateCurrency()
										);
     	insert op;

     	Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c = prodExtId, Platform__c = 'Digital');
  		insert product2;

     	PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/); // GBP
     	insert pbe;

     	OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c=oliExtId,
     														Adpoint_External_Product_ID__c=prodExtId,
     														OpportunityID=op.id,
     														Quantity=8,
     														TotalPrice=800,
     														PricebookEntryId=pbe.id,
     														Status__c = 'Confirmed');
		insert oli;

		Test.startTest();
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(false);
		genNewAdsFromAp.writeStartObject();
     	genNewAdsFromAp.writeStringField('OrderItemID', oliExtId);
		genNewAdsFromAp.writeStringField('test', 'test');
     	genNewAdsFromAp.writeEndObject();

		JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(false);
		genNewAdsFromAp1.writeStartObject();
     	genNewAdsFromAp1.writeStringField('OrderItemID', '9473234');
		genNewAdsFromAp1.writeStringField('test', 'test');
     	genNewAdsFromAp1.writeEndObject();


		system.debug(loggingLevel.Error,'getRetryURL: START empty');
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.oppId = '0AC0000000000Aj';
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		system.debug(loggingLevel.Error, 'genNewAdsFromAp.getAsString()'+genNewAdsFromAp.getAsString());
		system.debug(loggingLevel.Error, 'genNewAdsFromAp1.getAsString()'+ genNewAdsFromAp1.getAsString());
		system.debug(loggingLevel.Error, controller.newAds);
		system.Assert(controller.getRetryURL().contains('&adid='), 'Expected: &adid= , Actual: '+ controller.getRetryURL());

		Test.stopTest();
	}
	/**
	*	The purpose of this unit test method is to checks Adpoint_Ads.getRetryURL(), if it returns expected retURL string.
	*	 Configuration:
	*	 	– controller.newAds contains more than one Ad;
	*	 	– controller.newAds contains '"OrderItemID":';
	*	Expectation:
	*		– There were more Ids, which do not exist in salesforce:
	*/
	@isTest
	static void testGetRetryURLWithNewAdsWithSizeBiggerThanOne2(){
		if(runOnly != null && runOnly != 'all' && runOnly != 'testGetRetryURLWithNewAdsWithSizeBiggerThanOne2') return;
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;


		createCustomSettings();
		string validAdType = 'Digital';

		string prodExtId = Adpoint_Test_Helper.getUniqueId();
		string oliExtId = Adpoint_Test_Helper.getUniqueId();

		Account a = new Account(Non_Profit_Making__c = true, Name='acc', Validated_Account__c = Boolean.valueOf(true));
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;

		Opportunity op = new Opportunity(Name='opp',
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20),
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'/*,
										CurrencyIsoCode= AdPoint_Util.getCorporateCurrency() // GBP */
										);
     	insert op;

     	Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c = prodExtId, Platform__c = 'Digital');
  		insert product2;

     	PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/); // GBP
     	insert pbe;

     	OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c=oliExtId,
     														Adpoint_External_Product_ID__c=prodExtId,
     														OpportunityID=op.id,
     														Quantity=8,
     														TotalPrice=800,
     														PricebookEntryId=pbe.id,
     														Status__c = 'Confirmed');
		insert oli;

		Test.startTest();
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(false);
		genNewAdsFromAp.writeStartObject();
     	genNewAdsFromAp.writeStringField('OrderItemID', '8765431');
		genNewAdsFromAp.writeStringField('test', 'test');
     	genNewAdsFromAp.writeEndObject();

		JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(false);
		genNewAdsFromAp1.writeStartObject();
     	genNewAdsFromAp1.writeStringField('OrderItemID', '9473234');
		genNewAdsFromAp1.writeStringField('test', 'test');
     	genNewAdsFromAp1.writeEndObject();


		system.debug(loggingLevel.Error,'getRetryURL: START empty');
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.oppId = '0AC0000000000Aj';
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		system.debug(loggingLevel.Error, 'genNewAdsFromAp.getAsString()'+genNewAdsFromAp.getAsString());
		system.debug(loggingLevel.Error, 'genNewAdsFromAp1.getAsString()'+ genNewAdsFromAp1.getAsString());
		system.debug(loggingLevel.Error, controller.newAds);
		system.AssertEquals('', controller.getRetryURL());
		Test.stopTest();
	}
	/** TODO
	*	The purpose of this unit test method is to checks Adpoint_Ads.getRetryURL(), if it returns expected retURL string.
	*	 Configuration:
	*	 	– controller.newAds contains more than one Ad;
	*	 	– controller.newAds contains '"OrderItemID":';
	*	 Expectation:
	*		–  Ad Id Was not found in JSON. Try to look manualy
	*
	@isTest
	static void testGetRetryURLWithNewAdsWithSizeBiggerThanOne3(){
		createCustomSettings();
		string validAdType = 'Digital';

		Test.startTest();
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(false);
		genNewAdsFromAp.writeStartObject();
     	genNewAdsFromAp.writeStringField('OrderItemID', '');
		genNewAdsFromAp.writeStringField('test', 'test');
     	genNewAdsFromAp.writeEndObject();

		JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(false);
		genNewAdsFromAp1.writeStartObject();
     	genNewAdsFromAp1.writeStringField('OrderItemID', '');
		genNewAdsFromAp1.writeStringField('test', 'test');
     	genNewAdsFromAp1.writeEndObject();


		system.debug(loggingLevel.Error,'getRetryURL: START empty');
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.oppId = '0AC0000000000Aj';
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		system.debug(loggingLevel.Error, 'genNewAdsFromAp.getAsString()'+genNewAdsFromAp.getAsString());
		system.debug(loggingLevel.Error, 'genNewAdsFromAp1.getAsString()'+ genNewAdsFromAp1.getAsString());
		system.debug(loggingLevel.Error, controller.newAds);
		system.AssertEquals('', controller.getRetryURL());
		Test.stopTest();
	}*/
	/**
	*	This method checks, that .getRetryURL() returns a valid string, if certain params are specified - OppId;
	*	And newAds contains more than one Ad;
	* 	But one of that Ad is already an existing OpportunityLineItem
	*/
	@isTest
	static void testGetRetryURLWithNewAdsWithSizeBiggerThanOneButOneIsAlreadyIn(){
		if(runOnly != null && runOnly != 'all' && runOnly != 'testGetRetryURLWithNewAdsWithSizeBiggerThanOneButOneIsAlreadyIn') return;
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;

		createCustomSettings();
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		string prodExtId = Adpoint_Test_Helper.getUniqueId();
		string oliExtId = Adpoint_Test_Helper.getUniqueId();

		Account a = new Account(Non_Profit_Making__c = true, Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId);
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;

		Opportunity op = new Opportunity(Name='opp',
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20),
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
										AccountId = a.id,
										Product__c = clientProd.id,
										PO_Reference__c = '213'/*,
										CurrencyIsoCode= AdPoint_Util.getCorporateCurrency() // GBP */
										);
     	insert op;

     	String goodOppId = op.id;

		String validAdType = 'Digital';
		String badAccId = '';
		String goodConId = c.id;

		Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c = prodExtId, Platform__c = 'Digital');
  		insert product2;

     	PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/); // GBP
     	insert pbe;

     	OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c=oliExtId,
     														Adpoint_External_Product_ID__c=prodExtId,
     														OpportunityID=goodOppId,
     														Quantity=8,
     														TotalPrice=800,
     														PricebookEntryId=pbe.id,
     														Status__c = 'Confirmed');
		insert oli;

		Test.startTest();

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
     	genNewAdsFromAp.writeStartObject();
     	genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

     	set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('orderitemid');
		setOfExclude.add('ItemNumber');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
     	genNewAdsFromAp.writeNumberField('EditionID', 12);
     	genNewAdsFromAp.writeNumberField('AdPattern', 5);
     	genNewAdsFromAp.writeNumberField('AdType_ID', 21);
     	genNewAdsFromAp.writeNumberField('ExternalProductID', 12);
     	genNewAdsFromAp.writeNumberField('ItemNumber', 9473);
     	genNewAdsFromAp.writeStringField('orderitemid', '9473');
     	genNewAdsFromAp.writeEndObject();

		// Create JSON
     	JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(true);
    	genNewAdsFromAp1.writeStartObject();
     	genNewAdsFromAp1.writeNullField('ClassifiedCategoryName');

     	setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('orderitemid');
		setOfExclude.add('ItemNumber');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp1, setOfExclude);
     	genNewAdsFromAp1.writeNumberField('EditionID', 13);
     	genNewAdsFromAp1.writeNumberField('AdPattern', 0);
     	genNewAdsFromAp1.writeNumberField('AdType_ID', 21);
     	genNewAdsFromAp1.writeNumberField('ExternalProductID', 13);
     	genNewAdsFromAp1.writeNumberField('ItemNumber', 94723);
     	genNewAdsFromAp1.writeStringField('orderitemid', '94723');
     	genNewAdsFromAp1.writeEndObject();

		ApexPages.currentPage().getParameters().put('accid', badAccId);
		ApexPages.currentPage().getParameters().put('newid', goodConId);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', '2553');
		ApexPages.currentPage().getParameters().put('orderadid', oliExtId);
		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('adid', 'test');

		system.debug(loggingLevel.Error,'getRetryURL: START &adid=');
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.oppId = '0AC0000000000Aj';
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		//asserts
		system.Assert(controller.getRetryURL().contains('&adid='), 'Expected: &adid= , Actual: '+ controller.getRetryURL());

		Test.stopTest();
	}
}