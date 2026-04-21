/**
* This class contains method, which returns ApexPage Message: 'You cannot delete OpportunityItem;' if recordId for Opportunity Line Item is invalid.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
*/

public with sharing class Adpoint_Delete_Helper {

    @TestVisible
    String recordId {get; set;}
		
	/**
		Constructor, which reads paramaters from URL address.
		@see							Adpoint_Delete_Helper.cls, Adpoint_Delete_OLI.page
		@param		stdController		ApexPages.StandardController 
    	@return   	
    */
    public Adpoint_Delete_Helper(ApexPages.StandardController stdController) {
        
      ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.You_cannot_delete_Opp_item));
    }
}