/** 
 * This class contains unit tests for validating the behavior of Apex class 'Adpoint_JobsSched.cls'
 * Created: January 13, 2017
 */
@isTest(seeAllData = false)
private class Adpoint_JobsSched_Test {
	static User synchUser = [Select Id, Username FROM User WHERE Name like 'adpoint.sync' limit 1][0];
	static integer bulkSize = 202;

    static testMethod void testJobsSched() {
        //Prepare Data
        AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
										Service_Account_Name__c = synchUser.Username, 
										Booking_Service_User__c = 'user',
										Booking_Service_Password__c = 'password',
										SF_org_name_sync_field__c = 'apExternalID2__c', //2016-Oct-10	Alzbeta Sarnikova: added line in custom settings
										Accounts_Per_Batch__c = bulkSize);
		insert conf;
		
		AdPoint_Booking_Settings__c adpBookSettings =  new AdPoint_Booking_Settings__c(
														DeleteSuccessCopyDate__c = 1,
														DeleteUnssuccesCopyDate__c = 1);
		insert adpBookSettings;
		
        //Execute test
        System.Test.StartTest();
        	//String jobId = system.schedule('Adpoint_JobsSched', Adpoint_JobsSched.GetCron(), new Adpoint_JobsSched());
        	Adpoint_JobsSched.runMe();
			//system.debug(LoggingLevel.ERROR, 'jobId' + jobId);
			
			// Get the information from the CronTrigger API object
			//system.debug(LoggingLevel.ERROR, 'ct' + [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId]);
			//CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
			
			// Verify the expressions are the same
			//system.assertEquals(TransactionMaster_NotifyEmailToSchedule.GetCron(), ct.CronExpression);
				
			// Verify the job has not run
	        //system.assertEquals(0, ct.TimesTriggered);
	        	
	        // Verify the next time the job will run
			//system.assertEquals('2042-09-03 00:00:00', String.valueOf(ct.NextFireTime));
        System.Test.StopTest();
        
    }
}