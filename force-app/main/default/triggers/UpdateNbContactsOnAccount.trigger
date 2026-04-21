// Update field "number of contacts" on account for each insert or update contact.
trigger UpdateNbContactsOnAccount on Contact (after insert, after update, after delete, after undelete) {
    if(Trigger.isUpdate){
        UpdateNbContactsOnAccountHelper.refreshNbContactsUpdated(Trigger.oldMap, Trigger.new);
        UpdateNbContactsWithMailHelper.refreshNbContactsWithMailUpdated(Trigger.oldMap, Trigger.new);
    }else if (Trigger.isDelete){
        UpdateNbContactsOnAccountHelper.refreshNbContactsDeleteUndelete(Trigger.old);
        UpdateNbContactsWithMailHelper.refreshNbContactsWithMailDeleteUndelete(Trigger.old);
    }else if (Trigger.isUndelete){
        UpdateNbContactsOnAccountHelper.refreshNbContactsDeleteUndelete(Trigger.new);
        UpdateNbContactsWithMailHelper.refreshNbContactsWithMailDeleteUndelete(Trigger.new);
    }else{  // is insert
        UpdateNbContactsOnAccountHelper.refreshNbContactsInserted(Trigger.new);
        UpdateNbContactsWithMailHelper.refreshNbContactsWithMailInserted(Trigger.new);
    }




}