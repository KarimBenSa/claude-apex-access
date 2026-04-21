/** 
 * This class contains unit tests for validating the behavior of Apex controller class AdPoint_OpportunityAddress.cls of page AdPoint_OpportunityAddress.page.
 * @autor Miloslav Feriancik (ccanalyst@cassacloud.com)
 * Created: October 2, 2017
 */
@isTest(seeAllData = false)
private class AdPoint_OpportunityAddress_Test {
	
	static boolean insertContract = true;
	static integer numOfAcct = 1;
	static integer numOfOpp = 1;
	static list<Account> listAccounts = new list<Account>();
	static list<Opportunity> listOpps = new list<Opportunity>();
	static Id acctRecordTypeId = AdPoint_Settings.AccRecordTypeId; 
	static Id canvasStageFunctionalityRecordTypeId = AdPoint_Settings.OppRecordTypeId;
	
	/**
	*	The purpose of this method is to create custom settings.
	*/
	static void createCustomSettings(){
		AdPoint_Configuration__c conf = new AdPoint_Configuration__c(
			Name = 'AdpointConfiguration',
			Service_Base_URL__c  = 'http://www.example.com',
			Full_UI_URL__c  = 'http://www.example.com',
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
	
	static void CreateTestData() {
		
		/*Create Custom Settings*/
        createCustomSettings();
        
        /*Create Account*/
        for(Integer i=0;i<numOfAcct;i++){
        	Account objAcct = new Account(Non_Profit_Making__c = true);
        		objAcct.Name = 'Account'+string.ValueOf(i);
        		objAcct.RecordTypeId = acctRecordTypeId; 
        		objAcct.Validated_Account__c = true; 
        		objAcct.Adpoint_Id__c = 'AdPoint ID' + string.ValueOf(i); 
        	listAccounts.add(objAcct);
        		
        }
        insert listAccounts;
        
        /*Create Opportunity*/
        for(Integer i=0;i<numOfOpp;i++){
        	Opportunity objOpp = new Opportunity();
        		objOpp.Name = 'Opp'+string.ValueOf(i);
        		objOpp.RecordTypeId = canvasStageFunctionalityRecordTypeId; 
        		objOpp.CloseDate = system.today().addDays(10);
        		objOpp.StageName='Quote Sent';
        		objOpp.Probability = Integer.valueOf('100');
        		objOpp.Amount = Decimal.ValueOf('38040.00');
        		objOpp.AdPoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        		objOpp.AccountId = listAccounts[0].id;
        		//objOpp.PO_Reference__c = '213';
        		objOpp.Adpoint_Sync_Due__c = true;
        		//objOpp.Pricebook2Id = Test.getStandardPricebookId();
        		objOpp.Type = 'PC';
        	listOpps.add(objOpp);
        		
        }
     	insert listOpps;
	}

	public class SingleRequestMock implements HttpCalloutMock {
		protected Integer code;
		protected String status;
		protected String bodyAsString;
		protected Blob bodyAsBlob;
		protected Map<String, String> responseHeaders;

		public SingleRequestMock(Integer code, String status, String body,
                                         Map<String, String> responseHeaders) {
			this.code = code;
			this.status = status;
			this.bodyAsString = body;
			this.bodyAsBlob = null;
			this.responseHeaders = responseHeaders;
		}

		public SingleRequestMock(Integer code, String status, Blob body,
                                         Map<String, String> responseHeaders) {
			this.code = code;
			this.status = status;
			this.bodyAsBlob = body;
			this.bodyAsString = null;
			this.responseHeaders = responseHeaders;
		}

	    public HTTPResponse respond(HTTPRequest req) {
	        HttpResponse resp = new HttpResponse();
			resp.setStatusCode(code);
			resp.setStatus(status);
			if (bodyAsBlob != null) {
				resp.setBodyAsBlob(bodyAsBlob);
			} else {
				resp.setBody(bodyAsString);
			}

			if (responseHeaders != null) {
			     for (String key : responseHeaders.keySet()) {
				resp.setHeader(key, responseHeaders.get(key));
			     }
			}
			return resp;
	    }
	}//CreateTestData
	
	/**
    * This test method contains tests for validating the behavior of AdPoint_OpportunityAddress.cls class.
    * Scenario: Test function of the constructor of VF AdPoint_OpportunityAddress.page without Opportunity Id.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitWithoutOpportunityId() {
        String unitTestName = 'testNegativeInitWithoutOpportunityId';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.AdPoint_OpportunityAddress;
        Test.setCurrentPage(pageRef);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            AdPoint_OpportunityAddress controller = new AdPoint_OpportunityAddress();
            
            Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Opportunity ID parameter is missing.')){
					getMessage1 = true;
				} 
			}
			
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
		system.assert(getMessage1, 'Actual messages:'+ ApexPages.getMessages());
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeInitWithoutOpportunityId

	/**
    * This test method contains tests for validating the behavior of AdPoint_OpportunityAddress.cls class.
    * Scenario: Test function of the constructor of VF AdPoint_OpportunityAddress.page without AdPoint Account Id.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitWithoutAdPointAccID() {
        String unitTestName = 'testNegativeInitWithoutAdPointAccID';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.AdPoint_OpportunityAddress;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('oppId',listOpps[0].id);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            AdPoint_OpportunityAddress controller = new AdPoint_OpportunityAddress();
            
            Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('AccountAdpoint ID is missing.')){
					getMessage1 = true;
				} 
			}
			
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
		system.assert(getMessage1, 'Actual messages:'+ ApexPages.getMessages());
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeInitWithoutAdPointAccID
    
    /**
    * This test method contains tests for validating the behavior of AdPoint_OpportunityAddress.cls class.
    * Scenario: Test function of the constructor of VF AdPoint_OpportunityAddress.page without Web service.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInit(){
        String unitTestName = 'testPositiveInit';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.AdPoint_OpportunityAddress;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('oppId',listOpps[0].id);
        ApexPages.currentPage().getParameters().put('AdPointAccID',listAccounts[0].Adpoint_Id__c);
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            AdPoint_OpportunityAddress controller = new AdPoint_OpportunityAddress();
        	Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Problem connecting to AdPoint WebAPI. Please contact your SalesForce administrator.')){
					getMessage1 = true;
				} 
			}
			
			controller.Back();
			
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
		system.assert(getMessage1, 'Actual messages:'+ ApexPages.getMessages());
        	
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testPositiveInit
    
    /**
    * This test method contains tests for validating the behavior of AdPoint_OpportunityAddress.cls class.
    * Scenario: Call WebService and fill up list with AdPoint Address.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create Json.
    * 2. Call Webservice.
    * 3. Load VF page.
    * Expectations: Is expected that list with AdPoint Address is filled up and fields AdPoint_Invoicing_Address__c, AdPoint_Invoicing_Address_ID__c on Opportunity are filled up.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInitWithWebService(){
        String unitTestName = 'testPositiveInitWithWebService';

        // CREATE TEST DATA
        createTestData();

		JSONGenerator genNewAdPointAddress = JSON.createGenerator(true);
        genNewAdPointAddress.writeStartObject();
     	genNewAdPointAddress.writeStringField('AddressID', 'AddressID test');
        genNewAdPointAddress.writeStringField('City', 'City test');
        genNewAdPointAddress.writeStringField('Country', 'Country test');
        genNewAdPointAddress.writeStringField('CustomerID', 'CustomerID test');
        genNewAdPointAddress.writeStringField('Fax', 'Fax test');
        genNewAdPointAddress.writeBooleanField('IsInvoicingAddress', true);
        genNewAdPointAddress.writeBooleanField('IsMailAddress', true);
        genNewAdPointAddress.writeBooleanField('IsVisitingAddress', true);
        genNewAdPointAddress.writeStringField('Mail', 'Mail test');
        genNewAdPointAddress.writeStringField('Name', 'Name test');
        genNewAdPointAddress.writeStringField('Phone', 'Phone test');
        genNewAdPointAddress.writeStringField('State', 'State test');
        genNewAdPointAddress.writeStringField('Street', 'Street test');
        genNewAdPointAddress.writeStringField('Street2', 'Street2 test');
        genNewAdPointAddress.writeStringField('Street3', 'Street3 test');
        genNewAdPointAddress.writeStringField('Street4', 'Street4 test');
        genNewAdPointAddress.writeStringField('ZIP', 'ZIP test');
        genNewAdPointAddress.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.AdPoint_OpportunityAddress;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('oppId',listOpps[0].id);
        ApexPages.currentPage().getParameters().put('AdPointAccID',listAccounts[0].Adpoint_Id__c);
        
        SingleRequestMock fakeResponse = new SingleRequestMock (AdPoint_OpportunityAddress.responseStatusCodeSuccess, 'Complete', '['+genNewAdPointAddress.getAsString()+']', null);
		Test.setMock(HttpCalloutMock.class, fakeResponse);
		
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            
			//Initialize controller
			AdPoint_OpportunityAddress controller = new AdPoint_OpportunityAddress();
			system.debug(loggingLevel.ERROR,controller.lstAdPointAddress);
			controller.SelectedAddressId = 'AddressID test';
			controller.SelectAddress();
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        for(AdPoint_OpportunityAddress.AdPointAddress objAdPointAddress :controller.lstAdPointAddress){
        	system.assertEquals('AddressID test', objAdPointAddress.AddressID, 'Invalid value for AddressID of AdPoint Address.');
        	system.assertEquals('City test', objAdPointAddress.City, 'Invalid value for City of AdPoint Address.');
        	system.assertEquals('Street3 test', objAdPointAddress.Street3, 'Invalid value for Country of AdPoint Address.');
        	
        }
		list<Opportunity> lstOpportunityToAssert = [SELECT AdPoint_Invoicing_Address_ID__c, AdPoint_Invoicing_Address__c From Opportunity where Id  =:listOpps[0].Id];
		system.debug(LoggingLevel.ERROR, lstOpportunityToAssert);
		system.assertEquals('AddressID test', lstOpportunityToAssert[0].AdPoint_Invoicing_Address_ID__c, 'Invalid value for AdPoint Invoicing Address ID of Opportunity.');
		system.assert(lstOpportunityToAssert[0].AdPoint_Invoicing_Address__c.contains('Name test'), 'Invalid value for AdPoint Invoicing Address of Opportunity.');
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testPositiveInitWithWebService

    /**
    * This test method contains tests for validating the behavior of AdPoint_OpportunityAddress.cls class.
    * Scenario: Call WebService without JSON.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Call Webservice.
    * 2. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitWithoutJson(){
        String unitTestName = 'testNegativeInitWithoutJson';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.AdPoint_OpportunityAddress;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('oppId',listOpps[0].id);
        ApexPages.currentPage().getParameters().put('AdPointAccID',listAccounts[0].Adpoint_Id__c);
        
        SingleRequestMock fakeResponse = new SingleRequestMock (AdPoint_OpportunityAddress.responseStatusCodeSuccess, 'Complete', 'Test', null);
		Test.setMock(HttpCalloutMock.class, fakeResponse);
		
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            
			//Initialize controller
			AdPoint_OpportunityAddress controller = new AdPoint_OpportunityAddress();
			Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Problem with deserialize JSON response. Please contact your SalesForce administrator.')){
					getMessage1 = true;
				} 
			}
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assert(getMessage1, 'Actual messages:'+ ApexPages.getMessages());
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testNegativeInitWithoutJson
	
}