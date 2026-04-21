/**
* Trigger for object Client Agency Relationship sets Adpoint Sync Due on Account which is Client Account for Client Agency Relationship because we want to transfer changes from SFDC to AdPoint environment.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 16, jul 2015
*/
trigger Adpoint_SyncAccFromAgencyRelation on Client_Agency_Relationship__c (after delete, after insert, after undelete, after update) {
    list<Client_Agency_Relationship__c> lstCARs = new list<Client_Agency_Relationship__c>();

    if(trigger.isUpdate){
        set<string> setOfFields = new set<string>{
            'Agency__c', 'Client__c', 'Self_Service_Relationships__c', 'Relationship_Status__c' , 'Description__c'
        };
        boolean change;
        //boolean change = false;
        for(Client_Agency_Relationship__c theObj :trigger.new) {
            change = false;
            for(string field : setOfFields){
                if(theObj.get(field) != trigger.oldmap.get(theObj.id).get(field)){
                    if(field != 'Description__c' || (field == 'Description__c' && theObj.get('Self_Service_Relationships__c') == 'Other')){
                	//if(field == 'Description__c' && theObj.get('Self_Service_Relationships__c') != 'Other'){
	                    //change = false;
	                    //break;
                	//}
                	//else{
                		change = true;
	                    break;
                	}    
                }
            }
             // if any field was changed, we want to work with record
            if(change){
                lstCARs.add(theObj);
            }
        }
        // no opp for update
        if(lstCARs.size() == 0){
            return;
        }
    } else if(trigger.isdelete){
        lstCARs = trigger.old;
    } else {
        lstCARs = trigger.new;
    }
    
    set<Id> setAccountIdsToUpdateById = new set<Id>();
    set<Id> setAgencyIdsToUpdateById = new set<Id>(); 
    
    for(Client_Agency_Relationship__c objCAR :lstCARs ) {
        setAccountIdsToUpdateById.add(objCAR.Client__c);
        // we need Agency__c in stage objects too
        setAgencyIdsToUpdateById.add(objCAR.Agency__c);
        if(trigger.isUpdate){
            // if client was changed, we also need to synchronize old client
            if(objCAR.Client__c != trigger.oldmap.get(objCAR.id).get('Client__c')) {
                setAccountIdsToUpdateById.add((Id)trigger.oldmap.get(objCAR.id).get('Client__c'));
            }
            // if client was changed, we also need to synchronize old client
            if(objCAR.Agency__c != trigger.oldmap.get(objCAR.id).get('Agency__c')) {
                setAgencyIdsToUpdateById.add((Id)trigger.oldmap.get(objCAR.id).get('Agency__c'));
            }
        }
    }

    // if there is something for sync
    if(setAccountIdsToUpdateById.size() > 0 || setAgencyIdsToUpdateById.size() > 0) {
        List<Account> lstAccToUpdate = [SELECT Id FROM Account WHERE Validated_Account__c = true AND (Id IN :setAccountIdsToUpdateById OR Id IN :setAgencyIdsToUpdateById)];
        // check which Accounts can be synchronized with Adpoint and make instances of them for update
        //for(Account objAccount : [SELECT Id, Validated_Account__c FROM Account WHERE Id IN :setAccountIdsToUpdateById OR Id IN :setAgencyIdsToUpdateById]){
        if (!lstAccToUpdate.isEmpty()) {
            for(Account objAccount : lstAccToUpdate) {
                //if(objAccount.Validated_Account__c){
                    objAccount.Adpoint_sync_due__c = true;
                    if(setAccountIdsToUpdateById.contains(objAccount.Id)) {
                        objAccount.Adpoint_Sync_Relationship__c = true;
                        //mapToUpdate.put(objAccount.Id, new Account(Id = objAccount.Id, Adpoint_sync_due__c = true, Adpoint_Sync_Relationship__c = true));
                    } 
                    // we need for agency only stage object
                    //if(setAgencyIdsToUpdateById.contains(objAccount.Id) && !mapToUpdate.containsKey(objAccount.Id)) {
                        //mapToUpdate.put(objAccount.Id, new Account(Id = objAccount.Id, Adpoint_sync_due__c = true));
                    //}
                //}
            }
            system.debug(LoggingLevel.ERROR, lstAccToUpdate);
            update lstAccToUpdate;            
        }
    }
}