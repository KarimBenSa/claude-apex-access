/** 
 * This class contains unit tests for validating the behavior of Apex controller class Adpoint_ContractPricingRules.cls of page Adpoint_ContractPricingRules.page.
 * @autor Miloslav Feriancik (ccanalyst@cassacloud.com)
 * Created: August 11, 2017
 */
@isTest(seeAllData = false)
private class Adpoint_ContractPricingRules_Test {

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
	* Create Field Mapping 
	*/
	static void createFieldMapping(){
 		Adpoint_Test_Helper.CreateFieldMappingData();
	}// createFieldMapping()
	
	/*@testSetup*/ static void CreateTestData() {
		
		/*Create Custom Settings*/
        createCustomSettings();
        
        /*Create Account*/
        for(Integer i=0;i<numOfAcct;i++){
        	Account objAcct = new Account(Non_Profit_Making__c = true);
        		objAcct.Name = 'Account'+string.ValueOf(i);
        		objAcct.RecordTypeId = acctRecordTypeId; 
        		objAcct.Validated_Account__c = true;
                objAcct.BillingCountry = 'Slovakia';
                objAcct.BillingStreet = 'Sturova 27';
                objAcct.BillingCity = 'Kosice';
                objAcct.BillingPostalCode = '04001';
                objAcct.Phone = '+421556804111';
                objAcct.Segment__c = 'Assurance';
                objAcct.Action_Calligram__c = 'Mise à jour';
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
                objContact.Salutation = 'jasnost';
                objContact.MailingCountry = 'Slovakia';
                objContact.REF_Function_MKT__c = 'Owner';				 			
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
	
	/**
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of the constructor of VF Adpoint_ContractPricingRules.page without Account Id.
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
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            
            Boolean getMessage1 = false;
            Boolean getMessage2 = false;
            Boolean getMessage3 = false;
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
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of the constructor of VF Adpoint_ContractPricingRules.page without Contract Id.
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
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            
            Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Contract ID parameter is missing.')){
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
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of the constructor of VF Adpoint_ContractPricingRules.page without Rule set.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Error messages will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitWithoutRuleSet(){
        String unitTestName = 'testNegativeInitWithoutRuleSet';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            
            Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('Contract Price Item ID parameter is missing.')){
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
    }//end testNegativeInitWithoutRuleSet
    
	/**
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of the constructor of VF Adpoint_ContractPricingRules.page.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Is expected taht Page Title equals to 'Edit Contract Pricing Rule'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInitWithRuleSetMinus1(){
        String unitTestName = 'testPositiveInitWithRuleSetMinus1';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        ApexPages.currentPage().getParameters().put('RuleSetID','-1');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assertEquals('New Contract Pricing Rule',controller.PageTitle,'Different page title was expected.');
		system.assertEquals('ShowCanvas',controller.displayMode,'Different display mode was expected.');
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testPositiveInitWithRuleSetMinus1

	/**
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of the constructor of VF Adpoint_ContractPricingRules.page.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Is expected taht Page Title equals to 'New Contract Pricing Rule'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInitWithRuleSet1(){
        String unitTestName = 'testPositiveInitWithRuleSet1';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        ApexPages.currentPage().getParameters().put('RuleSetID','1');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            controller.AdPointResult = 'OK';
            controller.processAdPointResult();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assertEquals('Edit Contract Pricing Rule',controller.PageTitle,'Different page title was expected.');
		system.assertEquals('ShowCanvas',controller.displayMode,'Different display mode was expected.');
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testPositiveInitWithRuleSet1

	/**
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of 'Canvas'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Expectations: Params will not have size of 0
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveGetCanvasParams(){
        String unitTestName = 'testPositiveGetCanvasParams';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        ApexPages.currentPage().getParameters().put('RuleSetID','1');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            String paramsToAssert = controller.getCanvasParams();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.debug(loggingLevel.ERROR, paramsToAssert);
        system.assertNotEquals(null,paramsToAssert,'Different Canvas Params were expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testPositiveGetCanvasParams

	/**
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of 'Canvas'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Expectations: Params will not have size of 0
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeAdPointResult(){
        String unitTestName = 'testNegativeAdPointResult';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        ApexPages.currentPage().getParameters().put('RuleSetID','1');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            controller.AdPointResult = 'Test';
            controller.processAdPointResult();
            
            Boolean getMessage1 = false;
            system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains('There is error from Adpoint: <b>Test</b> Do you want to try it again, or contact administrator?')){
					getMessage1 = true;
				}
			}
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
        
        system.assert(getMessage1, 'Actual messages:'+ ApexPages.getMessages());
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testNegativeAdPointResult
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_ContractPricingRules.cls class.
    * Scenario: Test function of 'Canvas'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page.
    * Expectations: Expectations: Params will not have size of 0
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeGetCanvasParams(){
        String unitTestName = 'testNegativeGetCanvasParams';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        ApexPages.currentPage().getParameters().put('RuleSetID','1');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            controller.displayMode = null;
            String paramsToAssert = controller.getCanvasParams();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.debug(loggingLevel.ERROR, paramsToAssert);
        system.assertEquals(null,paramsToAssert,'Different Canvas Params were expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testNegativeGetCanvasParams
    
    /**
    * The purpose of this test method is to cover specific pieces of code in Adpoint_ContractPricingRules.cls.
    */
    static testMethod void testCodeCoverage() {
        String unitTestName = 'testNegativeGetCanvasParams';

        // CREATE TEST DATA
        createTestData();

        //Set the currentpage
        PageReference pageRef = Page.Adpoint_ContractPricingRules;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
        ApexPages.currentPage().getParameters().put('RuleSetID','1');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
            
            //Initialize controller
            Adpoint_ContractPricingRules controller = new Adpoint_ContractPricingRules();
            controller.displayMode = null;
            String paramsToAssert = controller.getCanvasParams();
            
            controller.ResultOperation = 'Test';
            controller.getRetryURL();
            controller.doNothing();
            controller.messageAboutcontactAdmin();
            
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.debug(loggingLevel.ERROR, paramsToAssert);
        system.assertEquals(null,paramsToAssert,'Different Canvas Params were expected.');
        system.assertEquals(false,controller.showErrorButtons,'Show buttons should equals to false.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//end testNegativeGetCanvasParams
}