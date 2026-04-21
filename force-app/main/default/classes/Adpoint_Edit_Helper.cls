/**
* Class which is controller for page, which rewrite edit link and button to redirect user to custom edit page.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
*/
public with sharing class Adpoint_Edit_Helper {
	@TestVisible
	String recordId {get; set;}
	
	/**
		Constructor. Read paramaters from URL.

    	@see      			Adpoint_Edit_Helper.cls, Adpoint_Edit_OLI.page, Adpoint_Edit_Order_Ad.page, Adpoint_Edit_Order.page
    	@param		ctr		ApexPages.StandardController
    	@return     		
	*/
	public Adpoint_Edit_Helper(ApexPages.StandardController ctr){
		if(ApexPages.currentPage().getParameters().get('id') != null){
			recordId = ApexPages.currentPage().getParameters().get('id');
		} else if(ApexPages.currentPage().getParameters().get('accid') != null){
			recordId = ApexPages.currentPage().getParameters().get('accid');
		} else {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Id_is_missing_go_back));
			return;
		}
		
	}
	
	/**
		Action method, which decide if user will be redirected or not. 
		If user wants edit Opportunity product, which has status 'Confirmed', he is unable to edit it.

    	@see        				Adpoint_Edit_Helper.cls
    	@param		null
    	@return     Pagereference 	Page Reference
    */
	public pagereference doRedirect(){
		String prefix_OLI = Schema.sObjectType.OpportunityLineItem.getKeyPrefix();
		String prefix_OrderLine = Schema.sObjectType.AdPoint_Order_Line__c.getKeyPrefix();
		String prefix_Order = Schema.sObjectType.AdPoint_Order_Header__c.getKeyPrefix();
		String prefix_Contract = Schema.sObjectType.Contract.getKeyPrefix();
		String prefix_Account = Schema.sObjectType.Account.getKeyPrefix();
		
		if (recordId != null) {
			if (recordId.left(3) == prefix_OLI) {
				list<OpportunityLineItem> lstOLI = new list<OpportunityLineItem>([SELECT Id, Ad_Type__c, Adpoint_Id__c, OpportunityId, AdPoint_Order_Id__c, Status__c FROM OpportunityLineItem WHERE Id = :recordId]);
				if(lstOLI[0].Status__c != Label.Confirmed) {
					Pagereference pr = new Pagereference('/apex/Adpoint_Ads');
					pr.getParameters().put('adid', lstOLI[0].Adpoint_Id__c);
					pr.getParameters().put('oppid', lstOLI[0].OpportunityId);
					pr.getParameters().put('adtype', lstOLI[0].Ad_Type__c);
					pr.getParameters().put('orderid', lstOLI[0].AdPoint_Order_Id__c);
					pr.setRedirect(true);
					return pr;
				} else {
					ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Ad_already_booked_go_back));
					return null;
				}
			} else if(recordId.left(3) == prefix_OrderLine){
				list<AdPoint_Order_Line__c> lstALI = new list<AdPoint_Order_Line__c>([SELECT Id, Ad_Type__c, Adpoint_Id__c, Account__c, Opportunity__c, Opportunity__r.RecordTypeId, AdPoint_Order_Id__c, AdPoint_Order__r.Contact__c FROM AdPoint_Order_Line__c WHERE Id = :recordId]);
				Pagereference pr = new Pagereference('/apex/Adpoint_Ads');
				pr.getParameters().put('orderadid', lstALI[0].Adpoint_Id__c);
	            if (lstALI[0].Opportunity__r.RecordTypeId == AdPoint_Settings.QuickBookingOppRecordTypeId) {
					pr.getParameters().put('accid', lstALI[0].Account__c);
					pr.getParameters().put('newid', lstALI[0].AdPoint_Order__r.Contact__c);
				} else {
					pr.getParameters().put('oppid', lstALI[0].Opportunity__c);
				}
				pr.getParameters().put('adtype', lstALI[0].Ad_Type__c);
				pr.getParameters().put('orderid', lstALI[0].AdPoint_Order_Id__c);
				pr.setRedirect(true);
				return pr;
			} else if(recordId.left(3) == prefix_Order){
				ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Not_allowed_to_edit_order_go_back));
				return null;
			} else if(recordId.left(3) == prefix_Contract || recordId.left(3) == prefix_Account){
				list<Contract> lstContracts = new list<Contract>([SELECT AccountId, Adpoint_Id__c FROM Contract WHERE Id = :recordId]);
				if(lstContracts.size() == 0) {
					Pagereference pr = new Pagereference('/apex/Adpoint_Contracts');
					pr.getParameters().put('accid', recordId);
					pr.setRedirect(true);
					return pr;
				} else if (lstContracts[0].AdPoint_Id__c != null) {
					Pagereference pr = new Pagereference('/apex/Adpoint_Contracts');
					pr.getParameters().put('accid', lstContracts[0].AccountId);
					pr.getParameters().put('ContractID', lstContracts[0].AdPoint_Id__c);
					pr.setRedirect(true);
					return pr;
				} else {
					ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Contract is not synced with AdPoint. Unable to edit Contract'));
					return null;
				}
			}
		} // if

		return null;
	}
}