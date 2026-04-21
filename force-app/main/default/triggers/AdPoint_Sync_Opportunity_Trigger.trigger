/**
	Simple trigger to set the Account to be Syncronised with Adpoint on change
	Changes: February 03,2015 Maros Sitko : Updated trigger to disallow sync Opportunity which has AdPoint_Never_Sync__c == true
	Changes: November 12,2015 Maros Sitko : Updated trigger to sync also contacts when Opporrtunity need to be sync
	Created: month day,year
	*/

trigger AdPoint_Sync_Opportunity_Trigger on Opportunity (before insert, before update) {
	
 
    /**
    	@see        		AdPoint_Settings
    	@return     		return;
    */
    if (AdPoint_Settings.IsServiceAccountUser())
        return;
    
    set<Id> accs = new set<Id>();  
    Map<Id, Contact> mapContactsToSync = new Map<Id, Contact>();

    for (Opportunity o : Trigger.new)
    {
        // 2015-02-03 Maros Sitko
        if (o.AdPoint_Never_Sync__c == true || o.Adpoint_Sync_Requires__c != 'OK') {
             o.Adpoint_Sync_due__c = false;
             continue;
        }
        // 2015-02-03 Maros Sitko END
        o.Adpoint_Sync_due__c = true;
        accs.add(o.AccountId);
            
        // clear down field on clone    
        if (Trigger.isInsert) {
            if (o.Adpoint_WF_SF_ID__c != null) {
                o.AdPoint_Id__c ='';
                //o.PO_Reference__c =''; it will be deleted in UI
                o.Adpoint_Default_Order_Id__c = '';
            }
        }

        // Put contact into sync batch too
        if (String.isNotBlank(o.AdPoint_SalesForce_Contact_Id__c)) {
            mapContactsToSync.put(o.AdPoint_SalesForce_Contact_Id__c, new Contact(Id = o.AdPoint_SalesForce_Contact_Id__c, Adpoint_Sync_Due__c = true));
        }
    }

    //#
    //# Now set the flag on the parent Account
    //#
    if (!accs.isEmpty()) {
        Account[] accList = [select Id, Adpoint_Sync_Due__c from Account where Id in :accs and validated_account__c = true];
        if (!accList.isEmpty()) {
            for (Account a : accList) {
                 a.Adpoint_Sync_Due__c = true;
            } 
            //update accList;                  
        }
    }

    //if there are contacts to update
    if(!mapContactsToSync.isEmpty()) {
        //update mapContactsToSync.values();
    }        

}