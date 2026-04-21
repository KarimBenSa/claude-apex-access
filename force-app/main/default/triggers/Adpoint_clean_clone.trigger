/**
	  Trigger set AdPoint Order Id on null, if Adpoint WF_ID__c is not null on Opportunity Line Item before insert.
	* @autor Maros Sitko (maros.sitko@lineup.com)
	* Created:

    	@see        		
    	@return   AdPoint_Order_Id__c =''  		
    */

trigger Adpoint_clean_clone on OpportunityLineItem (before insert) {

    for (OpportunityLineItem ol : Trigger.new)
    {
        if (ol.Adpoint_WF_SF_ID__c != null) {
            ol.AdPoint_Order_Id__c ='';
        }
    }
}