/**
* This class contains unit tests for validating the behavior of
* ‘Adpoint_Ads2.cls’ (VF page controller).
* @autor Jana Cechova
* Created: 2015-Nov-11
*/
@isTest(seeAllData = false)
private class Adpoint_Ads_Test {

    static boolean useMultipleCurrencies = AdPoint_Util.isMultiCurrencyOrganizationSetToTrue();
    //changed record type from "Prospective Client" to "Enterprise Vlan"
	static Id clientRecordTypeId = AdPoint_Settings.AccRecordTypeId;
	//changed record type from "Canvas stage funcionality" to "Opportunity Vlan"
	static Id canvasStageFunctionalityRecordTypeId = AdPoint_Settings.OppRecordTypeId;
	static Integer numOfAccts = 1;
	static Integer numOfOpportunity = 1;
	static Integer numOfProducts = 30;
	static Integer numOfAdpointStageAd = 1;
	static list<Account> listAccounts = new list<Account>();
	static list<AdPoint_Stage_Ad__c> listAdPointStageAds = new list<AdPoint_Stage_Ad__c>();
	static list<Opportunity> listOpportunities = new list<Opportunity>();
	static list<Product2> listProducts = new list<Product2>();
	static list<PricebookEntry> listStandardProductEntries = new list<PricebookEntry>();
	static Id pricebookId;
	static Contact objectContact;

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
	*	Method to create test data of default cardinality
	*/
	static void CreateTestData() {
		CreateTestData(numOfAccts, numOfOpportunity, numOfProducts, numOfAdpointStageAd);
	}

	/**
	*	Method to create test data of required cardinality
	*/
	/*@testSetup*/
	static void CreateTestData(
			Integer aNumOfAccts,
			Integer aNumOfOpportunity,
			Integer aNumOfProducts,
			Integer aNumOfAdpointStageAd) {

		// create FieldMapping from static resource
		AdPoint_Test_Helper.CreateFieldMappingData();
		insert new List<AdPoint_Field_Mapping__c>{
			new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
                AdPoint_Stage_Object_Field__c = 'OrderItemID__c',
                SalesForce_Object__c = 'AdPoint_Order_Line__c',
                SalesForce_Object_Field__c = 'AdPoint_Id__c',
                Direction__c = 'Inbound'
            )
		};

		// construct Custom Settings
		createCustomSettings();

        // Insert a test product.
        for(integer i=0; i<aNumOfProducts; i++){
            listProducts.add(new Product2(
                Name = 'Product'+string.valueOf(i),
                AdPoint_Sales_Package_Group_Id__c = 5,
                Media_Group_Code__c = 'WWEL',
                Family = 'INSPIRE M&M',
                Platform__c = 'Digital',
                IsActive = true
            ));
        }
        insert listProducts;

        // Get standard price book ID.
        // This is available irrespective of the state of SeeAllData.
        pricebookId = system.Test.getStandardPricebookId();

        // Standard price book entries require the standard price book ID we got earlier.
        // Insert a price book entries for the standard price book.
        for(integer i = 0; i < aNumOfProducts; i++){
            listStandardProductEntries.add(new PricebookEntry(Pricebook2Id = pricebookId,
                                                                Product2Id = listProducts[i].Id,
                                                                UnitPrice = 0,
                                                                IsActive = true
                                                              )
                                            );
        }
        insert listStandardProductEntries;

		// CREATE ACCOUNT
		for (Integer i = 0; i < aNumOfAccts; i++) {
			listAccounts.add(new Account(Name='testAccount' + String.valueOf(i),
									 	RecordTypeId = clientRecordTypeId,
								 		Validated_Account__c = true
								 ));
		}
		insert listAccounts;

		// CREATE CONTACT
		objectContact = new Contact(LastName='TestLastName',
									 		AccountID = listAccounts[0].id,
									 		AdPoint_Id__c = Adpoint_Test_Helper.getUniqueId(),
								 			Adpoint_Sync_Due__c = true
								 );
		insert objectContact;

		// CREATE BRAND
		Brand__c testCurrencyBrand = new Brand__c (Name = 'testCurrencyBrand01',
													Account__c = listAccounts[0].id);
		insert testCurrencyBrand;

