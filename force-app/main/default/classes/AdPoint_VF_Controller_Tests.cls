@isTest
public class AdPoint_VF_Controller_Tests
{
    static testMethod void ControllerTests() 
    {
    	System.runAs(Adpoint_Test_Helper.buildAdminUser())
		{
	    	test.startTest();
	    	
		        Account Acc = Adpoint_Test_Helper.CreateAccount('test acct');

		    	insert Acc;
				
				AdPoint_VF_Controller ctlr = new AdPoint_VF_Controller(new ApexPages.StandardController(acc));
				ctlr.PollAccount();
				ctlr.getPageBaseURL();
				ctlr.getServiceBaseURL();
				ctlr.SyncAccount();

			test.stopTest();
		}
    }
}