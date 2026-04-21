/**
	Trigger for syncAgent. Trigger will update Adpoint_Sync_due__c if account is validated and split addresses into separate fields.
	Created: month day,year
*/
	trigger AdPoint_Sync_Account on Account (before insert, before update){
	    
	    //#
	    //# Do not set the flags if the actual sync agenit is performing the updates...
	    //# Otherwise the Sync Now flag will always be set to Y
	    //#
	    if (AdPoint_Settings.IsServiceAccountUser()){
	        //2015-07-17 when it's agency with new Adpoint we want to updated advertisers, which need to be resynchronise to move relation into adpoint
	        /*
	        //Uncoment it when sync relationships is needed
	        if(trigger.isUpdate) {
	            set<Id> setAgencyIdsWithNewAdpointId = new set<Id>();
	            map<Id, Account> mapClientsForResyncById = new map<Id, Account>();
	            // go throw all accounts and mark only if Adpoint Id was populated and it's agency
	            for (Account a : Trigger.new) { 
	                // only if Adpoint Id was populated and it's agency
	                if(a.Adpoint_Id__c != null && trigger.oldMap.get(a.Id).get('Adpoint_Id__c') == null ){
	                	if(a.AdPoint_Is_Agency__c) {
	                    	setAgencyIdsWithNewAdpointId.add(a.Id);
	                	} else {
	                		// for client
	                		//mapClientsForResyncById.put(a.Id, new Account(Id = a.Id, Adpoint_sync_due__c = true, Adpoint_Sync_Relationship__c = true));
	                		a.Adpoint_sync_due__c = true;
	                		a.Adpoint_Sync_Relationship__c = true;
	                	}
	                } 
	            }
	            if(setAgencyIdsWithNewAdpointId.size() > 0) {
	                for(Client_Agency_Relationship__c objCAR : [SELECT Id, Client__c, Agency__c FROM Client_Agency_Relationship__c WHERE Self_Service_Relationships__c != null AND Client__r.adpoint_Id__c != null AND Agency__c IN :setAgencyIdsWithNewAdpointId]){
	                    mapClientsForResyncById.put(objCAR.Client__c, new Account(Id = objCAR.Client__c, Adpoint_sync_due__c = true, Adpoint_Sync_Relationship__c = true));
	                }
	            }
	            if(!mapClientsForResyncById.isEmpty()){
                    update mapClientsForResyncById.values();
                }
	        }*/
	        return;
	    }
		
		//# Every mod, set the Sync to true as long as the Account is validated.
		//# This can be simplified to:
		//#
		for (Account a : Trigger.new){
			if (a.AdPoint_Never_Sync__c == false) {
				a.Adpoint_Sync_due__c = a.Validated_Account__c != null ? a.Validated_Account__c : false;
			}
			//# Split up the Street Addresses into single lines 
			a.AdPoint_BillingAddress1__c = AdPoint_FieldHelper.getLineFromTextArea(a.BillingStreet,1);
			a.AdPoint_BillingAddress2__c = AdPoint_FieldHelper.getLineFromTextArea(a.BillingStreet,2);
			a.AdPoint_BillingAddress3__c = AdPoint_FieldHelper.getLineFromTextArea(a.BillingStreet,3);
			
			a.AdPoint_ShippingAddress1__c = AdPoint_FieldHelper.getLineFromTextArea(a.ShippingStreet,1);
			a.AdPoint_ShippingAddress2__c = AdPoint_FieldHelper.getLineFromTextArea(a.ShippingStreet,2);
			a.AdPoint_ShippingAddress3__c = AdPoint_FieldHelper.getLineFromTextArea(a.ShippingStreet,3);		
		} 
	}