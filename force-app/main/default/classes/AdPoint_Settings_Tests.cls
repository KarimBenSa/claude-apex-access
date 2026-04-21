/**
 * This test class contains unit tests for validating the behavior of Apex class 'AdPoint_Settings.cls'.
 * @autor Maros Sitko (maros.sitko@lineup.com)
 * Created: month day, year
 */

@isTest private class AdPoint_Settings_Tests {
	
/**
	@see		AdPoint_Settings
*/
    
/**
 * This class contains create and insert Custom Setting to Adpoint_Configuration__c and verify that class 'AdPoint_Settings.cls' return values correctly.
 */
    static testMethod void propertiesTest() {
        // simply call lazy init properties so we will cover initialization
        system.assertNotEquals(null, AdPoint_Settings.AccRecordTypeId);
        system.assertNotEquals(null, AdPoint_Settings.AgencyAccRecordTypeId);
        system.assertNotEquals(null, AdPoint_Settings.OtherAccRecordTypeId);
        system.assertNotEquals(null, AdPoint_Settings.OppRecordTypeId);
        system.assertNotEquals(null, AdPoint_Settings.QuickBookingOppRecordTypeId);
    }
    
    static testMethod void positiveUnitTest() {
    	integer bulkSize = 202;
		date thisDay = system.date.today();
		list <AdPoint_Configuration__c> confs = new list <AdPoint_Configuration__c>();
		
		Test.startTest();
		
		for (AdPoint_Configuration__c upconfs : [select id from AdPoint_Configuration__c where id IN : confs])
			if (confs.size() > 0)	
				delete confs;
    	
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
						Inbound_Sync_Enabled__c = false,	
						Booking_Service_User__c = 'bookuSettuserc',
						Booking_Service_Password__c = 'pass3456',
						Service_Account_Name__c = 'servACCname',
						Default_New_Ad_Status__c = 7,
						Accounts_Per_Batch__c = 10,
						SFBookingSvcProxy_AdpointID__c = 'SFBookSvcProxyAdTest'
						);
					/*	Default_Order_Owner__c = 'testDefxyz'	*/				
														
        	insert conf;
        	
        	AdPoint_Settings.getServiceBaseUrl();
        		system.assertEquals(AdPoint_Settings.getServiceBaseUrl(),conf.Service_Base_URL__c);
        	AdPoint_Settings.getUIBaseUrl();
        		system.assertEquals(AdPoint_Settings.getUIBaseUrl(),conf.UI_Integration_Base_URL__c);
        	AdPoint_Settings.getSyncAccServiceURL();
        		system.assertEquals(AdPoint_Settings.getSyncAccServiceURL(),conf.Sync_Acc_Service_URL__c);
        	AdPoint_Settings.getBookingServiceUrl();
        		system.assertEquals(AdPoint_Settings.getBookingServiceUrl(),conf.Booking_Service_URL__c);
        	AdPoint_Settings.getEmailDiagEmail();
        		system.assertEquals(AdPoint_Settings.getEmailDiagEmail(),conf.Email_Diagnostic_Address__c);
        	AdPoint_Settings.getEmailDiagStatus();
        		system.assertEquals(AdPoint_Settings.getEmailDiagStatus(),conf.Email_Diagnostic__c);
        	AdPoint_Settings.getSelfServiceAccountRecordType();
        		system.assertEquals(AdPoint_Settings.getSelfServiceAccountRecordType(),conf.Self_Service_Account_RecordType_Id__c);
        	AdPoint_Settings.getSelfServiceContactRecordType();
        		system.assertEquals(AdPoint_Settings.getSelfServiceContactRecordType(),conf.Self_Service_Contact_RecordType_Id__c);
        	AdPoint_Settings.getInboundSyncEnabled();
        		system.assertEquals(AdPoint_Settings.getInboundSyncEnabled(),conf.Inbound_Sync_Enabled__c);
			AdPoint_Settings.getDefaultBookingAdStatus();	
				system.assertEquals(AdPoint_Settings.getDefaultBookingAdStatus(),conf.Default_New_Ad_Status__c);  	
			AdPoint_Settings.getAccountSyncLimit();
				system.assertEquals(AdPoint_Settings.getAccountSyncLimit(),conf.Accounts_Per_Batch__c);
			AdPoint_Settings.getBookingServiceUserPasswordHash();	
			Blob headerValue = Blob.valueOf(conf.Booking_Service_User__c + ':' + conf.Booking_Service_Password__c);
			String hash  = 'Basic ' + EncodingUtil.base64Encode(headerValue);
				system.assertEquals(hash,AdPoint_Settings.getBookingServiceUserPasswordHash()); 
			AdPoint_Settings.IsServiceAccountUser();
				system.assertEquals('servACCname',conf.Service_Account_Name__c);
			AdPoint_Settings.getSFBookingSvcProxy_AdpointID();
				system.assertEquals('SFBookSvcProxyAdTest',conf.SFBookingSvcProxy_AdpointID__c);
		/*	AdPoint_Settings.getDefaultOrderOwner();
				system.assertEquals('testDefxyz',conf.Default_Order_Owner__c);*/
			AdPoint_Settings.getCurrentUser();
			
			Test.stopTest();
	}// positiveUnitTest()

/**
 * This test method returns application Exception 'Error: Service account details not specified in AdPoint Custom Settings', because service account is not defined in AdPoint Custom Settings.  
 */		
	static testMethod void positiveUnitTest2() {
		Test.startTest();
		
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
						Booking_Service_User__c = '',
						Booking_Service_Password__c = 'pass3456',
						Service_Account_Name__c = 'servACCname',
						Default_New_Ad_Status__c = 7,
						Accounts_Per_Batch__c = 10					
						);
        	insert conf;
    	
    	Blob headerValue = Blob.valueOf(conf.Booking_Service_User__c + ':' + conf.Booking_Service_Password__c);
		String hash  = 'Basic ' + EncodingUtil.base64Encode(headerValue);
			
			try{ system.assertEquals(hash,AdPoint_Settings.getBookingServiceUserPasswordHash()); 
			}	catch (AdPoint_ApplicationException e) {
					//Assert Error Message             
					system.assert( e.getMessage().contains('Error: Service account details not specified in AdPoint Custom Settings'),e.getMessage());
				} //catch
		
		Test.stopTest();
 	}// positiveUnitTest2()
}