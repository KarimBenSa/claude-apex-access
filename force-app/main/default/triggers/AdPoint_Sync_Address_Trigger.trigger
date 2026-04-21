/**
   michael.krivacek@lineup.com
*/
trigger AdPoint_Sync_Address_Trigger on Adpoint_Address__c (before insert, before update) {
    if (AdPoint_Settings.IsServiceAccountUser()) {
        return;
    }

    set<Id> accs = new set<Id>();

    for (Adpoint_Address__c addr : Trigger.new) {
        addr.Adpoint_Sync_due__c = true;
        accs.add(addr.Account__c);
    }         

    if (!accs.isEmpty()) {
        Account[] accList = [SELECT Id FROM Account WHERE Id in :accs AND validated_account__c = true];
        if (!accList.isEmpty()) {
            for (Account a : accList) {
                a.Adpoint_Sync_Due__c = true;
            }
            update accList;                   
        }
    }
}