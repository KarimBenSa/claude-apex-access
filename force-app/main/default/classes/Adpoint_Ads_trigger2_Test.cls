/** 
 * This class contains unit tests for validating the behavior of Apex class Adpoint_Ads_trigger2.cls
 *
 * @autor Vladimir Nosian (ccanalyst@cassacloud.com)
 * Created: 
 */
 @isTest
private class Adpoint_Ads_trigger2_Test {
	static final Integer NUM_OF_BULK = 201;

	static Opportunity objOpp;

	/**
    * The purpose of this method is to create test data.
    */
    @testSetup
	static void createTestData() {

		//Generate Opportunity
		objOpp = new Opportunity(
			Name = 'test opportunity',
			StageName = 'Open',
			CloseDate = system.today().addDays(1),
			//AdPoint_Customer_Id__c
			AdPoint_Id__c = '1111111'
		);
		insert objOpp;

		insert new Adpoint_Order_Header__c(
			AdPoint_Id__c = '2222222',
			Name = 'adp_order_header_test',
			Opportunity__c = objOpp.Id
		);

		//Generate Product
		Product2 objProd = new Product2(Name = 'test product', IsActive = true);
		insert objProd;

		//Generate PricebookEntry
		PricebookEntry objPriceBookEntry = new PricebookEntry(
			IsActive = true,
			UnitPrice = 1,
			Pricebook2Id = Test.getStandardPricebookId(),
			Product2Id = objProd.Id
		);
		insert objPriceBookEntry;

		insert new OpportunityLineItem(
			OpportunityId = objOpp.Id,
			Quantity = 1000,
			TotalPrice = 1000,
			PricebookEntryId = objPriceBookEntry.Id,
			AdPoint_Id__c = '3333333'
		);
			
  		insert new List<AdPoint_Field_Mapping__c>{
  			//new AdPoint_Field_Mapping__c(
  			//	SalesForce_Object_Field__c
  			//	AdPoint_Stage_Object_Field__c
  			//	AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c'
  			//	SalesForce_Object__c = 'OpportunityLineItem',
  			//	Direction__c = 'Inbound'
  			//),
  			//new AdPoint_Field_Mapping__c(
  			//	SalesForce_Object_Field__c
  			//	AdPoint_Stage_Object_Field__c
  			//	AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c'
  			//	SalesForce_Object__c = 'OpportunityLineItem',
  			//	Direction__c = 'Inbound'
  			//),
  			//new AdPoint_Field_Mapping__c(
  			//	SalesForce_Object_Field__c
  			//	AdPoint_Stage_Object_Field__c
  			//	AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c'
  			//	SalesForce_Object__c = 'OpportunityLineItem',
  			//	Direction__c = 'Inbound'
  			//),
			new AdPoint_Field_Mapping__c(
  				SalesForce_Object_Field__c = 'AdPoint_Id__c',
  				AdPoint_Stage_Object_Field__c = 'OrderItemID__c',
  				AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
  				SalesForce_Object__c = 'AdPoint_Order_Line__c',
  				Direction__c = 'Inbound'
  			),
			new AdPoint_Field_Mapping__c(
  				SalesForce_Object_Field__c = 'Opportunity__c',
  				AdPoint_Stage_Object_Field__c = 'OppId__c',
  				AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
  				SalesForce_Object__c = 'AdPoint_Order_Line__c',
  				Direction__c = 'Inbound'
  			)
  		};
	}// end createTestData

	/**
    * The purpose of this method is to load test data created using anotation @testSetup.
    */
	static void loadTestData() {
		if (objOpp == null) {
			objOpp = [SELECT Id FROM Opportunity WHERE Name = 'test opportunity' LIMIT 1];
		}

	}// end loadTestData
	
	/**
    * This test method testMixInsert contains unit tests for validating the behavior of Adpoint_Ads_trigger2.cls class.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Test 
    * Expectations: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testMixInsert() {
    	String testingMethodName = 'testMixInsert';

    	// CREATE TEST DATA
    	loadTestData();

    	List<AdPoint_Stage_Ad__c> lstAdpAds = new List<AdPoint_Stage_Ad__c>{
				new AdPoint_Stage_Ad__c(
					OrderItemID__c = '2222222',
					OrderIdHeader__c = '2222222',
					Opportunity__c = objOpp.Id,
					OppId__c = objOpp.Id,
					AdStatus__c = 'test_status',
					EditionID__c = 'test_edition_id',
					Edition__c = 'test_edition',
					GrossPrice__c = 1,
					NetPrice__c = 1
				),
				new AdPoint_Stage_Ad__c(
					OrderItemID__c = '2222222',
					Opportunity__c = objOpp.Id,
					OppId__c = objOpp.Id,
					OrderID__c = 2222222,
					//AccId__c = null //
					AdStatus__c = 'test_status',
					EditionID__c = 'test_edition_id',
					Edition__c = 'test_edition',
					GrossPrice__c = 1,
					NetPrice__c = 1
				)
			};

		//GOVERNOR_LIMITS
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		//RUN TEST
		system.Test.startTest();
			
			insert lstAdpAds;

		//GOVERNOR_LIMITS
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		//ASSERTS

		system.assertEquals(1, [SELECT count() FROM Adpoint_Order_Header__c WHERE AdPoint_Id__c = '2222222'], 'Ujexpected number of records in object Adpoint_Order_Header__c');
		
		//GOVERNOR_LIMITS
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());	
    }//end testMixInsert
}