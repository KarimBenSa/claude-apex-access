/**
    Trigger for notify administrator after Accounts are merged.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-02-10
*/
trigger Adpoint_Account_Email_Merge on Account (before delete, after delete) {
    //map<Id,user> userIdsAccounts = new map<Id,user>();
    
/*    if (Trigger.isBefore) {
        set<Id> setAccountIds = new set<Id>();
        set<Id> setAgencyAndClient;
        set<Id> setAgency = new set<Id>();
        
        // map fields from field mapping
        map<string,string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings('AdPoint_Stage_Account_Relationship__c', false);
        // variable contains field from field mapping
        String clientField = fieldMapping.get('Account_From_sfdc__c');
        // variable contains field from field mapping
        String agencyField = fieldMapping.get('Account_To_sfdc__c');
        
        for (Account a : Trigger.old) {
                setAccountIds.add(a.Id);
        }
        
        // variable contains soql string
        String soqlForSelectRelationshipsOnClient = 'SELECT id, '+ clientField + ', '+agencyField+' FROM Client_Agency_Relationship__c WHERE (' + clientField + ' IN :setAccountIds OR ' + agencyField + ' IN :setAccountIds) AND Relationship_Status__c = \'Active\''; 
        
        system.debug(logginglevel.error,'setMasterIdsBefore  ' + setAccountIds);
        for(Client_Agency_Relationship__c oCarb : Database.query(soqlForSelectRelationshipsOnClient)){
            if(setAccountIds.contains((ID)oCarb.get(agencyField))){
                AdPoint_ServiceHelper.listCAR.add(oCarb);
            }
            if(setAccountIds.contains((ID)oCarb.get(clientField))){
                AdPoint_ServiceHelper.listCAR.add(oCarb);
            }
            //setAgency.add((ID)oCarb.get(agencyField));
        }
        
    // variable contains soql string
        String soqlForSelectRelationshipsOnAllClientByAccId = 'SELECT id, '+ clientField + ', '+agencyField+' FROM Client_Agency_Relationship__c WHERE (' + clientField + ' IN :setAccountIds OR ' + agencyField + ' IN :setAccountIds) AND Relationship_Status__c = \'Active\''; 
        system.debug(logginglevel.error,'setAgency  ' + setAgency);
        for(Client_Agency_Relationship__c oCarb :Database.query(soqlForSelectRelationshipsOnAllClientByAccId) ){
             if(AdPoint_ServiceHelper.mapAgencyIdByClient.get((ID)oCarb.get(clientField)) == null){
                     setAgencyAndClient = new set<Id>();
                     setAgencyAndClient.add((ID)oCarb.get(agencyField));
                }else{
                    setAgencyAndClient = AdPoint_ServiceHelper.mapAgencyIdByClient.get((ID)oCarb.get(clientField));
                }
                AdPoint_ServiceHelper.mapAgencyIdByClient.put((ID)oCarb.get(clientField),setAgencyAndClient);
        }
    }*/
    if (Trigger.isAfter) {
        map<Id,Id> mapMergeAccount = new map<Id,Id>();
        String Subject;
        String Body;
        list<Messaging.SingleEmailMessage> emails = new list<Messaging.SingleEmailMessage>(); 
        set<Id> masterIds = new set<Id>();
        for (Account a : Trigger.old) {
            if(a.MasterRecordId != a.Id && a.MasterRecordId != null) {
                masterIds.add(a.MasterRecordId);
                mapMergeAccount.put(a.Id,a.MasterRecordId); 
            }
        }
        if(masterIds.isEmpty()) {
            return;
        }

        system.debug(logginglevel.error,'masterIds' + masterIds);
        system.debug(logginglevel.error,'mapMergeAccount' + mapMergeAccount);
        AdPoint_ServiceHelper.moveRelationshipsOnMasterAccount(masterIds);
        map<Id, Account> mapMasterAccounts = new map<Id, Account>();
        mapMasterAccounts = new map<Id, Account>([SELECT Id, Name, Adpoint_Id__c FROM Account WHERE Id IN :masterIds]);
        string adresses = AdPoint_Configuration__c.GetOrgDefaults().Account_Merge_Notify__c;
        list<String> addrs = new list<String>();
        if( !string.isblank(adresses) ) {
            for(String e : adresses.split(',')){
                if(e.trim() != null && e.trim() != ''){
                    addrs.add(e.trim());
                }
            }
        } else {
            // todo: if emailId is empty do nothing
            //addrs.add('maros.sitko@cassacloud.com');
            return;
        }
        system.debug(LoggingLevel.Error,'Email' + addrs);
      
        for (Account a : Trigger.old) {
            boolean isMerged = (a.MasterRecordId != a.Id && a.MasterRecordId != null);              
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
               
            mail.setToAddresses(addrs);
    
            if (isMerged) {
                Subject = Label.AdPoint_Product_Org_Acc_Merge_Subject.replace('{!Account.Name}',a.Name);
                Body = Label.AdPoint_Product_Org_Acc_Merge_Body.replace('{!Account.Id}',a.Id);
                Body = Body.replace('{!Account.Name}',a.Name);
                if (a.Adpoint_Id__c != null) {
                    Body = Body.replace('{!Account.Adpoint_Id__c}',a.Adpoint_Id__c);
                }
                else {
                    Body = Body.replace('{!Account.Adpoint_Id__c}',''); 
                }
                Body = Body.replace('{!Account.MasterRecordId}',a.MasterRecordId);
                Body = Body.replace('{!mapMasterAccounts}',mapMasterAccounts.get(a.MasterRecordId).Name);
                if ((mapMasterAccounts.get(a.MasterRecordId).Adpoint_Id__c) != null) {
                    Body = Body.replace('{!mapMasterAccounts.Adpoint_Id__c}',mapMasterAccounts.get(a.MasterRecordId).Adpoint_Id__c);
                }
                else {
                    Body = Body.replace('{!mapMasterAccounts.Adpoint_Id__c}','');
                }
            } 
            
            else {
                Subject = Label.AdPoint_Product_Org_Acc_Delete_Subject.replace('{!Account.Name}',a.Name);
                Body    = Label.AdPoint_Product_Org_Acc_Delete_Body.replace('{!Account.Id}',a.Id);
                Body    = Body.replace('{!Account.Name}',a.Name);
                if (a.Adpoint_Id__c != null) {
                    Body = Body.replace('{!Account.Adpoint_Id__c}',a.Adpoint_Id__c);
                }
                else {
                    Body = Body.replace('{!Account.Adpoint_Id__c}',''); 
                }
                
            }
            mail.setSubject(Subject);
            mail.setPlainTextBody(Body);
            emails.add(mail);
        }

        try{
            Messaging.sendEmail(emails);
            // for test asserts
            if(Test.IsRunningTest()) {
                Adpoint_Test_Helper.notifyEmails = emails;
            } 
        } catch(Exception e) {
            if(e.getMessage().contains('Invalid to address') && Adpoint_Test_Helper.myTestrun == NULL) {
                trigger.old[0].addError(e.getMessage().substringAfter('INVALID_EMAIL_ADDRESS, ').replace(': []',''));
            } else {
                trigger.old[0].addError(e.getMessage());
            }
        } 
    }
}