		// CREATE CLIENT PRODUCT
		Client_product__c clientProduct = new Client_product__c (Name = 'Test Product Name',
																Account__c = listAccounts[0].id,
																Brand__c = testCurrencyBrand.id/*,
																CurrencyIsoCode = AdPoint_Util.getValueFromISOCodes() //EUR */
																);
		insert clientProduct;

		// CREATE OPPORTUNITIES
		for (Integer i = 0; i < aNumOfOpportunity; i++) {
			listOpportunities.add(new Opportunity(Name='opp',
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20),
										Account_Contact__c = objectContact.id,
										Probability = Integer.valueOf('100'),
										Amount = Decimal.ValueOf('38040.00'),
										AdPoint_Id__c = Adpoint_Test_Helper.getUniqueId(),
										AccountId = listAccounts[0].id,
										Product__c = clientProduct.id,
										PO_Reference__c = '213',
										//CurrencyIsoCode = AdPoint_Util.getCorporateCurrency(),
										RecordTypeId = canvasStageFunctionalityRecordTypeId,
										Adpoint_Sync_Due__c = true,
										Pricebook2Id = pricebookId
										));
		}
     	insert listOpportunities;

		// CREATE ADPOINT STAGE AD
		for (Integer i = 0; i < aNumOfAdpointStageAd; i++) {
			listAdPointStageAds.add(new AdPoint_Stage_Ad__c(
            	AdPattern__c = 'Display',
            	AdSize__c = 'Full Page',
                AdStatus__c = 'Pre booking',
                AdType__c = 'TestType',
                Edition__c = 'TestEdition',
                EditionID__c =  '13.0',
                EndDate__c =  null,
                GrossPrice__c = 12000.0 + i,
                MaterialName__c = 'Full Page',
                NetPrice__c = 12000.0 + i,
                OrderID__c = 388.9,
                OrderItemID__c = '1100' + i,
                QuantityOrdered__c = i,
                Opportunity__c = listOpportunities[0].id ,
                Currency__c = 'EUR'
                //,CurrencyIsoCode = usedCurrency
            ));
		} // for
		insert listAdPointStageAds;
	}

	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		- 	oppid is good
	*		-	adtype is Digital
	*		-	orderid is populated
	*	Expectation:
	*		-	FormMode should be 'SFDC - Add Pipeline'.
	*/
	static testMethod void testPositiveFormModeAddPipeline(){
		// If organization is Singe Currency , then test class will not triggered.
		if(useMultipleCurrencies == false) return;
		CreateTestData();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('oppid', listOpportunities[0].id );
		ApexPages.currentPage().getParameters().put('adtype', 'Digital');
		ApexPages.currentPage().getParameters().put('orderid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();
		system.assertEquals('SFDC - Add Pipeline', controller.FormMode, 'FormMode should equals to: SFDC - Add Pipeline');

		Test.stopTest();

	}
	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		- adid is populated
	*		- adtype is Digital
	*		- oppid is good
	*		- orderid is populated
	*	Expected result:
	*		- FormMode should be 'SFDC - Editing Pipeline'
	*/
	static testMethod void testPositiveFormModeEditingPipeline(){
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;
		CreateTestData();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adid', 'test');
		ApexPages.currentPage().getParameters().put('oppid', listOpportunities[0].id );
		ApexPages.currentPage().getParameters().put('adtype', 'Digital');
		ApexPages.currentPage().getParameters().put('orderid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();

		system.assertEquals('OLI', controller.WhatIsEdited, 'What is edited should be OLI.');
		system.assertEquals('SFDC - Editing Pipeline', controller.FormMode, 'FormMode should equals to: SFDC - Editing Pipeline');

		Test.stopTest();
	}//testFormModeEditingPipeline

	/**
	*	The purpose of this unit test is to validate behavior of of Adpoint_Ads() constructor, where
	*	Configuration:
	*		– good op id
	*		- good orderid
	*		- good orderadid
	*		- adtype is Digital
	*	Expected result:
	*		- FormMode should be 'Editing Booked Ad'
	*/
	static testMethod void  testPositiveFormModeEditingBookedAd(){
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;
		CreateTestData();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adid', 'test');
		ApexPages.currentPage().getParameters().put('oppid', listOpportunities[0].id );
		ApexPages.currentPage().getParameters().put('adtype', 'Digital');
		ApexPages.currentPage().getParameters().put('orderid', 'test2553');
		ApexPages.currentPage().getParameters().put('orderadid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();
		system.assertEquals('OrderLine',controller.WhatIsEdited);
		system.assertEquals('SFDC - Editing Booked Ad', controller.FormMode, 'FormMode should equals to: SFDC - Editing Booked Ad');

		Test.stopTest();
	}//testFormModeEditingBookedAd()

	/**
	*	This method checks, that .getCanvasParams() returns something valid if displayCanvas is 'showsync'
	*/
	static testMethod void testGetCanvasParamsReturnsNullIfDisplayCanvasShowSync()	{
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;
		CreateTestData();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);
		ApexPages.currentPage().getParameters().put('accid', listAccounts[0].id);
		ApexPages.currentPage().getParameters().put('newid', objectContact.id);
		ApexPages.currentPage().getParameters().put('adtype', 'valid');
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.displayCanvas = 'showSync';

		system.assert(controller.getCanvasParams().contains('SFCustomerID'), 'DisplayCanvas is showSync - getCanvasParams returns string that contains SFCustomerID');
		Test.stopTest();
	}
	static testMethod void positiveTestErrorMessageContactIsMissing()	{
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;
		CreateTestData();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);
		ApexPages.currentPage().getParameters().put('accid', listAccounts[0].id);
		ApexPages.currentPage().getParameters().put('newid', '');
		ApexPages.currentPage().getParameters().put('adtype', 'valid');
		Adpoint_Ads controller = new Adpoint_Ads();
		controller.displayCanvas = 'showSync';


		Test.stopTest();
	}
	/**
	*  The purpose of this unit test is to validate behavior of Adpoint_Ads() constructor, where
    *   Configuration:
    *       - adminfix = 'missingoli'
    *   Constructor gets parameters from adminfix
    */
	@isTest
    static void testAdminFix()	{

		Test.startTest();

		string admFix = 'missingoli';

        Test.setCurrentPage(Page.Adpoint_Ads);

        ApexPages.currentPage().getParameters().put('adminfix', admFix);
        Adpoint_Ads controller = new Adpoint_Ads();
        controller.upsertAd();

        system.assertEquals(admFix,controller.adminfix,'Method did not get parameters from adminfix correctly.');

		Test.stopTest();
	}// testAdminFix()

	static testMethod void  testPositiveInsert1(){
		// If organization is Singe Currency , then test class will not triggered.
    	if(useMultipleCurrencies == false) return;
		CreateTestData();

		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Ads);

		ApexPages.currentPage().getParameters().put('adid', 'test');
		ApexPages.currentPage().getParameters().put('oppid', listOpportunities[0].id );
		ApexPages.currentPage().getParameters().put('adtype', 'Digital');
		ApexPages.currentPage().getParameters().put('orderid', 'test2553');
		ApexPages.currentPage().getParameters().put('orderadid', 'test');

		Adpoint_Ads controller = new Adpoint_Ads();
		system.assertEquals('OrderLine',controller.WhatIsEdited);
		system.assertEquals('SFDC - Editing Booked Ad', controller.FormMode, 'FormMode should equals to: SFDC - Editing Booked Ad');

		Test.stopTest();
	}//testFormModeEditingBookedAd()

	/**
	 * Test method to test issue with "SalesForce Too many SOQL queries: 101 when
	 * saving an order" - when too namy ads was realted to order. Issue was fixed
	 * by bulkyfying StageAd trigger.
	 */
	static testMethod void  testNegativeBulkInsertStageAd(){
		Test.startTest();
		// just create and insert 102 Stage Ads
		CreateTestData(1/*acc*/, 1/*opp*/, 30/*product*/, 102/*ad*/);
		Test.stopTest();
	}//testFormModeEditingBookedAd()
}