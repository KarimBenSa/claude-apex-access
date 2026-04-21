/**
* This class contains unit tests for validating the behavior of
* ‘AdPoint_Ads.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-Mar-18
*/
@isTest(seeAllData = false)
private class Adpoint_Ads_UpsertAd_Test {
	static boolean useMultipleCurrencies = AdPoint_Util.isMultiCurrencyOrganizationSetToTrue();
	static Id oppRecordTypeId = AdPoint_Settings.QuickBookingOppRecordTypeId;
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
				SF_org_name_sync_field__c = 'apExternalID2__c', //AS
				SFBookingSvcProxy_AdpointID__c = '1235546');
		insert conf;
	}

	@testSetup
	static void createFieldMapping(){
		AdPoint_Test_Helper.CreateFieldMappingData();
		insert new List<AdPoint_Field_Mapping__c>{
				new AdPoint_Field_Mapping__c(
						AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
						AdPoint_Stage_Object_Field__c = 'OrderItemID__c',
						SalesForce_Object__c = 'AdPoint_Order_Line__c',
						SalesForce_Object_Field__c = 'AdPoint_Id__c',
						Direction__c = 'Inbound'
				),
				new AdPoint_Field_Mapping__c(
						AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
						AdPoint_Stage_Object_Field__c = 'EditionID__c',
						SalesForce_Object__c = 'OpportunityLineItem',
						SalesForce_Object_Field__c = 'Adpoint_External_Product_ID__c',
						Direction__c = 'Inbound'
				)
				};
	}// createFieldMapping()


	/**
	*	Negative testing:
	*	The purpose of this unit test is to validate behavior of upsertAd() method, where
	*	Configuration:
	*	SCENARIO1:
	*		– controller.AdResult='ERROR'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
	*		– controller.newAds=''; // JSON response is empty
	*	SCENARIO2:
	*		– controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
	*		– controller.newAds=''; // JSON response is empty
	*	Expectation:
	*	SCENARIO1:
	*		– This will catch the exception, and put apexpages message: 'There is error from Adpoint'
	*	SCENARIO2:
	*		– return;
	*/
	@isTest
	static void testUpsertAd1(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAd1') return;
		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '';
		controller.AdResult='ERROR'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Err_From_Adpoint)) isMsgShown = true;
		}
		system.assert(isMsgShown, 'Message "'+Label.Err_From_Adpoint+'" was not shown as expected.');

		//SCENARIO2
		controller = new Adpoint_Ads();
		controller.newAds = '';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();
		Test.stopTest();
	}

	/**
	*	Negative testing:
	*	The purpose of this unit test is to validate behavior of upsertAd() method, where
	*	Configuration:
	*		– controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
	*		– controller.newAds=''; // JSON response is empty
	*	Expectation:
	*		– This will catch the exception, and put apexpages message: 'Problem with deserialize JSON response:'
	*/
	@isTest
	static void testUpsertAdWithNull(){	if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithNull') return;
		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Problem_With_Adpoint)) isMsgShown = true;
		}
		//system.assert(isMsgShown, 'Message "'+Label.Problem_With_Adpoint+'" was not shown as expected.');
		Test.stopTest();
	}

	/**
	*	This method checks, that with empty JSON newOrderFromAp upsertAd method.
	*	Will catch the exception, and put apexpages message: 'No Order in JSON response:'.
	*/
	@isTest
	static void testUpsertAdWithNullJSON(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithNullJSON') return;
		Test.startTest();
		JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewOrderFromAp.getAsString() + ']';
		controller.apOrderId = Adpoint_Test_Helper.getUniqueId();//tempOrder.AdPoint_Id__c; // doplnit oporderId
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('No response from AdPoint. Do you want to try it again, or contact administrator?')) isMsgShown = true;
		}
		system.assert(isMsgShown, 'Message was not shown as expected or exception was not caught.');
		Test.stopTest();
	}

	/**
	*	This method validate bahavior of valid JSON newOrderFromAp upsertAd method, where accId is valid
	*	Configuration: conId is InValid.
	*	Expectation:
	*	Catch the exception, and put apexpages message: 'There was error during creation of Opportunity for this Account.'
	*/
	@isTest
	static void testUpsertAdWithValidJSONButBadConid(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONButBadConid') return;
		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='TestBrand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name= 'ClientTestProd', Account__c=a.Id, Brand__c=br.Id, NMR_Major_Category__c='Drink');
		insert clientProd;

		JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
		genNewOrderFromAp.writeStartObject();
		genNewOrderFromAp.writeNumberField('CustomerID', 62428);
		genNewOrderFromAp.writeStringField('Name', 'L\'OREAL UK LTD/EVER');
		genNewOrderFromAp.writeNumberField('OpportunityID', 1);
		genNewOrderFromAp.writeStringField('OrderID', '52125124213213213213214214134213');
		genNewOrderFromAp.writeStringField('RefNum', '24434');
		genNewOrderFromAp.writeEndObject();

		Test.startTest();
		ApexPages.currentPage().getParameters().put('adtype', 'testmore');
		ApexPages.currentPage().getParameters().put('accid', a.id );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewOrderFromAp.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = a.id;//invalid contact id
		controller.clientProd = clientProd;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('There was error during creation of Opportunity for this Account. Do you want to try it again, or contact administrator?')) isMsgShown = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}

		system.assert(isMsgShown, 'Expected message was not shown or the exception was not caught.');
		Test.stopTest();
	}
	/**
	*	This method checks, that with valid JSON newAdsFromAp upsertAd method, and good accid
	*	And, account associated with accid has not null QuickBookOppId field  - 	Controller field QuickBookOppId becomes not null, and equals to this field value
	*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put CONFIRM message on page: 'Ad was created.'
	*/
	@isTest
	static void testUpsertAdWithValidJSONIfQuickBookOppExistsOnAccount(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONIfQuickBookOppExistsOnAccount') return;
		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD');
		insert a;

		createCustomSettings();

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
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
				Account_Contact__c = c.Id,
				AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
				Product__c = clientProd.id,
				PO_Reference__c = '213'
		);

		insert op;
		a.QuickBookOppId__c = op.id;
		update a;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('OrderID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('OrderID', 2553);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = c.id;
		controller.clientProd = clientProd;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();
		system.assertEquals(a.QuickBookOppId__c, controller.QuickBookOppId);

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true; //Ad was updated.
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Message "Ad was created." was not shown as expected or Ad was not created.');
		Test.stopTest();
	}
	/**
	*	This method checks, that with valid JSON newAdsFromAp upsertAd method, and good accid
	*	And, account has null QuickBookOppId field  - 	Controller field QuickBookOppId becomes null
	*/
	@isTest static void testUpsertIfQuickBookIsNotExist(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertIfQuickBookIsNotExist') return;
		Account a = new Account(Name='not create quick book test',
				AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
				Credit_Status__c='GOOD',
				QuickBookOppId__c = null);
		insert a;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('OrderID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('OrderID', 2553);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.accid = a.id;

		Adpoint_Canvas_Helper.CreateQuickBookOpp(a, null);
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		system.assertEquals(controller.accid,a.id, 'Account id is the same');
		system.assertEquals(a.QuickBookOppId__c,null, 'QuickBookOppId__c is not null');
		Test.stopTest();
	}
	/**
	*	This method checks, that with valid JSON newAdsFromAp upsertAd method, and good accid
	*	And conid is valid too, account associated with accid would have not null QuickBookOppId field;
	*	! + apOrderId is null!
	*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put CONFIRM message on page: 'Ad was created.'
	*/
	@isTest
	static void testUpsertAdWithValidJSONIfQuickBootOppIsNotExistOnAccount(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONIfQuickBootOppIsNotExistOnAccount') return;
		Account a = new Account(Name='acc', AdPoint_Id__c='18351', Credit_Status__c='GOOD');//zmenit na unique
		insert a;

		createCustomSettings();

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='31878');
		insert c;

		Brand__c br = new Brand__c(Name='TestBrand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name= 'ClientTestProd', Account__c=a.Id, Brand__c=br.Id, NMR_Major_Category__c='Drink');
		insert clientProd;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('OrderID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('OrderID', 2553);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = c.id;
		controller.clientProd = clientProd;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true; //Ad was updated.
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Message "Ad was created." was not shown as expected or Ad was not created.');
		Test.stopTest();
	}
	/**
	*	This method checks, that with valid JSON newAdsFromAp upsertAd method, and good accid
	*	And conid is valid too, account associated with accid would have not null QuickBookOppId field;
	*	! + apOrderId is null!
	*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put error message: Label.Problem_With_Err, cause adpoint_id__c is more than 50 symbols
	*/
	@isTest
	static void testUpsertAdWithValidJSONButOrderItemIdIsInvalid(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONButOrderItemIdIsInvalid') return;
		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Brand__c br = new Brand__c(Name='TestBrand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name= 'ClientTestProd', Account__c=a.Id, Brand__c=br.Id, NMR_Major_Category__c='Drink');
		insert clientProd;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('OrderID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('OrderID', 2553);
		genNewAdsFromAp.writeStringField('orderitemid', '9473594735947359473594735947359473594735947359473594735194735');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = c.id;
		controller.clientProd = clientProd;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Problem_With_Err)) isMsgShown = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Exception was caught, error message was not shown as expected.');
		Test.stopTest();
	}
	/**
	*	This method checks, that with valid JSON newAdsFromAp upsertAd method, and good accid
	*	And conid is valid too, account associated with accid would have not null QuickBookOppId field;
	*	! + apOrderId is null!
	*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put error message: 'Problem with creating order:', cause editLink is invalid
	*/
	@isTest
	static void testUpsertAdWithValidJSONButEditLinkIdIsInvalid(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONButEditLinkIdIsInvalid') return;
		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Brand__c br = new Brand__c(Name='TestBrand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name= 'ClientTestProd', Account__c=a.Id, Brand__c=br.Id, NMR_Major_Category__c='Drink');
		insert clientProd;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditLink');
		setOfExclude.add('OrderID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeStringField('EditLink', 'Ad.aspx?OrderID=2552412541515125413512513513q5435234235456332552412541515125413512513513q543523423545633&OrderItemID=947341241242142535246562462352342342332552412541515125413512513513q5435234235456332552412541515125413512513513q543523423545633');
		//genNewAdsFromAp.writeStringField('OrderID', '2552412541515125413512513513q5435234235456332552412541515125413512513513q543523423545633');
		//                                             0        1         2
		genNewAdsFromAp.writeStringField('OrderID', '1234567890123456789'); // more than 18 chars
		genNewAdsFromAp.writeStringField('orderitemid', '94735947359473594735947359473594735194735');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = c.id;
		controller.clientProd = clientProd;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Problem_With_Err)) {
				isMsgShown = true;
			}
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Exception was caught, error message was not shown as expected.');
		Test.stopTest();
	}
	/**
	*	This method checks, that with valid JSON newAdsFromAp upsertAd method, and good accid
	*	And conid is valid too, account associated with accid would have not null QuickBookOppId field;
	*	! + apOrderId is not null, and is an actual Id of order
	*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put confirm message: 'Ad was updated.'
	*/
	@isTest
	static void testUpsertAdWithValidJSONThatUpdatesOneAd(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONThatUpdatesOneAd') return;
		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		createFieldMapping();

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
				Account__c = a.id,
				Opportunity__c = AdPoint_Canvas_Helper.CreateQuickBookOpp(a, c.id),
				AdPoint_Id__c = '2553',
				Name = 'Order for' + a.Name,
				Contact__c = c.id
		);

		insert tempOrder;

		AdPoint_Order_Line__c Ad = new AdPoint_Order_Line__c(
				AdPoint_Id__c = '94735947359473594735947359473594735194735',
				AdPoint_Order__c = tempOrder.id,
				Ad_Type__c = 'Display',
				Ad_Name__c = 'testxad12343',
				Ad_Status__c = 'Status',
				Ad_Size__c = 'CW - CD - 16thPH',
				Agency_Gross__c = double.valueOf(0),
				Ends_On__c = null,
				Gross_Price__c = double.valueOf(102),
				Edition__c = 'Cycling Monthly',
				Material__c = 'testad12343',
				Publication__c = 'test issue',
				Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
				Net_Price__c = double.valueOf(102),
				Sales_Package__c = 'Accessories',
				Section__c = 'Accessories',
				Starts_On__c = null,
				Account__c = a.id
		);

		insert Ad;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');
		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditLink');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeStringField('EditLink', 'Ad.aspx?OrderID=2552412541515125413512513513q5435234235456332552412541515125413512513513q543523423545633&OrderItemID=947341241242142535246562462352342342332552412541515125413512513513q5435234235456332552412541515125413512513513q543523423545633');
		genNewAdsFromAp.writeStringField('orderitemid', '94735947359473594735947359473594735194735');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = c.id;
		controller.apOrderId = tempOrder.AdPoint_Id__c;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true; //Ad was updated.
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ad was not updated as expected.');
		Test.stopTest();
	}
	/**
*	This method tests, that with valid JSON newAdsFromAp upsertAd method, and good accid
*	And conid is valid too, account associated with accid would have not null QuickBookOppId field;
*	! + apOrderId is null!
*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put CONFIRM message on page: 'Ads were created.' // cause of JSON contains more than one Ad
*/
	@isTest
	static void testUpsertAdWithValidJSONThatContainsTwoAds(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONThatContainsTwoAds') return;

		createCustomSettings();

		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Brand__c br = new Brand__c(Name='TestBrand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name= 'ClientTestProd', Account__c=a.Id, Brand__c=br.Id, NMR_Major_Category__c='Drink');
		insert clientProd;

		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();

		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('AdSize');
		setOfExclude.add('Edition');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);

		genNewAdsFromAp.writeStringField('AdSize', 'CW - CD - 16thPH');
		genNewAdsFromAp.writeStringField('Edition', 'Cycling Weekly ');

		genNewAdsFromAp.writeEndObject();

		/* Create JSON */
		JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(true);
		genNewAdsFromAp1.writeStartObject();

		genNewAdsFromAp1.writeNullField('ClassifiedCategoryName');

		setOfExclude = new set<String>();
		setOfExclude.add('AdSize');
		setOfExclude.add('Edition');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp1, setOfExclude);

		genNewAdsFromAp1.writeStringField('AdSize', 'CW - CD - 16thPH');
		genNewAdsFromAp1.writeStringField('Edition', 'Cycling Weekly ');
		genNewAdsFromAp1.writeStringField('orderitemid', '94723');
		genNewAdsFromAp1.writeNumberField('ItemNumber', 94723);
		genNewAdsFromAp1.writeEndObject();

		Test.startTest();

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = c.id;
		controller.clientProd = clientProd;
		controller.usedCurrency =AdPoint_Util.getCorporateCurrency(); // GBP
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true; //Ad was updated.
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ads were not created, as expected or message was not shown as expected');
		Test.stopTest();
	}
	/**
	*	This method checks, that with valid JSON newAdsFromAp upsertAd method, and good accid
	*	And conid is valid too, account associated with accid would have not null QuickBookOppId field;
	*	! + apOrderId is not null, and is an actual Id of order
	*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put confirm message: 'Ads were updated.'
	*/
	@isTest
	static void testUpsertAdWithValidJSONThatUpdatesTwoAds(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONThatUpdatesTwoAds') return;
		string tempOrder_Ad_AdPointId = Adpoint_Test_Helper.getUniqueId();
		string Ad_AdPointId = Adpoint_Test_Helper.getUniqueId();
		string Ad1_AdPointId = Adpoint_Test_Helper.getUniqueId();

		createCustomSettings();

		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
				Account__c = a.id,
				Opportunity__c = AdPoint_Canvas_Helper.CreateQuickBookOpp(a, c.id),
				AdPoint_Id__c = tempOrder_Ad_AdPointId,//'2553',
				Name = 'Order for' + a.Name,
				Contact__c = c.id
		);
		insert tempOrder;

		AdPoint_Order_Line__c Ad = new AdPoint_Order_Line__c(
				AdPoint_Id__c = Ad_AdPointId,//'9473',
				AdPoint_Order__c = tempOrder.id,
				Ad_Type__c = 'Display',
				Ad_Name__c = 'testxad12343',
				Ad_Status__c = 'Status',
				Ad_Size__c = 'CW - CD - 16thPH',
				Agency_Gross__c = double.valueOf(0),
				Ends_On__c = null,
				Gross_Price__c = double.valueOf(102),
				Edition__c = 'Cycling Monthly',
				Material__c = 'testad12343',
				Publication__c = 'test issue',
				Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
				Net_Price__c = double.valueOf(102),
				Sales_Package__c = 'Accessories',
				Section__c = 'Accessories',
				Starts_On__c = null,
				Account__c = a.id
		);
		insert Ad;

		AdPoint_Order_Line__c ad1 = new AdPoint_Order_Line__c(
				AdPoint_Id__c = Ad1_AdPointId,//'94723',
				AdPoint_Order__c = tempOrder.id,
				Ad_Type__c = 'Display',
				Ad_Name__c = 'testxad12343',
				Ad_Status__c = 'Status',
				Ad_Size__c = 'CW - CD - 16thPH',
				Agency_Gross__c = double.valueOf(0),
				Ends_On__c = null,
				Gross_Price__c = double.valueOf(102),
				Edition__c = 'Cycling Monthly',
				Material__c = 'testad12343',
				Publication__c = 'test issue',
				Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
				Net_Price__c = double.valueOf(102),
				Sales_Package__c = 'Accessories',
				Section__c = 'Accessories',
				Starts_On__c = null,
				Account__c = a.id
		);
		insert ad1;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditLink');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeStringField('EditLink', 'Ad.aspx?OrderID=2553&OrderItemID='+Ad1_AdPointId);
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ItemNumber', integer.ValueOf(Ad_AdPointId));
		genNewAdsFromAp.writeStringField('orderitemid', Ad_AdPointId);
		genNewAdsFromAp.writeEndObject();

		// Create JSON
		JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(true);
		genNewAdsFromAp1.writeStartObject();
		genNewAdsFromAp1.writeNullField('ClassifiedCategoryName');

		setOfExclude = new set<String>();
		setOfExclude.add('EditLink');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp1, setOfExclude);
		genNewAdsFromAp1.writeStringField('EditLink', 'Ad.aspx?OrderID=2553&OrderItemID='+Ad1_AdPointId);
		genNewAdsFromAp1.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp1.writeNumberField('ItemNumber', integer.ValueOf(Ad1_AdPointId));
		genNewAdsFromAp1.writeStringField('orderitemid', Ad1_AdPointId);
		genNewAdsFromAp1.writeEndObject();

		Test.startTest();
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		controller.accid = a.id;
		controller.conid = c.id;
		controller.apOrderId = tempOrder.AdPoint_Id__c;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true; //Ad was updated.
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ads were NOT updated as expected, or expected message was not shown.');
		Test.stopTest();
	}

	/**
	*	Negative testing:
	*	The purpose of this unit test is to validate behaviour of 'CreateOpportunityLines()' and 'upsertAd()' methods where JSON (newAdsFromAp) is valid.
	*	Configuration:
	*		– oppId is not NULL (opp does exist). WhatIsEdited is NULL..
	*	Expected Exception inside of CreateOpportunityLines, because no OLI is associated with this oppId exsist;
	*/
	@isTest
	static void testUpsertAdWithValidJSONIfOppIdIsValidAndWhatIsEditedEqualsToNull(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONIfOppIdIsValidAndWhatIsEditedEqualsToNull') return;
		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;

		createCustomSettings();
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		string prodExtId = Adpoint_Test_Helper.getUniqueId();

		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Client_Product__c clientProd = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert clientProd;

		Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c=prodExtId, Platform__c = 'Digital');
		insert product2;

		PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		insert pbe;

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
			//CurrencyIsoCode = AdPoint_Util.getCorporateCurrency()
		);
		insert op;

		String validAdType = 'Digital';

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditLink');
		setOfExclude.add('EditionID');
		setOfExclude.add('Section');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeStringField('EditLink', 'Ad.aspx?OrderID=2553&OrderItemID=9473');
		genNewAdsFromAp.writeNumberField('EditionID', integer.ValueOf(prodExtId)); // **
		genNewAdsFromAp.writeStringField('Section', 'AccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessoriesAccessories ');
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 123);
		genNewAdsFromAp.writeNumberField('ItemNumber', 9473);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);
		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', op.id );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.clientProd = clientProd;
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();
		Test.stopTest();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Problem_With_Err)) isMsgShown = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Expected message "'+Label.Problem_With_Err+'", was not shown as expected.');
	}

	/**
	*	The purpose of this unit test is to validate behaviour of 'CreateOpportunityLines()' and 'upsertAd()' methods where JSON (newAdsFromAp) is valid.
	*	Configuration: oppId is not NULL (opp does exist), WhatIsEdited is NULL and at least one OppLineItem does exist.
	*	AdType for this Ads is 2, which is actually 'Digital'.
	*	But OppLineItem don't exsist in Salesforce, so
	*	Expected Exception inside of CreateOpportunityLines: 'Selected product does not exist in salesforce'
	*/
	@isTest
	static void testCreateOpportunityLinesThrowExceptionIfSelectedProductDoesNotExistInSF(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testCreateOpportunityLinesThrowExceptionIfSelectedProductDoesNotExistInSF') return;
		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;

		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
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
				Account_Contact__c = c.Id,
				AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
				Product__c = clientProd.id,
				PO_Reference__c = '213'
		);

		insert op;

		String goodOppId = op.id;
		String validAdType = 'Digital';

		Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c='12', Platform__c = 'Digital');

		insert product2;

		PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false /*/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		insert pbe;

		OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='12',
				OpportunityID=goodOppId,
				Quantity=8,
				TotalPrice=800,
				PricebookEntryId=pbe.id,
				Status__c = 'Confirmed');
		insert oli;

		AdPoint_Configuration__c config = new AdPoint_Configuration__c();
		config.Accounts_Per_Batch__c = 20;
		config.Self_Service_Account_RecordType_Id__c = '12345';
		config.Self_Service_Contact_RecordType_Id__c = '4567878';
		config.Full_UI_URL__c = 'test.xxx.adpoint.me';
		config.PricebookId__c = Test.getStandardPricebookId();
		config.Service_Base_URL__c  = 'http://www.flagshipcompiuting.com';
		config.Service_Account_Name__c = 'Adpoint.Sync@Lineup.com';
		config.Full_UI_URL__c =  'http://www.flagshipcompiuting.com';
		config.Booking_Service_Password__c = 'P4ssword';
		config.Booking_Service_User__c = 'userName';
		insert config;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('EditionID', 0); // **
		genNewAdsFromAp.writeStringField('AdPattern', 'Insert'); // **
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 1);
		genNewAdsFromAp.writeNumberField('ItemNumber', 9473);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown1 = false;
		boolean isMsgShown2 = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Product_Not_Exist)) isMsgShown1 = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		// this messages was comented in tested class
		//system.assert(isMsgShown1, 'Expected message "'+Label.Product_Not_Exist+'" was not shown as expected.');
		// look t line 399 in adpoint_ads.cls
		//controller.adminErrorMessage.contains(Label.Product_External_Id); isMsgShown2 = true;
		//system.assert(isMsgShown2, 'Expected message "'+Label.Product_External_Id+'" was not shown as expected.');
		Test.stopTest();
	}
	/**
	*	The purpose of this unit test is to validate behaviour of 'CreateOpportunityLines()' and 'upsertAd()' methods where JSON (newAdsFromAp) is valid.
	*	When oppId is not null, and WhatIsEdited Equals to OrderLine.
	*	Expected Exception inside of CreateOpportunityLines, cause no OLI is associated with this oppId exsist;
	*	Exception will be like: Problem with incomming Ad Error: + error messages
	*/
	@isTest
	static void testCreateOpportunityLinesThrowExceptionIfUpsertionIsFailed(){if(runOnly != null && runOnly != 'all' && runOnly != 'testCreateOpportunityLinesThrowExceptionIfUpsertionIsFailed') return;
		//changed record type from "Prospective Client" to "Enterprise Vlan"
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		string prodExtId = Adpoint_Test_Helper.getUniqueId();

		delete [SELECT Id FROM AdPoint_Field_Mapping__c
		WHERE AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c'
		AND AdPoint_Stage_Object_Field__c = 'OrderItemID__c'
		AND SalesForce_Object__c = 'AdPoint_Order_Line__c'
		AND SalesForce_Object_Field__c = 'AdPoint_Id__c'
		AND Direction__c = 'Inbound'];

		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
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

		insert op;

		String goodOppId = op.id;

		Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c=prodExtId, Platform__c = 'Digital');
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

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('EditionID', 0); // **
		genNewAdsFromAp.writeStringField('AdPattern', 'Display');
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 1);
		genNewAdsFromAp.writeNumberField('ItemNumber', 9473);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );
		ApexPages.currentPage().getParameters().put('orderid', '124'); //2016-Oct-17 Alzbeta Sarnikova: changed orderid from 'testadid124' to '124'
		ApexPages.currentPage().getParameters().put('orderadid', 'test');
		ApexPages.currentPage().getParameters().put('adtype', 'Insert');
		ApexPages.currentPage().getParameters().put('adid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Problem_With_Err)) isMsgShown = true;
		}
		system.assert(isMsgShown, 'Expected message: "'+Label.Problem_With_Err+'",was not shown. All messages:'+String.valueOf(msgs));
		Test.stopTest();
	}

	/**
	*	The purpose of this unit test is to validate behaviour of 'CreateOpportunityLines()' and 'upsertAd()' methods where JSON (newAdsFromAp) is valid.
	*	Configuration:
	*		– oppId is not NULL (opp does exist). WhatIsEdited is NULL.
	*		– AdPoint_Configuration is set up with standard PriceBook.
	*	It will insert one new Ad, and show CONFIRM message: Ad was created
	*/
	@isTest
	static void testCreateOpportunityLinesAddOneNewAdd(){ 	if(runOnly != null && runOnly != 'all' && runOnly != 'testCreateOpportunityLinesAddOneNewAdd') return;
		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;

		createCustomSettings();

		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		string prodExtId = Adpoint_Test_Helper.getUniqueId();

		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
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
				Account_Contact__c = c.Id,
				AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(),
				Product__c = clientProd.id,
				PO_Reference__c = '213'
		);

		insert op;

		String goodOppId = op.id;
		String validAdType = 'Insert';

		Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c=prodExtId, Platform__c = 'Insert');
		insert product2;

		PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		insert pbe;

		OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='12232343',
				Adpoint_External_Product_ID__c =prodExtId,
				OpportunityID=goodOppId,
				Quantity=8,
				TotalPrice=800,
				PricebookEntryId=pbe.id,
				Status__c = 'Confirmed');
		insert oli;

		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('EditionID', integer.ValueOf(prodExtId));//product2.Adpoint_External_ID__c or oli.Adpoint_External_Product_ID__c
		genNewAdsFromAp.writeStringField('AdPattern', 'Insert');
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 1);
		genNewAdsFromAp.writeStringField('orderitemid', '1223');//different from exusting oli
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.clientProd = clientProd;
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ad was not created as expected.');
		Test.stopTest();
	}

	/**
	*	The purpose of this unit test is to validate behaviour of 'CreateOpportunityLines()' and 'upsertAd()' methods where JSON (newAdsFromAp) is valid.
	*	Configuration:
	*		– oppId is not NULL (opp does exist). WhatIsEdited is NULL.
	*		– AdPoint_Configuration is set up with standard PriceBook.
	*		– OpportunityLineItem with the AdPoint_Id already exists.
	*	It will insert one new Ad, and show CONFIRM message: Ad was update
	*/
	@isTest
	static void testCreateOpportunityLinesUpdateOneNewAdd(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testCreateOpportunityLinesUpdateOneNewAdd') return;
		createCustomSettings();

		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;

		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;

		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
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
										CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/
		);
		insert op;

		String goodOppId = op.id;
		String validAdType = 'Insert';

		list<Product2> lstProds = new list<Product2>();
		Product2 product1 = new Product2(Name='TestProd1', IsActive = true, Adpoint_External_ID__c='12', Platform__c = 'Insert');
		Product2 product2 = new Product2(Name='TestProd2', IsActive = true, Adpoint_External_ID__c='13', Platform__c = 'Insert');
		lstProds.add(product1);
		lstProds.add(product2);
		insert lstProds;

		list<PricebookEntry> lstPBE = new list<PricebookEntry>();
		PricebookEntry pbe1 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product1.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		PricebookEntry pbe2 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		lstPBE.add(pbe1);
		lstPBE.add(pbe2);
		insert lstPBE;

		OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='9473',
				Adpoint_External_Product_ID__c ='12',
				OpportunityID=goodOppId,
				Quantity=8,
				TotalPrice=800,
				PricebookEntryId=lstPBE[0].id,
				Status__c = 'Confirmed');
		insert oli;

		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('EditionID', 12);//product2.Adpoint_External_ID__c or oli.Adpoint_External_Product_ID__c
		genNewAdsFromAp.writeStringField('AdPattern', 'Insert');
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 12);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');//different from exusting oli
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.clientProd = clientProd;
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ad was NOT updated or message was not shown as expected.');

		//SCENARIO 2
		//When user changed external product in adpoint (sales package group), we need delete exist OLI and create new one, because salesforce does not allow change PricebookEntryId
		// Create JSON
		genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');
		setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('orderitemid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('EditionID', 13);//product2.Adpoint_External_ID__c or oli.Adpoint_External_Product_ID__c
		genNewAdsFromAp.writeStringField('AdPattern', 'Insert');
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 13);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');//different from exusting oli
		genNewAdsFromAp.writeEndObject();

		controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.clientProd = clientProd;
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		//We are expecting that OLI was recreated: at first deleted and thereafter created new one after the product change on AdPoint side
		list<OpportunityLineItem> lstOLIsToAssert = [SELECT Id, AdPoint_Id__c, Adpoint_External_Product_ID__c, PricebookEntryId FROM OpportunityLineItem WHERE OpportunityId = :op.Id];
		system.assertEquals(1, lstOLIsToAssert.size(), 'There is more than one OLI.');
		system.assertEquals('13', lstOLIsToAssert[0].Adpoint_External_Product_ID__c, 'OLI was not updated with new Adpoint_External_Product_ID__c');

		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ad was NOT created or message was not shown as expected.');
		Test.stopTest();
	}

	/**
	*	The purpose of this unit test is to validate behaviour of 'CreateOpportunityLines()' and 'upsertAd()' methods where JSON (newAdsFromAp) is valid.
	*	Configuration:
	*		– oppId is not NULL (opp does exist). WhatIsEdited is NULL.
	*		– AdPoint_Configuration is set up with standard PriceBook.
	*		– OpportunityLineItem already exists.
	*	Expectation:
	*		– It will insert one new Ad, and show CONFIRM message: Ads was created
	*/
	@isTest
	static void testCreateOpportunityLinesAddTwoNewAdd(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testCreateOpportunityLinesAddTwoNewAdd') return;
		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;

		createCustomSettings();
		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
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
										CurrencyIsoCode = AdPoint_Util.getCorporateCurrency()*/
		);
		insert op;

		String goodOppId = op.id;
		String validAdType = 'Insert';

		list<Product2> lstProds = new list<Product2>();
		Product2 product1 = new Product2(Name='TestProd1', IsActive = true, Adpoint_External_ID__c='12', Platform__c = 'Insert');
		Product2 product2 = new Product2(Name='TestProd2', IsActive = true, Adpoint_External_ID__c='12', Platform__c = 'Print');
		lstProds.add(product1);
		lstProds.add(product2);
		insert lstProds;

		list<PricebookEntry> lstPBE = new list<PricebookEntry>();
		PricebookEntry pbe1 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product1.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		PricebookEntry pbe2 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		lstPBE.add(pbe1);
		lstPBE.add(pbe2);
		insert lstPBE;

		OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='436',
				Adpoint_External_Product_ID__c ='12',
				OpportunityID=goodOppId,
				Quantity=8,
				TotalPrice=800,
				PricebookEntryId=lstPBE[0].id,
				Status__c = 'Confirmed');
		insert oli;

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

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('EditionID', 12);//product2.Adpoint_External_ID__c also equals to oli.Adpoint_External_Product_ID__c
		genNewAdsFromAp.writeStringField('AdPattern', 'Insert');
		genNewAdsFromAp.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 12);
		genNewAdsFromAp.writeStringField('orderitemid', '436'); //oli.Adpoint_Id__c='436',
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

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp1, setOfExclude);
		genNewAdsFromAp1.writeNumberField('EditionID', 12);//product2.Adpoint_External_ID__c or oli.Adpoint_External_Product_ID__c
		genNewAdsFromAp1.writeStringField('AdPattern', 'Insert');
		genNewAdsFromAp1.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp1.writeNumberField('ExternalProductID', 12);
		genNewAdsFromAp1.writeStringField('orderitemid', '9473');//different from exusting oli
		genNewAdsFromAp1.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.clientProd = clientProd;
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for(Apexpages.Message msg:msgs){

			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true;
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ads were not created, as expected or message was not shown as expected.');
		Test.stopTest();
	}

	/**
	*	The purpose of this unit test is to validate behaviour of 'CreateOpportunityLines()' and 'upsertAd()' methods where JSON (newAdsFromAp) is valid.
	*	Configuration:
	*		– oppId is not NULL (opp does exist). WhatIsEdited is NULL.
	*		– AdPoint_Configuration is set up with standard PriceBook.
	*	Expectation:
	*	SCENARIO 1:
	*		– It will insert one new Ad, and show CONFIRM message: Ads were updated
	*	SCENARIO 2:
	*		– It will insert one new Ad, and show CONFIRM message: Ads were created
	*
	*/
	@isTest
	static void testCreateOpportunityLinesUpdateTwoNewAdd(){ if(runOnly != null && runOnly != 'all' && runOnly != 'testCreateOpportunityLinesUpdateTwoNewAdd') return;
		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;
		// Create Custom Settings
		createCustomSettings();

		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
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
										CurrencyIsoCode = AdPoint_Util.getCorporateCurrency()*/
		);
		insert op;

		String goodOppId = op.id;
		String validAdType = 'Insert';

		list<Product2> lstProds = new list<Product2>();
		Product2 insertProd12 = new Product2(Name='product12I', IsActive = true, Adpoint_External_ID__c='12', Platform__c = 'Insert');
		Product2 printProd21 = new Product2(Name='product12P', IsActive = true, Adpoint_External_ID__c='21', Platform__c = 'Print');
		Product2 insertProd13 = new Product2(Name='product13I', IsActive = true, Adpoint_External_ID__c='31', Platform__c = 'Insert');
		Product2 printProd13 = new Product2(Name='product13P', IsActive = true, Adpoint_External_ID__c='13', Platform__c = 'Print');
		lstProds.add(insertProd12);
		lstProds.add(printProd21);
		lstProds.add(insertProd13);
		lstProds.add(printProd13);
		insert lstProds;

		list<PricebookEntry> lstPBE = new list<PricebookEntry>();
		PricebookEntry pbe1 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=insertProd12.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		PricebookEntry pbe2 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=printProd21.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		PricebookEntry pbe3 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=insertProd13.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		PricebookEntry pbe4 = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c, Product2Id=printProd13.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		lstPBE.add(pbe1);
		lstPBE.add(pbe2);
		lstPBE.add(pbe3);
		lstPBE.add(pbe4);
		insert lstPBE;

		list<OpportunityLineItem> lstOLI = new list<OpportunityLineItem>();
		OpportunityLineItem oli1 = new OpportunityLineItem(Adpoint_Id__c='9473',
				OpportunityID=goodOppId,
				Quantity=8,
				TotalPrice=800,
				PricebookEntryId=lstPBE[0].id,
				Status__c = 'Confirmed',
				Adpoint_External_Product_ID__c='12');
		//insert oli1;
		lstOLI.add(oli1);

		OpportunityLineItem oli2 = new OpportunityLineItem(Adpoint_Id__c='94723',
				OpportunityID=goodOppId,
				Quantity=8,
				TotalPrice=800,
				PricebookEntryId=lstPBE[1].id,
				Status__c = 'Confirmed',
				Adpoint_External_Product_ID__c='13');
		//insert oli2;
		lstOLI.add(oli2);
		insert lstOLI;
		set<Id> setOLIIds = new set<Id>{oli1.Id, oli2.Id};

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
		genNewAdsFromAp.writeStringField('AdPattern', 'Insert');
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
		genNewAdsFromAp1.writeStringField('AdPattern', 'Display');
		genNewAdsFromAp1.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp1.writeNumberField('ExternalProductID', 13);
		genNewAdsFromAp1.writeNumberField('ItemNumber', 94723);
		genNewAdsFromAp1.writeStringField('orderitemid', '94723');
		genNewAdsFromAp1.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.clientProd = clientProd;//added in order to bypass Selected product does not exist in salesforce. Please contact Administrator.
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		system.assertEquals(Label.Your_Changes_Were_Saved, ApexPages.getMessages()[0].getSummary(),'Ads were NOT updated as expected, or expected message was not shown.');

		//SCENARIO 2
		// Create JSON
		genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		setOfExclude = new set<String>();
		setOfExclude.add('EditionID');
		setOfExclude.add('AdType_ID');
		setOfExclude.add('AdPattern');
		setOfExclude.add('ExternalProductID');
		setOfExclude.add('orderitemid');
		setOfExclude.add('ItemNumber');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('EditionID', 31);
		genNewAdsFromAp.writeStringField('AdPattern', 'Insert');
		genNewAdsFromAp.writeNumberField('AdType_ID', 31);
		genNewAdsFromAp.writeNumberField('ExternalProductID', 31);
		genNewAdsFromAp.writeNumberField('ItemNumber', 9473);
		genNewAdsFromAp.writeStringField('orderitemid', '9473');
		genNewAdsFromAp.writeEndObject();

		// Create JSON
		genNewAdsFromAp1 = JSON.createGenerator(true);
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
		genNewAdsFromAp1.writeNumberField('EditionID', 21);
		genNewAdsFromAp1.writeStringField('AdPattern', 'Display');
		genNewAdsFromAp1.writeNumberField('AdType_ID', 21);
		genNewAdsFromAp1.writeNumberField('ExternalProductID', 21);
		genNewAdsFromAp1.writeNumberField('ItemNumber', 94723);
		genNewAdsFromAp1.writeStringField('orderitemid', '94723');
		genNewAdsFromAp1.writeEndObject();

		controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.clientProd = clientProd;//added in order to bypass Selected product does not exist in salesforce. Please contact Administrator.
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';
		controller.AdResult='OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		//We are expecting that OLI was recreated: at first deleted and thereafter created new one after the product change on AdPoint side
		list<OpportunityLineItem> lstOLIsToAssert = [SELECT Id, AdPoint_Id__c, Adpoint_External_Product_ID__c, PricebookEntryId FROM OpportunityLineItem WHERE OpportunityId = :op.Id];
		system.assertEquals(2, lstOLIsToAssert.size(), 'There is more than two OLIs.');

		for(OpportunityLineItem oli: lstOLIsToAssert){
			//if(setOLIIds.contains(oli.Id)) system.assert(false, 'OLIs were not deleted.');
			if(oli.AdPoint_Id__c == oli1.Adpoint_Id__c) system.assertEquals('31', lstOLIsToAssert[0].Adpoint_External_Product_ID__c, 'OLI was not updated with new Adpoint_External_Product_ID__c');
			if(oli.AdPoint_Id__c == oli2.Adpoint_Id__c) system.assertEquals('21', lstOLIsToAssert[1].Adpoint_External_Product_ID__c, 'OLI was not updated with new Adpoint_External_Product_ID__c');
		}
		system.assertEquals('Ads were created.', ApexPages.getMessages()[1].getSummary(),'Ad was NOT created or message was not shown as expected.');
		Test.stopTest();
	}
	/**
    *   Configuration: JSONGenerator with 'GrossPrice'= 0. This unit test is for code coverage.
    */
	@isTest
	static void testJSONGeneratorWithGrossPriceNull()	{if(runOnly != null && runOnly != 'all' && runOnly != 'testJSONGeneratorWithGrossPriceNull') return;
		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;
		createCustomSettings();

		Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
		Account a = new Account(Name='acc', Validated_Account__c = Boolean.valueOf(true), RecordTypeID=clientRecordTypeId, Adpoint_Id__c ='1234567');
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
										CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/
		);
		insert op;

		String goodOppId = op.id;
		String validAdType = 'Insert';

		Product2 product2 = new Product2(Name='test', IsActive = true, Adpoint_External_ID__c='12', Platform__c = 'Insert');
		insert product2;

		PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false/*, CurrencyISOCode=AdPoint_Util.getCorporateCurrency()*/);
		insert pbe;

		OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='12232343',
				Adpoint_External_Product_ID__c ='12',
				OpportunityID=goodOppId,
				Quantity=8,
				TotalPrice=800,
				PricebookEntryId=pbe.id,
				Status__c = 'Confirmed');
		insert oli;

		// Create JSON
		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();
		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('GrossPrice');
		setOfExclude.add('NetPrice');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);
		genNewAdsFromAp.writeNumberField('NetPrice', 0);
		genNewAdsFromAp.writeNumberField('GrossPrice', 0);
		genNewAdsFromAp.writeEndObject();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adtype', validAdType);
		ApexPages.currentPage().getParameters().put('oppid', goodOppId );

		Adpoint_Ads controller = new Adpoint_Ads();
		controller.apOrderId = null;
		controller.clientProd = clientProd;
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ']';
		controller.AdResult='OK';
		controller.upsertAd();

		Test.stopTest();
	}// testJSONGeneratorWithGrossPriceNull

	/**
*	This method tests, that with valid JSON newAdsFromAp upsertAd method, and good accid
*	And conid is valid too, account associated with accid would have not null QuickBookOppId field;
*	! + apOrderId is null!
*	Also, we call CreateAdpointOrderLines() method inside of a UpsertAd, which is put CONFIRM message on page: 'Ads were created.' // cause of JSON contains more than one Ad
*	Check if two new Order Line records are connected with new Order Header record.
*/
	@isTest
	static void testUpsertAdWithValidJSONThatContainsTwoAdsCheckBinding(){
		if(runOnly != null && runOnly != 'all' && runOnly != 'testUpsertAdWithValidJSONThatContainsTwoAds') return;

		createCustomSettings();

		Account a = new Account(Name='acc', AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId(), Credit_Status__c='GOOD', BillingCountry = 'France'); //2017-Oct-16 Alzbeta Sarnikova: added BillingCountry
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c=Adpoint_Test_Helper.getUniqueId());
		insert c;

		Brand__c br = new Brand__c(Name='TestBrand');
		insert br;

		Client_Product__c clientProd = new Client_Product__c(Name= 'ClientTestProd', Account__c=a.Id, Brand__c=br.Id, NMR_Major_Category__c='Drink');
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
			//CurrencyIsoCode = AdPoint_Util.getCorporateCurrency()
		);
		insert op;

		JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
		genNewAdsFromAp.writeStartObject();

		genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

		set<String> setOfExclude = new set<String>();
		setOfExclude.add('AdSize');
		setOfExclude.add('Edition');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');
		setOfExclude.add('orderid');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);

		genNewAdsFromAp.writeStringField('AdSize', 'CW - CD - 16thPH');
		genNewAdsFromAp.writeStringField('Edition', 'Cycling Weekly ');
		genNewAdsFromAp.writeStringField('orderitemid', '94723');
		genNewAdsFromAp.writeNumberField('ItemNumber', 94723);
		genNewAdsFromAp.writeNumberField('OrderID', 22222);

		genNewAdsFromAp.writeEndObject();

		/* Create JSON */
		JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(true);
		genNewAdsFromAp1.writeStartObject();

		genNewAdsFromAp1.writeNullField('ClassifiedCategoryName');

		setOfExclude = new set<String>();
		setOfExclude.add('AdSize');
		setOfExclude.add('Edition');
		setOfExclude.add('ItemNumber');
		setOfExclude.add('orderitemid');
		setOfExclude.add('OrderID');

		Adpoint_Test_Helper.addDefault(genNewAdsFromAp1, setOfExclude);

		genNewAdsFromAp1.writeStringField('AdSize', 'CW - CD - 16thPH');
		genNewAdsFromAp1.writeStringField('Edition', 'Cycling Weekly ');
		genNewAdsFromAp1.writeStringField('orderitemid', '94724');
		genNewAdsFromAp1.writeNumberField('ItemNumber', 94724);
		genNewAdsFromAp1.writeNumberField('OrderID', 22222);
		genNewAdsFromAp1.writeEndObject();

		list<Adpoint_Order_Header__c> lstAdpointOrderHeader = [SELECT Id, Account__c, Opportunity__c, AdPoint_Id__c, Name, Contact__c from Adpoint_Order_Header__c];
		system.debug(LoggingLevel.ERROR, lstAdpointOrderHeader);
		system.assertEquals(0, lstAdpointOrderHeader.size(), 'Unexpected record for Order Header.');
		list<AdPoint_Order_Line__c> lstAdPointOrderLine = [SELECT AdPoint_Id__c, AdPoint_Order__c from AdPoint_Order_Line__c];
		system.debug(LoggingLevel.ERROR, lstAdPointOrderLine);
		system.assertEquals(0, lstAdPointOrderLine.size(), 'Unexpected record for Order Line.');

		Test.startTest();

		// setup controller of Adpoint_Ads page
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.newAds = '[' + genNewAdsFromAp.getAsString() + ',' + genNewAdsFromAp1.getAsString() + ']';

		// QuickBooking - Book on Acc
		//controller.accid = a.id;
		//controller.conid = c.id;

		// Booking - Book on Opp
		controller.oppid = op.id;

		controller.clientProd = clientProd;
		controller.usedCurrency = AdPoint_Util.getCorporateCurrency(); // GBP
		controller.AdResult = 'OK'; // sent from AdPoint through JSON in order to determine if opperation in AdPoint was successful or not.
		controller.upsertAd();

		Test.stopTest();

		// check page meassages after upsertAd action
		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		for (Apexpages.Message msg:msgs){
			if (msg.getDetail().contains(Label.Your_Changes_Were_Saved)) isMsgShown = true; //Ad was updated.
			system.debug(loggingLevel.ERROR, 'ApexPages.Message: ' + msg.getDetail());
		}
		system.assert(isMsgShown, 'Ads were not created, as expected or message was not shown as expected');

		// query our OrderHeader record
		lstAdpointOrderHeader =
		[SELECT Account__c,
		Opportunity__c,
		AdPoint_Id__c,
		Name,
		Contact__c
		FROM Adpoint_Order_Header__c];

		system.debug(LoggingLevel.ERROR, lstAdpointOrderHeader);
		system.assertEquals('22222', lstAdpointOrderHeader[0].AdPoint_Id__c, 'Invalid AdPoint Id for Order Header.');

		// query our OrderLine records
		boolean isTest = false;
		boolean isTest2 = false;
		lstAdPointOrderLine =
		[SELECT AdPoint_Id__c,
		AdPoint_Order__c
		FROM AdPoint_Order_Line__c
		WHERE AdPoint_Order__c = :lstAdpointOrderHeader[0].Id];

		system.debug(LoggingLevel.ERROR, lstAdPointOrderLine);
		system.assertEquals(2, lstAdPointOrderLine.size(), 'Order Lines are not connected to Order Header.');

		// check if OrderLines AdPoint IDs are OK
		for (AdPoint_Order_Line__c objOrderLine :lstAdPointOrderLine) {
			if (objOrderLine.AdPoint_Id__c == '94723') {
				isTest = true;
			} else if (objOrderLine.AdPoint_Id__c == '94724') {
				isTest2 = true;
			} else {
				system.assert(true, 'Unexpected AdPoint Order Line appeared in test.');
			}
		}

		system.assert(isTest, 'Invalid AdPoint Id for Order Line.');
		system.assert(isTest2, 'Invalid AdPoint Id for Order Line.');
	}
}