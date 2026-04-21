/**
* This class contains unit tests for validating the behavior of ‘Adpoint_Delete_Helper.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 11, 2015
*/

@isTest
private class Adpoint_Delete_Helper_Tests{
/**
* Constructor puts ApexPages message: 'You cannot delete OpportunityItem;' if Opportunity Line Item have invalid recordId.
*/
	@isTest
	static void Adpoint_Delete_HelperContructorTests(){
		Test.startTest();
		Test.setCurrentPage(Page.Adpoint_Delete_OLI);

		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c();
		ApexPages.StandardController ctr = new ApexPages.StandardController(ad);
		
		Adpoint_Delete_Helper controller = new Adpoint_Delete_Helper(ctr);
		controller.recordId = 'test';

		List<ApexPages.Message> msgs = ApexPages.getMessages();
		boolean isMsgShown = false;
		
		for(Apexpages.Message msg:msgs){
        	if (msg.getDetail().contains('You cannot delete OpportunityItem;')) isMsgShown = true;
    	}

    	system.assert(isMsgShown, 'You cannot delete OpportunityItem;was not shown.');	
    	system.assertEquals(controller.recordId, 'test');
		Test.stopTest();	
	}// Adpoint_Delete_HelperContructorTests()
}