/** 
 * This class contains unit tests for validating the behavior of Apex controller class AdPoint_ContractPricingRulesEdit.cls of page AdPoint_ContractPricingRulesEdit.page.
 * @autor Miloslav Feriancik (ccanalyst@cassacloud.com)
 * Created: August 11, 2017
 */
@isTest(seeAllData = false)
private class AdPoint_ContractPricingRulesEdit_Test {
	
	static boolean insertContract = true;
	static integer numOfAcct = 1;
	static integer numOfOpp = 1;
	static integer numOfContact = 1;
	static integer numOfContract = 1;
	static list<Account> listAccounts = new list<Account>();
	static list<Opportunity> listOpps = new list<Opportunity>();
	static list<Contact> listContacts = new list<Contact>();
	static list<Contract> listContracts = new list<Contract>();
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
        	listAccounts.add(objAcct);
        		
        }
        insert listAccounts;
        
        /*Create Contact*/
        for(Integer i=0;i<numOfContact;i++){
        	Contact objContact = new Contact();
        		objContact.LastName = 'Contact'+string.ValueOf(i);
        		objContact.AccountID = listAccounts[0].id; 
        		objContact.AdPoint_Id__c = Adpoint_Test_Helper.getUniqueId();
				objContact.Adpoint_Sync_Due__c = true;				 			
        	listContacts.add(objContact);
        		
        }
        insert listContacts;
        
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
        		objOpp.Enterprise_Contact_Quote__c = listContacts[0].id;
        	listOpps.add(objOpp);
        		
        }
     	insert listOpps;
     	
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
        if (insertContract) {
        	insert listContracts;
        }
        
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
	}
	
	/**
    * This test method contains tests for validating the behavior of AdPoint_ContractPricingRulesEdit.cls class.
    * Scenario: Test function of the constructor of VF AdPoint_ContractPricingRulesEdit.page without Account Id.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitWithoutAccount() {
        String unitTestName = 'testNegativeInitWithoutAccount';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.AdPoint_ContractPricingRulesEdit;
        Test.setCurrentPage(pageRef);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            AdPoint_ContractPricingRulesEdit controller = new AdPoint_ContractPricingRulesEdit();
            
            Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Account ID parameter is missing.')){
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
    }//testNegativeInitWithoutAccount
    /**
    * This test method contains tests for validating the behavior of AdPoint_ContractPricingRulesEdit.cls class.
    * Scenario: Test function of the constructor of VF AdPoint_ContractPricingRulesEdit.page without Contract Id.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitWithoutContract() {
        String unitTestName = 'testNegativeInitWithoutContract';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.AdPoint_ContractPricingRulesEdit;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            AdPoint_ContractPricingRulesEdit controller = new AdPoint_ContractPricingRulesEdit();
            
            Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Contract ID is missing.')){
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
    }//testNegativeInitWithoutContract
    
    
	/**
    * This test method contains tests for validating the behavior of AdPoint_ContractPricingRulesEdit.cls class.
    * Scenario: Test function of the constructor of VF Adpoint_ContractPricingRules.page.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Is expected that Page Title equals to 'New Contract Pricing Rule'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInit(){
        String unitTestName = 'testPositiveInit';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.AdPoint_ContractPricingRulesEdit;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            AdPoint_ContractPricingRulesEdit controller = new AdPoint_ContractPricingRulesEdit();
        	Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Problem with JSON request. Please contact your SalesForce administrator.')){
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
    }//end testPositiveInit

	/**
    * This test method contains tests for validating the behavior of AdPoint_ContractPricingRulesEdit.cls class.
    * Scenario: Call WebService and fill up list with Contract Pricing Rules.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Create Json.
    * 2. Call Webservice.
    * 3. Load VF page.
    * Expectations: Is expected that list with Contract Pricing Rules is filled up.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInitWithWebService(){
        String unitTestName = 'testPositiveInitWithWebService';

        // CREATE TEST DATA
        createTestData();

		JSONGenerator genNewContractPricingRule = JSON.createGenerator(true);
        genNewContractPricingRule.writeStartObject();
     	genNewContractPricingRule.writeStringField('Active', 'Active test');
        genNewContractPricingRule.writeStringField('Description', 'Description test');
        genNewContractPricingRule.writeDateField('EntryDateFrom', system.today());
        genNewContractPricingRule.writeDateField('EntryDateTo', system.today());
        genNewContractPricingRule.writeStringField('Name', 'Name test');
        genNewContractPricingRule.writeStringField('Priority', 'Priority test');
        genNewContractPricingRule.writeDateField('PublDateFrom', system.today());
        genNewContractPricingRule.writeDateField('PublDateTo', system.today().addDays(10));
        genNewContractPricingRule.writeStringField('RuleSetID', 'RuleSetID test');
        genNewContractPricingRule.writeStringField('SubcontractNumber', 'SubcontractNumber test');
        genNewContractPricingRule.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.AdPoint_ContractPricingRulesEdit;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        
        SingleRequestMock fakeResponse = new SingleRequestMock (AdPoint_ContractPricingRulesEdit.responseStatusCodeSuccess, 'Complete', '['+genNewContractPricingRule.getAsString()+']', null);
		Test.setMock(HttpCalloutMock.class, fakeResponse);
		
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            
			//Initialize controller
			AdPoint_ContractPricingRulesEdit controller = new AdPoint_ContractPricingRulesEdit();
			system.debug(loggingLevel.ERROR,controller.lstContractPricingRules);
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        for(AdPoint_ContractPricingRulesEdit.AdPointContractPricingRule objContractPricingRule :controller.lstContractPricingRules){
        	system.assertEquals('Active test', objContractPricingRule.Active, 'Invalid value for Active of Contract Pricing Rules.');
        	system.assertEquals('Description test', objContractPricingRule.Description, 'Invalid value for Description of Contract Pricing Rules.');
        	system.assertEquals(system.today(), objContractPricingRule.EntryDateFrom, 'Invalid value for EntryDateFrom of Contract Pricing Rules.');
        	system.assertEquals(system.today(), objContractPricingRule.EntryDateTo, 'Invalid value for EntryDateTo of Contract Pricing Rules.');
        	system.assertEquals('Name test', objContractPricingRule.Name, 'Invalid value for Name of Contract Pricing Rules.');
        	system.assertEquals('Priority test', objContractPricingRule.Priority, 'Invalid value for Priority of Contract Pricing Rules.');
        	system.assertEquals(system.today(), objContractPricingRule.PublDateFrom, 'Invalid value for PublDateFrom of Contract Pricing Rules.');
        	system.assertEquals(system.today().addDays(10), objContractPricingRule.PublDateTo, 'Invalid value for PublDateTo of Contract Pricing Rules.');
        	system.assertEquals('RuleSetID test', objContractPricingRule.RuleSetID, 'Invalid value for RuleSetID of Contract Pricing Rules.');
        	system.assertEquals('SubcontractNumber test', objContractPricingRule.SubcontractNumber, 'Invalid value for SubcontractNumber of Contract Pricing Rules.');
        	
        }
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testPositiveInitWithWebService
    
	/**
    * This test method contains tests for validating the behavior of AdPoint_ContractPricingRulesEdit.cls class.
    * Scenario: Call WebService and fill up list with Contract Pricing Rules without Json.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Call Webservice.
    * 2. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitWebServiceWithoutJson(){
        String unitTestName = 'testNegativeInitWebServiceWithoutJson';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.AdPoint_ContractPricingRulesEdit;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        
        SingleRequestMock fakeResponse = new SingleRequestMock (AdPoint_ContractPricingRulesEdit.responseStatusCodeSuccess, 'Complete', 'test', null);
		Test.setMock(HttpCalloutMock.class, fakeResponse);
		
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            
			//Initialize controller
			AdPoint_ContractPricingRulesEdit controller = new AdPoint_ContractPricingRulesEdit();
			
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
    }//end testNegativeInitWebServiceWithoutJson
}