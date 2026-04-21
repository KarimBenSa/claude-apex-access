//##################################################################
//# Adpoint field Order Header Trigger ... 
//# Set the parent Ids based on the AdPoint Ids.
//# 
//# Lineup Systems , June 2013
//#
//#
//# Version         Date        Author          Comments
//#
//# initial         6/8/13      Craig Steen     Initial version.
//#
trigger AdPoint_Order_Header_Trigger on Adpoint_Order_Header__c (before insert, before update) 
{
 
    //#
    //# Find the SalesForce Ids for parent Objects based on the AdPoint Ids.
    //# 
    set<string> adPointOppIds = new set<string>();
    set<string> adPointCustIds = new set<string>();
    map<string,id> AdPointOppMap = new map<string,Id>();
     map<string,id> AdPointCustMap = new map<string,Id>();
    
    //#
    //# Find all the objects with null parent Opportunity Ids.
    //#
    for (Adpoint_Order_Header__c oh : Trigger.new)
    {        
        if (oh.Opportunity__c == null)
            adPointOppIds.add(oh.AdPoint_Opportunity_Id__c);
    
        if (oh.Account__c == null && !string.isEmpty(oh.AdPoint_Customer_Id__c))
            adPointCustIds.add(oh.AdPoint_Customer_Id__c);
    }
    
    //#
    //# Now get the Opp Ids based on the AdPoint Ids
    //#
    Opportunity[] opps = [select Id,AdPoint_Id__c from opportunity where AdPoint_Id__c in :adPointOppIds];
    for (Opportunity o : opps) 
    {
        if (!AdPointOppMap.containsKey(o.AdPoint_Id__c)) AdPointOppMap.put(o.AdPoint_Id__c, o.Id);
    }
    
    Account[] accs = [select Id, AdPoint_Id__c from Account where AdPoint_id__c in :adPointCustIds];
    for (Account a : accs)
    {
        if (!AdPointCustMap.containsKey(a.AdPoint_Id__c)) AdPointCustMap.put(a.AdPoint_Id__c, a.Id);
    }
    
    //#
    //# Final loop around, and update the ones with the blank Opp Id or Cust Id. 
    //#
    for (Adpoint_Order_Header__c oh : Trigger.new)
    {       
        if (oh.Opportunity__c == null)
            oh.Opportunity__c = AdPointOppMap.get(oh.AdPoint_Opportunity_Id__c);            
        
        if (oh.Account__c == null)
            oh.Account__c = AdPointCustMap.get(oh.AdPoint_Customer_Id__c);
    } 
    

}