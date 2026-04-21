/**
* This class contains unit tests for validating the behavior of
* ‘Adpoint_Contracts.cls’.
* @autor Alzbeta Sarnikova
* Created: 2017-Apr-20
*/
@isTest(seeAllData = false)
private class Adpoint_Contracts_Test {
	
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
 		insert new List<AdPoint_Field_Mapping__c>{
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contract__c',       
                AdPoint_Stage_Object_Field__c = 'Contract_Name__c',
                SalesForce_Object__c = 'Contract',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contract__c',       
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Contract',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Inbound'
            )
         };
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
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page without Account Id.
    * Expectations: Error message will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInit() {
        String unitTestName = 'testNegativeInit';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            
            Boolean getMessage = false;
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains(Label.Account_Id_Missing)){
					getMessage = true;
				}
			}
			
			system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
			
			//ApexPages.currentPage().getParameters().put('accid',listOpps[0].id);
			//Adpoint_Contracts controller2 = new Adpoint_Contracts();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
		
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeInit
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page without Opportunity Id.
    * Expectations: Error message will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeInitOppId() {
        String unitTestName = 'testNegativeInitOppId';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listOpps[0].Id);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS    
        Boolean getMessage = false;
		for(ApexPages.Message mess : ApexPages.getMessages()){
			if(mess.getSummary().contains(Label.AdPoint_Account_do_not_exist)){
				getMessage = true;
			}
		}
			
		system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
		
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeInitOppId
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id without Adpoint Id.
    * Expectations: Message will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInitAccount() {
        String unitTestName = 'testPositiveInitAccount';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assertEquals(Label.Acc_need_to_be_synchronised,controller.syncMessage,'Different message was expected.');
		system.assertEquals('ShowSync',controller.displayMode,'Different display mode was expected.');
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveInitAccount
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id.
    * Expectations: Adpoint Canvas will be shown, Page Title will be 'Edit Contract'.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveInitContract() {
        String unitTestName = 'testPositiveInitContract';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.assertEquals('Edit Contract',controller.PageTitle,'Different Page Title was expected.');
		system.assertEquals('ShowCanvas',controller.displayMode,'Different display mode was expected.');
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveInitContract
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Call getCanvasParams() method.
    * Expectations: Params will not have size of 0.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveGetCanvasParams() {
        String unitTestName = 'testPositiveGetCanvasParams';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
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
    }//testPositiveGetCanvasParams
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page without Account Id or Contract Id. Call getCanvasParams() method.
    * Expectations: Params will have size of 0.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeGetCanvasParams() {
        String unitTestName = 'testNegativeGetCanvasParams';
        
        //CREATE TEST DATA
        createTestData();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            String paramsToAssert = controller.getCanvasParams();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
		system.assertEquals(null,paramsToAssert,'Different Canvas Params were expected.');
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeGetCanvasParams
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Call getisSync() method.
    * Expectations: Account is synced.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveGetIsSync() {
        String unitTestName = 'testPositiveGetIsSync';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            Boolean isSyncToAssert = controller.getisSync();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        system.debug(loggingLevel.ERROR, isSyncToAssert);
        system.assertEquals(true,isSyncToAssert,'Account is not synced.');
		
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveGetIsSync
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Update Contract in Adpoint. Save.
    * Expectations: Adpoint Stage Contract will be created and Contract will be updated according to field mapping.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveUpsertContract() {
        String unitTestName = 'testPositiveUpsertContract';
        
        //CREATE TEST DATA
        createFieldMapping();
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        JSONGenerator genNewContract = JSON.createGenerator(true);
        genNewContract.writeStartObject();
        genNewContract.writeStringField('RefNo', '123');
        genNewContract.writeStringField('ContactName', 'Contract Name');
        //genNewContract.writeStringField('contractname', 'Contract Name');
        genNewContract.writeStringField('ContractID', listContracts[0].AdPoint_Id__c);
        genNewContract.writeStringField('MediaAgencyID', listAccounts[0].AdPoint_Id__c);
        genNewContract.writeStringField('InvoiceTo', '2546');
        genNewContract.writeStringField('ContactID', listContacts[0].AdPoint_Id__c);
        //genNewContract.writeDateField('startdate', system.today());
        //genNewContract.writeDateField('enddate', system.today().addDays(10));
        genNewContract.writeDateField('PeriodFrom', system.today());
        genNewContract.writeDateField('PeriodTo', system.today().addDays(10));
        genNewContract.writeStringField('StatusName', 'New');
        genNewContract.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            //controller.upsertContractNewContracts = '['+genNewContract.getAsString()+']';
            controller.upsertContractNewContracts = genNewContract.getAsString();
            system.debug(loggingLevel.ERROR,controller.upsertContractNewContracts);
            controller.upsertContractResult = 'OK';
            controller.upsertContract();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        Boolean getMessage = false;
		for(ApexPages.Message mess : ApexPages.getMessages()){
			if(mess.getSummary().contains(Label.Your_Changes_Were_Saved)){
				getMessage = true;
			}
		}
			
		system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
		
		List<AdPoint_Stage_Contract__c> lstAdpointStageContractsToAssert = [SELECT Id,Ref_No__c,SF_Account_Id__c,Adpoint_Id__c,Contract_Name__c,Agency__c,Invoice_to__c,Contact__c,Start_Date__c,End_date__c,Status__c,AccId__c FROM AdPoint_Stage_Contract__c WHERE Adpoint_Id__c = :listContracts[0].AdPoint_Id__c ORDER BY Id];
		system.assertNotEquals(0,lstAdpointStageContractsToAssert.size(),'List of Stage Contracts is empty.');
		system.assertEquals('123',lstAdpointStageContractsToAssert[0].Ref_No__c,'Different Contract Name was expected.');
        system.assertEquals('Contract Name',lstAdpointStageContractsToAssert[0].Contract_Name__c,'Different Contract Name was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Adpoint_Id__c,'Different Contract Adpoint ID was expected.');
        system.assertEquals(listAccounts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Agency__c,'Different Contract Name was expected.');
        system.assertEquals('2546',lstAdpointStageContractsToAssert[0].Invoice_to__c,'Different Invoice To was expected.');
        system.assertEquals(listContacts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Contact__c,'Different Contact was expected.');
        system.assertEquals(system.today(),lstAdpointStageContractsToAssert[0].Start_Date__c,'Different Start Date was expected.');
        system.assertEquals(system.today().addDays(10),lstAdpointStageContractsToAssert[0].End_date__c,'Different End Date was expected.');
        system.assertEquals('New',lstAdpointStageContractsToAssert[0].Status__c,'Different Status was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].AccId__c,'Different Account ID was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
        
        
        List<Contract> lstContractsToAssert = [SELECT Id,AdPoint_Id__c,Name FROM Contract WHERE Id IN :listContracts];
        system.assertEquals(1,lstContractsToAssert.size(),'Different number of Contracts was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstContractsToAssert[0].AdPoint_Id__c,'Different Adpoint ID was expected.');
        system.assertEquals('Contract Name',lstContractsToAssert[0].Name,'Different Contract Name was expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveUpsertContract

    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls and AdPoint_Stage_Contract_Trigger.trigger.
    * This test method was created for code coverage in AdPoint_Stage_Contract_Trigger.trigger.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Update Contract in Adpoint. Save.
    * Expectations: Adpoint Stage Contract will throw exception.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegaviteUpsertStageContract() {
        String unitTestName = 'testNegaviteUpsertStageContract';
        
        //CREATE TEST DATA
                
        createFieldMapping();
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        JSONGenerator genNewContract = JSON.createGenerator(true);
        genNewContract.writeStartObject();
        genNewContract.writeStringField('RefNo', '123');
        genNewContract.writeStringField('ContactName', '##CCTest##_UpsertException');
        //genNewContract.writeStringField('contractname', 'Contract Name');
        genNewContract.writeStringField('ContractID', listContracts[0].AdPoint_Id__c);
        genNewContract.writeStringField('MediaAgencyID', listAccounts[0].AdPoint_Id__c);
        genNewContract.writeStringField('InvoiceTo', '2546');
        genNewContract.writeStringField('ContactID', listContacts[0].AdPoint_Id__c);
        //genNewContract.writeDateField('startdate', system.today());
        //genNewContract.writeDateField('enddate', system.today().addDays(10));
        genNewContract.writeDateField('PeriodFrom', system.today());
        genNewContract.writeDateField('PeriodTo', system.today().addDays(10));
        genNewContract.writeStringField('StatusName', 'New');
        genNewContract.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            //controller.upsertContractNewContracts = '['+genNewContract.getAsString()+']';
            controller.upsertContractNewContracts = genNewContract.getAsString();
            system.debug(loggingLevel.ERROR,controller.upsertContractNewContracts);
            controller.upsertContractResult = 'OK';
            controller.upsertContract();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        Boolean getMessage = false;
        for(ApexPages.Message mess : ApexPages.getMessages()){
            if(mess.getSummary().contains(Label.Your_Changes_Were_Saved)){
                getMessage = true;
            }
        }
            
        system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
        
        List<AdPoint_Stage_Contract__c> lstAdpointStageContractsToAssert = [SELECT Id,Ref_No__c,SF_Account_Id__c,Adpoint_Id__c,Contract_Name__c,Agency__c,Invoice_to__c,Contact__c,Start_Date__c,End_date__c,Status__c,AccId__c FROM AdPoint_Stage_Contract__c WHERE Adpoint_Id__c = :listContracts[0].AdPoint_Id__c ORDER BY Id];
        system.assertNotEquals(0,lstAdpointStageContractsToAssert.size(),'List of Stage Contracts is empty.');
        system.assertEquals('123',lstAdpointStageContractsToAssert[0].Ref_No__c,'Different Contract Name was expected.');
        system.assertEquals('##CCTest##_UpsertException',lstAdpointStageContractsToAssert[0].Contract_Name__c,'Different Contract Name was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Adpoint_Id__c,'Different Contract Adpoint ID was expected.');
        system.assertEquals(listAccounts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Agency__c,'Different Contract Name was expected.');
        system.assertEquals('2546',lstAdpointStageContractsToAssert[0].Invoice_to__c,'Different Invoice To was expected.');
        system.assertEquals(listContacts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Contact__c,'Different Contact was expected.');
        system.assertEquals(system.today(),lstAdpointStageContractsToAssert[0].Start_Date__c,'Different Start Date was expected.');
        system.assertEquals(system.today().addDays(10),lstAdpointStageContractsToAssert[0].End_date__c,'Different End Date was expected.');
        system.assertEquals('New',lstAdpointStageContractsToAssert[0].Status__c,'Different Status was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].AccId__c,'Different Account ID was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
        
        
        List<Contract> lstContractsToAssert = [SELECT Id,AdPoint_Id__c,Name FROM Contract WHERE Id IN :listContracts];
        system.assertEquals(1,lstContractsToAssert.size(),'Different number of Contracts was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstContractsToAssert[0].AdPoint_Id__c,'Different Adpoint ID was expected.');
        //system.assertEquals('##CCTest##_FMException',lstContractsToAssert[0].Name,'Different Contract Name was expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegaviteUpsertStageContract

     /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls and AdPoint_Stage_Contract_Trigger.trigger.
    * This test method was created for code coverage in AdPoint_Stage_Contract_Trigger.trigger.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Update Contract in Adpoint. Save.
    * Expectations: Adpoint Stage Contract will throw exception.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */

    static testMethod void testNegativeStageContractInvalidField() {
        String unitTestName = 'testNegativeStageContractInvalidField';
        
        //CREATE TEST DATA
                
        createFieldMapping();
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        JSONGenerator genNewContract = JSON.createGenerator(true);
        genNewContract.writeStartObject();
        genNewContract.writeStringField('RefNo', '123');
        genNewContract.writeStringField('ContactName', '##CCTest##_FMException');
        //genNewContract.writeStringField('contractname', 'Contract Name');
        genNewContract.writeStringField('ContractID', listContracts[0].AdPoint_Id__c);
        genNewContract.writeStringField('MediaAgencyID', listAccounts[0].AdPoint_Id__c);
        genNewContract.writeStringField('InvoiceTo', '2546');
        genNewContract.writeStringField('ContactID', listContacts[0].AdPoint_Id__c);
        //genNewContract.writeDateField('startdate', system.today());
        //genNewContract.writeDateField('enddate', system.today().addDays(10));
        genNewContract.writeDateField('PeriodFrom', system.today());
        genNewContract.writeDateField('PeriodTo', system.today().addDays(10));
        genNewContract.writeStringField('StatusName', 'New');
        genNewContract.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            //controller.upsertContractNewContracts = '['+genNewContract.getAsString()+']';
            controller.upsertContractNewContracts = genNewContract.getAsString();
            system.debug(loggingLevel.ERROR,controller.upsertContractNewContracts);
            controller.upsertContractResult = 'OK';
            controller.upsertContract();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        Boolean getMessage = false;
        for(ApexPages.Message mess : ApexPages.getMessages()){
            if(mess.getSummary().contains(Label.Your_Changes_Were_Saved)){
                getMessage = true;
            }
        }
            
        system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
        
        List<AdPoint_Stage_Contract__c> lstAdpointStageContractsToAssert = [SELECT Id,Ref_No__c,SF_Account_Id__c,Adpoint_Id__c,Contract_Name__c,Agency__c,Invoice_to__c,Contact__c,Start_Date__c,End_date__c,Status__c,AccId__c FROM AdPoint_Stage_Contract__c WHERE Adpoint_Id__c = :listContracts[0].AdPoint_Id__c ORDER BY Id];
        system.assertNotEquals(0,lstAdpointStageContractsToAssert.size(),'List of Stage Contracts is empty.');
        system.assertEquals('123',lstAdpointStageContractsToAssert[0].Ref_No__c,'Different Contract Name was expected.');
        system.assertEquals('##CCTest##_FMException',lstAdpointStageContractsToAssert[0].Contract_Name__c,'Different Contract Name was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Adpoint_Id__c,'Different Contract Adpoint ID was expected.');
        system.assertEquals(listAccounts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Agency__c,'Different Contract Name was expected.');
        system.assertEquals('2546',lstAdpointStageContractsToAssert[0].Invoice_to__c,'Different Invoice To was expected.');
        system.assertEquals(listContacts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Contact__c,'Different Contact was expected.');
        system.assertEquals(system.today(),lstAdpointStageContractsToAssert[0].Start_Date__c,'Different Start Date was expected.');
        system.assertEquals(system.today().addDays(10),lstAdpointStageContractsToAssert[0].End_date__c,'Different End Date was expected.');
        system.assertEquals('New',lstAdpointStageContractsToAssert[0].Status__c,'Different Status was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].AccId__c,'Different Account ID was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
        
        
        List<Contract> lstContractsToAssert = [SELECT Id,AdPoint_Id__c,Name FROM Contract WHERE Id IN :listContracts];
        system.assertEquals(1,lstContractsToAssert.size(),'Different number of Contracts was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstContractsToAssert[0].AdPoint_Id__c,'Different Adpoint ID was expected.');
        //system.assertEquals('##CCTest##_FMException',lstContractsToAssert[0].Name,'Different Contract Name was expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeStageContractInvalidField

    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Update Contract in Adpoint - invalid JSON.
    * Expectations: Error message will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeUpsertContract() {
        String unitTestName = 'testNegativeUpsertContract';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        JSONGenerator genNewContract = JSON.createGenerator(true);
        genNewContract.writeStartObject();
        genNewContract.writeStringField('RefNo', '123');
        genNewContract.writeStringField('ContactName', 'Contract Name');
        //genNewContract.writeStringField('contractname', 'Contract Name');
        genNewContract.writeStringField('ContractID', listContracts[0].AdPoint_Id__c);
        genNewContract.writeStringField('MediaAgencyID', listAccounts[0].AdPoint_Id__c);
        genNewContract.writeStringField('InvoiceTo', '2546');
        genNewContract.writeStringField('ContactID', listContacts[0].AdPoint_Id__c);
        //genNewContract.writeDateField('startdate', system.today());
        //genNewContract.writeDateField('enddate', system.today().addDays(10));
        genNewContract.writeDateField('PeriodFrom', system.today());
        genNewContract.writeDateField('PeriodTo', system.today().addDays(10));
        genNewContract.writeStringField('StatusName', 'New');
        genNewContract.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            controller.upsertContractNewContracts = '['+ genNewContract.getAsString() + ']';
            system.debug(loggingLevel.ERROR,controller.upsertContractNewContracts);
            controller.upsertContract();
            
            Boolean getMessage = false;
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains(Label.Err_From_Adpoint)){
					getMessage = true;
				}
			}
			
			system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
			system.debug(loggingLevel.ERROR, controller.adminErrorMessage);
			
            controller.upsertContractResult = 'OK';
            controller.upsertContract();
            getMessage = false;
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains(Label.Problem_With_Adpoint)){
					getMessage = true;
				}
			}
			
			system.debug(loggingLevel.ERROR, controller.adminErrorMessage);
			system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
			
			controller.upsertContractNewContracts = null;
			controller.upsertContract();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        
	
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeUpsertContract
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Update Contract in Adpoint - empty string.
    * Expectations: Error message will be thrown.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testNegativeUpsertContractNegativeProcessStageObject() {
        String unitTestName = 'testNegativeUpsertContractNegativeProcessStageObject';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        JSONGenerator genNewContract = JSON.createGenerator(true);
        genNewContract.writeStartObject();
        genNewContract.writeStringField('contractname', 'Contract Name');
        genNewContract.writeStringField('contractid', listContracts[0].AdPoint_Id__c);
        genNewContract.writeStringField('agency', listAccounts[0].AdPoint_Id__c);
        genNewContract.writeStringField('invoiceto', '2546');
        genNewContract.writeStringField('contact', listContacts[0].AdPoint_Id__c);
        genNewContract.writeDateField('startdate', system.today().addDays(20));
        genNewContract.writeDateField('enddate', system.today().addDays(10));
        genNewContract.writeStringField('status', 'New');
        genNewContract.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            controller.upsertContractNewContracts = '';//'['+genNewContract.getAsString()+']';
            system.debug(loggingLevel.ERROR,controller.upsertContractNewContracts);
            controller.upsertContractResult = 'OK';
            controller.upsertContract();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        Boolean getMessage = false;
		for(ApexPages.Message mess : ApexPages.getMessages()){
			if(mess.getSummary().contains(Label.Problem_With_Err)){
				getMessage = true;
			}
		}
			
		//system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testNegativeUpsertContractNegativeProcessStageObject
    
    /**
    * The purpose of this test method is to cover specific pieces of code in Adpoint_Contracts.cls.
    */
    static testMethod void testCodeCoverage() {
        String unitTestName = 'testCodeCoverage';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        //ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            controller.messageAboutcontactAdmin();
            Boolean getMessage = false;
			for(ApexPages.Message mess : ApexPages.getMessages()){
				if(mess.getSummary().contains(Label.Admin_Informed_About_Err)){
					getMessage = true;
				}
			}
			system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
           
           controller.doNothing();
           controller.getCanvasParams();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testCodeCoverage
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Call getRetryURL() method.
    * Expectations: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveGetRetryURL() {
        String unitTestName = 'testPositiveGetRetryURL';
        
        //CREATE TEST DATA
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            controller.getRetryURL();
            
            //code coverage
            ApexPages.currentPage().getParameters().put('ContractID',null);
            Adpoint_Contracts controller2 = new Adpoint_Contracts();
            controller2.upsertContractNewContracts = 'json';
            controller2.getRetryURL();
            
           

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        
		
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveGetRetryURL
    
    /**
    * This test method contains tests for validating the behavior of Adpoint_Contracts.cls.
    * Scenario: 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Load VF page with Account Id with Adpoint Id and Contract Id. Update Contract in Adpoint. Save.
    * Expectations: Adpoint Stage Contract will be created and Contract will be updated according to field mapping.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveNewContract() {
        String unitTestName = 'testPositiveNewContract';
        
        //CREATE TEST DATA
        insertContract = false;
        createFieldMapping();
        createTestData();
        listAccounts[0].Adpoint_Id__c = Adpoint_Test_Helper.getUniqueId();
        update listAccounts;
        
        JSONGenerator genNewContract = JSON.createGenerator(true);
        genNewContract.writeStartObject();
        genNewContract.writeStringField('RefNo', '123');
        genNewContract.writeStringField('ContactName', 'Contract Name');
        //genNewContract.writeStringField('contractname', 'Contract Name');
        genNewContract.writeStringField('ContractID', listContracts[0].AdPoint_Id__c);
        genNewContract.writeStringField('MediaAgencyID', listAccounts[0].AdPoint_Id__c);
        genNewContract.writeStringField('InvoiceTo', '2546');
        genNewContract.writeStringField('ContactID', listContacts[0].AdPoint_Id__c);
        //genNewContract.writeDateField('startdate', system.today());
        //genNewContract.writeDateField('enddate', system.today().addDays(10));
        genNewContract.writeDateField('PeriodFrom', system.today());
        genNewContract.writeDateField('PeriodTo', system.today().addDays(10));
        genNewContract.writeStringField('StatusName', 'New');
        genNewContract.writeEndObject();
        
        //Set the currentpage
        PageReference pageRef = Page.Adpoint_Contracts;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('accid',listAccounts[0].id);
        ApexPages.currentPage().getParameters().put('ContractID',listContracts[0].AdPoint_Id__c);
                
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before start test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before start test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StartTest();
        
            //Initialize controller
            Adpoint_Contracts controller = new Adpoint_Contracts();
            //controller.upsertContractNewContracts = '['+genNewContract.getAsString()+']';
            controller.upsertContractNewContracts = genNewContract.getAsString();
            system.debug(loggingLevel.ERROR,controller.upsertContractNewContracts);
            controller.upsertContractResult = 'OK';
            controller.upsertContract();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage before stop test in ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
        system.Test.StopTest();
        
        //ASSERTS
        Boolean getMessage = false;
		for(ApexPages.Message mess : ApexPages.getMessages()){
			if(mess.getSummary().contains(Label.Your_Changes_Were_Saved)){
				getMessage = true;
			}
		}
			
		system.assert(getMessage, 'Actual messages:'+ ApexPages.getMessages());
		
		List<AdPoint_Stage_Contract__c> lstAdpointStageContractsToAssert = [SELECT Id,Ref_No__c,SF_Account_Id__c,Adpoint_Id__c,Contract_Name__c,Agency__c,Invoice_to__c,Contact__c,Start_Date__c,End_date__c,Status__c,AccId__c FROM AdPoint_Stage_Contract__c WHERE Adpoint_Id__c = :listContracts[0].AdPoint_Id__c ORDER BY Id];
		system.assertNotEquals(0,lstAdpointStageContractsToAssert.size(),'List of Stage Contracts is empty.');
		system.assertEquals('123',lstAdpointStageContractsToAssert[0].Ref_No__c,'Different Contract Name was expected.');
        system.assertEquals('Contract Name',lstAdpointStageContractsToAssert[0].Contract_Name__c,'Different Contract Name was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Adpoint_Id__c,'Different Contract Adpoint ID was expected.');
        system.assertEquals(listAccounts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Agency__c,'Different Contract Name was expected.');
        system.assertEquals('2546',lstAdpointStageContractsToAssert[0].Invoice_to__c,'Different Invoice To was expected.');
        system.assertEquals(listContacts[0].AdPoint_Id__c,lstAdpointStageContractsToAssert[0].Contact__c,'Different Contact was expected.');
        system.assertEquals(system.today(),lstAdpointStageContractsToAssert[0].Start_Date__c,'Different Start Date was expected.');
        system.assertEquals(system.today().addDays(10),lstAdpointStageContractsToAssert[0].End_date__c,'Different End Date was expected.');
        system.assertEquals('New',lstAdpointStageContractsToAssert[0].Status__c,'Different Status was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].AccId__c,'Different Account ID was expected.');
        system.assertEquals(listAccounts[0].id,lstAdpointStageContractsToAssert[0].SF_Account_Id__c,'Different SF_Account_Id__c was expected.');
        
        List<Contract> lstContractsToAssert = [SELECT Id,AdPoint_Id__c,Name,AccountID FROM Contract WHERE AdPoint_Id__c =: listContracts[0].AdPoint_Id__c];
        system.assertEquals(1,lstContractsToAssert.size(),'Different number of Contracts was expected.');
        system.assertEquals(listContracts[0].AdPoint_Id__c,lstContractsToAssert[0].AdPoint_Id__c,'Different Adpoint ID was expected.');
        system.assertEquals('Contract Name',lstContractsToAssert[0].Name,'Different Contract Name was expected.');
        system.assertEquals(lstAdpointStageContractsToAssert[0].AccId__c,lstContractsToAssert[0].AccountID,'Different Adpoint ID was expected.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + unitTestName + ' unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML Statements usage at the end of ' + unitTestName + ' unit test: ' + Limits.getDMLStatements());
    }//testPositiveNewContract
    
}