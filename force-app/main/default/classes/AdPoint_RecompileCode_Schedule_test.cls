/**
* This class contains unit tests for validating the behavior of Apex classes AdPoint_RecompileCode_Schedule.cls.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
*/
@isTest
private class AdPoint_RecompileCode_Schedule_test {

    static testMethod void myUnitTest() {
    	// Create and insert Custom Setting to Adpoint_Configuration__c 
			AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
											Service_Account_Name__c = 'Ja', 
											Accounts_Per_Batch__c = 5,
											Service_Base_URL__c  = 'http://www.example.com',
											Booking_Service_URL__c = 'test.xxx.aaaa.me',
											Booking_Service_User__c = 'bookuSettuserc',
											Booking_Service_Password__c = 'pass3456');
        	insert conf;
    	
    	Test.startTest();
    	
    	String CRON_EXP = '0 0 0 * 9 ?';
    	// Schedule the test job
      	String jobId = System.schedule('AdPoint_RecompileCode_Schedule12345673',CRON_EXP, new AdPoint_RecompileCode_Schedule());

		Test.stopTest();
    }
}