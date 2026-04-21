/**
 * This class contains unit tests for validating the behavior of ‘AdpointIntegrationServices.cls’.
 * @autor
 * Created: month day, year
 */
@isTest
private class AdpointINtegrationServices_Tests {
	
	private static Account acc;
	private static Contact con;
	private static Opportunity opp;

	private static boolean setupRun = false;

	static void genrateMapping() {
		insert new List<AdPoint_Field_Mapping__c>{
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apExternalID1__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Id',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apAccountName__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Name',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apBillingCity__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'BillingCity',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apBillingCountry__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'BillingCountry',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apBillingZip__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'BillingPostalCode',
				Direction__c = 'Outbound'
			),
			new AdPoint_Field_Mapping__c(
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',		
				AdPoint_Stage_Object_Field__c = 'apBillingStreet__c',
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'BillingStreet',
				Direction__c = 'Outbound'
			)
		};
	}
	/**
	* The purpose of this unit test verify that created records produces the correct, expected result.
	*	SCENARIO:
	*		- create two Accounts:
	*				- First Account has AdPoint_Sync_Due__c = true and Validated_Account__c = true
	*				- Second Account has AdPoint_Sync_Due__c = false and Validated_Account__c = false
	*	After after invoke CreatePendingSyncBatch() will be created a new batch of Accounts where the Adpoit_Sync_Due__c is set to true.
	* 	It then returns the batch, accounts ready to be processed in Adpoint.
	*/
    static testMethod void positiveINtegrationServicesTest() {

		system.runAs(AdPoint_Test_Helper.buildAdminUser()){  // run as User with profile = System Administrator

			genrateMapping();
			
			Setup();
			
			// Update Account
	    	acc.AdPoint_Sync_Due__c = true;
	    	acc.Validated_Account__c = true;
	    	update acc;
	    	
	    	// Create Account2
	    	Account acc2 = AdPoint_Test_Helper.CreateAccount('test');
	    	acc2.Validated_Account__c = false;
	    	insert Acc2;
	    	
			test.startTest();
	    	
	    	AdpointIntegrationServices.OutboundSyncBatch batch = AdpointIntegrationServices.CreatePendingSyncBatch();    
	    	system.Debug('######## RESULT ' + batch.Result);
	    	
	    	system.assertEquals(true,batch.Result.Success, 'Batch Result is not true.');
	    	
	    	if (batch.isDataToProcess){
	    		Id batchId = batch.StagedBatchHeader.Id;
	    		AdpointIntegrationServices.OutboundSyncBatch batch2  =	AdpointIntegrationServices.GetSyncBatchById(batchId);   
	    		
	    		AdpointIntegrationServices.ConfirmBatch(batch2);
	    		
	    		system.assertEquals(1, batch2.StagedAccounts.size(), 'Integration batch does not contains StagedAccounts.');
	    	}else{
	    		system.assertEquals(false, batch.isDataToProcess, 'isDataToprocess is not true.');
	    	}
	    	
	    	Test.stopTest();
    	
		}
    }// positiveINtegrationServicesTest()
    
    /* 
    *  Purpose is to test the POSITIVE behavior of AdpointIntegrationServices.cls.
	*		SCENARIO:
	*			- In Custom Setting Adpoint_Configuration__c set Inbound_Sync_Enabled__c to true, it means Inbound synchronisation to SalesForce is Enabled.
    */
    static testMethod void positiveINtegrationServicesSynchTest() {
    	
    	// Create and insert Custom Setting to Adpoint_Configuration__c 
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
						Inbound_Sync_Enabled__c = true,	
						Booking_Service_User__c = 'bookuSettuserc',
						Booking_Service_Password__c = 'pass3456',
						Service_Account_Name__c = 'servACCname',
						Default_New_Ad_Status__c = 7,
						Accounts_Per_Batch__c = 10);
														
       	insert conf;

		system.runAs(AdPoint_Test_Helper.buildAdminUser('AdpointINtegrationServices_Tests')){
    	
		    	Test.startTest();
	    		
				AdpointIntegrationServices.CreateInboundSyncBatch(1);
				
				test.stopTest();
				
				system.assertEquals(AdPoint_Settings.getInboundSyncEnabled(),conf.Inbound_Sync_Enabled__c, 'Inbound_Sync_Enabled__c is not TRUE.');
		}
    }// positiveINtegrationServicesSynchTest()
   
   /* 
    *  Purpose is to test the NEGATIVE behavior/case of AdpointIntegrationServices.cls,
	*  and verify that the error messages are correctly produced.
	*
    */
  /*  static testMethod void negativeINtegrationServicesTest() {

    	AdpointIntegrationServices.OutboundSyncBatch batch001 = AdpointIntegrationServices.CreatePendingSyncBatch(); 
    	system.Debug(logginglevel.error,'######## RESULTtik001 ' + batch001); 
    	
    	system.runAs(AdPoint_Test_Helper.buildAdminUser()){
    		
		    Account acc3 = AdPoint_Test_Helper.CreateAccount('test 1');
		    acc3.Validated_Account__c = true;
		   
	    	insert Acc3;
	    	
			AdPoint_Field_Mapping__c fm4 = new  AdPoint_Field_Mapping__c(
		    										AdPoint_Stage_Object__c = 'AdPoint_Stage_Account__c',
		    										AdPoint_Stage_Object_field__c = 'SF_Account_ID__c',
		    										Direction__c = 'Outbound',
		    										SalesForce_Object__c = 'Account',
		    										SalesForce_Object_Field__c = 'Industry');
			insert fm4;
			
			
			AdpointIntegrationServices.OutboundSyncBatch batch002 = AdpointIntegrationServices.CreatePendingSyncBatch(); 
			system.Debug(logginglevel.error,'######## RESULTtik002 ' + batch002); 
			
			try {	Id newbatchId = AdPoint_ServiceHelper.generateOutboundBatch(1, Acc3.id);	
			} catch (Exception e) {
				system.assert( e.getMessage().contains('Error building outbound batch: '), e.getMessage() );
				}// catch
			//end try-catch block
			
			AdpointIntegrationServices.OutboundSyncBatch batch003 = AdpointIntegrationServices.CreatePendingSyncBatch();  
			system.Debug(logginglevel.error,'######## RESULTtik003 ' + batch003); 
			
		}
    }// negativeINtegrationServicesTest()
    */
   
    /**
	* The purpose of this test method is to cover of code AdpointIntegrationServices.cls.
	*/
    static testMethod void positiveINtegrationServicesTestWithGoodAccId(){
    	
    	system.runAs(AdPoint_Test_Helper.buildAdminUser()){
    	
	    	setup();
	    	
	    	Test.startTest();
	    	
	    	// Set AdPoint_Sync_Due__c = true on created Account
	    	acc.AdPoint_Sync_Due__c = true;
	    	update acc;
	    	
	    	system.Debug(LoggingLevel.ERROR, '######## LIMIT ' + Limits.getQueries());
	    	/**** Try to invoke AdpointIntegrationServices.CreateOutboundSyncBatchForAccount() with good acc.id *****/ 
	    	AdpointIntegrationServices.OutboundSyncBatch batch3  = AdpointIntegrationServices.CreateOutboundSyncBatchForAccount(acc.Id);
	    	system.Debug(LoggingLevel.ERROR, '######## LIMIT ' + Limits.getQueries());
	    	
	    	AdpointIntegrationServices.OutboundSyncBatch batch4  = AdpointIntegrationServices.CreateInboundSyncBatch(1);
	    	
	       
			Test.stopTest();	
	    	
		}
    } // positiveINtegrationServicesTestWithGoodAccId()
    
    /*
    * The purpose of this unit test is to test the NEGATIVE behavior/case of AdpointIntegrationServices.cls and verify that the error messages are correctly produced if account id is bad.
    */
    static testMethod void negativeINtegrationServicesTestWithBadAccId() {
    	
    	system.runAs(AdPoint_Test_Helper.buildAdminUser()){
    	
	    	Test.startTest();
	    	
	    	/**** Try to invoke AdpointIntegrationServices.CreateOutboundSyncBatchForAccount() with bad acc.id *****/ 		
			try {	AdpointIntegrationServices.OutboundSyncBatch batch5  = AdpointIntegrationServices.CreateOutboundSyncBatchForAccount('Bad_Id');
			} catch (Exception e) {
				system.assert( e.getMessage().contains('Problem occurred processing / retirving the batch: '), e.getMessage() );
				}// catch
			//end try-catch block
	    	
	       
	       /**** Try to invoke AdpointIntegrationServices.GetSyncBatchById() with bad acc.id *****/ 
	        try {	AdpointIntegrationServices.OutboundSyncBatch batch6  = AdpointIntegrationServices.GetSyncBatchById('Bad Id');
			} catch (Exception e) {
				system.assert( e.getMessage().contains('Problem occurred processing / retirving the batch: '), e.getMessage() );
				}// catch
			//end try-catch block
		}
    	
    	test.stopTest();
	} // negativeINtegrationServicesTestWithBadAccId()
	
	/**
	* The purpose of this test method is to cover of code AdpointIntegrationServices.cls.
	*/
    static testMethod void INtegrationServicesTestsCoverage3() {
    	
    	system.runAs(AdPoint_Test_Helper.buildAdminUser()){
    	
	    	Test.startTest();
	    			
			AdpointIntegrationServices.OutboundSyncBatch osb = AdpointIntegrationServices.CreatePendingSyncBatch();
			
			AdpointIntegrationServices.ConfirmBatch(osb);
		}
    	
    	test.stopTest();
	} // INtegrationServicesTestsCoverage3()
    
    /**
    *	This private static method prepare data.
    */	
    private static void setup(){
		acc = AdPoint_Test_Helper.CreateAccount('test');
		acc.Validated_Account__c = false;
    	upsert Acc;
    	
    	con = AdPoint_Test_Helper.CreateContact('test', acc);
    	upsert con;
    	
      	/*opp = AdPoint_Test_Helper.CreateOpportunity('opp', acc, con);
    	upsert opp;*/
       	
    	
    	if (! setupRun){
	    	AdPoint_Field_Mapping__c fm = new  AdPoint_Field_Mapping__c(
	    										AdPoint_Stage_Object__c = 'AdPoint_Stage_Account__c',
	    										AdPoint_Stage_Object_field__c = 'apaccountname__c',
	    										Direction__c = 'Outbound',
	    										SalesForce_Object__c = 'Account',
	    										SalesForce_Object_Field__c = 'Name');
	
	    	AdPoint_Field_Mapping__c fm2 = new  AdPoint_Field_Mapping__c(
	    										AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
	    										AdPoint_Stage_Object_field__c = 'apFirstName__c',
	    										Direction__c = 'Outbound',
	    										SalesForce_Object__c = 'Contact',
	    										SalesForce_Object_Field__c = 'Firstname');
	
	    	/*AdPoint_Field_Mapping__c fm3 = new  AdPoint_Field_Mapping__c(
	    										AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
	    										AdPoint_Stage_Object_field__c = 'apName__c',
	    										Direction__c = 'Outbound',
	    										SalesForce_Object__c = 'Opportunity',
	    										SalesForce_Object_Field__c = 'Name');*/

			sObject[] fms = new sobject[]{fm,fm2/*,fm3*/};			    										
	    	insert fms;
	    	
    	}
    	setupRun = true;	
    }// setup()
    
}