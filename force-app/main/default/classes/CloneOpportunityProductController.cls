public class CloneOpportunityProductController {
    private OpportunityLineItem oli;
    public OpportunityLineItem cloned{get; set;}
    
    public CloneOpportunityProductController(ApexPages.StandardController controller) {
        this.oli = (OpportunityLineItem)controller.getRecord();
        System.debug(this.oli);

        OpportunityLineItem tmp = [SELECT ServiceDate, Discount, Description, OpportunityId, PricebookEntryId, Quantity, UnitPrice, End_Date__c, Negotiation_1__c, Negotiation_1_Name__c, Negotiation_2__c, Negotiation_2_Name__c, Start_Date__c, Type_of_Service__c FROM OpportunityLineItem WHERE ID=:this.oli.Id];
        cloned = new OpportunityLineItem(ServiceDate = tmp.ServiceDate, Discount = tmp.Discount, Description = tmp.Description, OpportunityId = tmp.OpportunityId, PricebookEntryId = tmp.PricebookEntryId, Quantity = tmp.Quantity, UnitPrice = tmp.UnitPrice, End_Date__c = tmp.End_Date__c, Negotiation_1__c = tmp.Negotiation_1__c, Negotiation_1_Name__c = tmp.Negotiation_1_Name__c, Negotiation_2__c = tmp.Negotiation_2__c, Negotiation_2_Name__c = tmp.Negotiation_2_Name__c, Start_Date__c = tmp.Start_Date__c, Type_of_Service__c = tmp.Type_of_Service__c);
        
    }
    
    public PageReference save(){ 
        insert cloned;
        
        PageReference p = new PageReference('/'+cloned.OpportunityId);
        p.setRedirect(true);
        return p;
    }   
}