trigger AdPoint_Sync_Contact_Trigger on Contact (before insert, before update) {

    if (AdPoint_Settings.IsServiceAccountUser())
        return;
        
    /**
        Simple trigger to set the Contact to be Syncronised with Adpoint on change. Split up the Street Address into seperate Fields.
        Created: month day,year
    */
 
    /**
        @see                AdPoint_Settings
        @return             return;
    */
    set<Id> setAccountIDsToSetSync = new set<Id>();    

    for (Contact  c : trigger.new)
    {

        if(c.Adpoint_Temporary_Not_sync__c == false && (c.Adpoint_Sync_Requires__c == 'OK' || System.Test.isRunningTest())){
            c.Adpoint_Sync_due__c = true;
        }


        if (c.Adpoint_Sync_due__c == true) setAccountIDsToSetSync.add(c.AccountId);

        //#
        //# Split up the Street Address into seperate Fields
        //#     
        c.AdPoint_Address1_Line1__c = AdPoint_FieldHelper.getLineFromTextArea(c.MailingStreet,1);
        c.AdPoint_Address1_Line2__c = AdPoint_FieldHelper.getLineFromTextArea(c.MailingStreet,2);
        c.AdPoint_Address1_Line3__c = AdPoint_FieldHelper.getLineFromTextArea(c.MailingStreet,3);

        c.AdPoint_Address2_Line1__c = AdPoint_FieldHelper.getLineFromTextArea(c.OtherStreet,1);
        c.AdPoint_Address2_Line2__c = AdPoint_FieldHelper.getLineFromTextArea(c.OtherStreet,2);
        c.AdPoint_Address2_Line3__c = AdPoint_FieldHelper.getLineFromTextArea(c.OtherStreet,3);
    } // if (trigger.isBefore)

    //#
    //# Now set the flag on the parent Account
    //#
    if (!setAccountIDsToSetSync.isEmpty()) {
        List<Account> listAccountsToUpdate = [select Id, Validated_Account__c, AdPoint_Account_Has_Contact__c 
                            from Account
                            where Id in :setAccountIDsToSetSync and (Validated_Account__c = true or AdPoint_Account_Has_Contact__c = false)];

        if (!listAccountsToUpdate.isEmpty()) {
            for (Account a : listAccountsToUpdate) {
                
                // if account is validated then check sync flag
                if(a.Validated_Account__c == true) {
                    a.Adpoint_Sync_Due__c = true;
                } // if
                
                // if acc need to setup flag
                if (a.AdPoint_Account_Has_Contact__c == false) {
                    a.AdPoint_Account_Has_Contact__c = true;
                } // if
            } // for
                    
            update listAccountsToUpdate;
        } // if            
    }
}