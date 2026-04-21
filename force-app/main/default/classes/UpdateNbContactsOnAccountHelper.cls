/**
* Helper class used in trigger on Contact to refresh the field "Number of contacts" in account.
*/   

public class UpdateNbContactsOnAccountHelper {
    
    /**
* Adjust number of contacts on account.Uses on update contact event.
* @param lstOld old map of contacts (state before update contact).
* @param lstNew list of contacts updated.
*/
    public static void refreshNbContactsUpdated(Map<Id,Contact> lstOld, List<Contact> lstNew){
        
        Set<Id> idAccounts = new Set<Id>();
        for(Contact cont : lstNew){
            if (lstOld.get(cont.Id).AccountId != cont.AccountId ){
                // we notice changement of account on contact
                idAccounts.add(lstOld.get(cont.Id).AccountId);
            } 
            idAccounts.add(cont.AccountId);
            
            
        }
        if (idAccounts.size() > 0 ){
            try{
                AggregateResult[] groupedResults = [SELECT COUNT(ID)  NbCont, accountId 
                                                    FROM CONTACT 
                                                    WHERE AccountId IN :idAccounts
                                                    GROUP BY AccountId  ];
                
                //store nb contacts relative to an account in a Map
                Map<String,Integer>  mapCounter = new Map<String,Integer>();                                
                for (AggregateResult ar : groupedResults)  {
                    mapCounter.put( (ID) ar.get('accountId'), (Integer)ar.get('NbCont'));
                }
                List<Account> lstAccToUpdate = [SELECT ID, Number_of_contacts__c FROM ACCOUNT WHERE ID IN :mapCounter.keySet()  ];
                for(Account acc: lstAccToUpdate){
                    if (mapCounter.containsKey(acc.ID))
                    	acc.Number_of_contacts__c = mapCounter.get(acc.ID);
                    
                }  
                if (!lstAccToUpdate.isEmpty())
                    update lstAccToUpdate;
                
            }catch(Exception ex){
                Integer indice;
                if ( (indice = (ex.getMessage().indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION'))) > 0 ){ // it's an error validation rule
                    lstNew[0].addError('Error on Account: ' + ex.getMessage().substring(indice+35).substringBefore(':') );
                    return;
                }
                    
                throw new CustomException('Error on update accounts in trigger UpdateNbContactsOnAccountHelper : ' + ex.getCause()+' Message: '+ex.getMessage()+' on Line: '+ex.getLineNumber());
            }
        }
        
        
        
    }
    
/**
* Adjust number of contacts on account.Uses on inserted contact event.
* @param lstNew list of contacts updated.
*/
    
    public static void refreshNbContactsInserted(List<Contact> lstNew){
        Set<Id> idAccounts = new Set<Id>();
        for(Contact cont : lstNew){
            idAccounts.add(cont.AccountId);
        }
        if (idAccounts.size() > 0){
            try{
                AggregateResult[] groupedResults = [SELECT COUNT(ID)  NbCont, accountId 
                                                    FROM CONTACT 
                                                    WHERE AccountId IN :idAccounts
                                                    GROUP BY AccountId  ];
                //store nb contacts relative to an account in a Map
                Map<String,Integer>  mapCounter = new Map<String,Integer>();                               
                for (AggregateResult ar : groupedResults)  {
                    mapCounter.put( (ID) ar.get('accountId'), (Integer)ar.get('NbCont'));
                }
                List<Account> lstAccToUpdate = [SELECT ID, Number_of_contacts__c FROM ACCOUNT WHERE ID IN :mapCounter.keySet()  ];
                for(Account acc: lstAccToUpdate){
                    if (mapCounter.containsKey(acc.ID))
                    	acc.Number_of_contacts__c = mapCounter.get(acc.ID);
                    
                }  
                
                if (!lstAccToUpdate.isEmpty())
                    update lstAccToUpdate;
                
            }catch(Exception ex){
                Integer indice;
                if ( (indice = (ex.getMessage().indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION'))) > 0 ){ // it's an error validation rule
                    lstNew[0].addError('Error on Account: ' + ex.getMessage().substring(indice+35).substringBefore(':') );
                    return;
                }

                throw new CustomException('Error on update accounts in trigger UpdateNbContactsOnAccountHelper : ' + ex.getCause()+' Message: '+ex.getMessage()+' on Line: '+ex.getLineNumber() + ' with userID ' + userinfo.getuserid());
            }
        }
    }
    
    /**
* Adjust number of contacts on account.Uses on delete and undelete contact event.
* @param lst  list of contacts deleted or undelete depends on which event.
*/
    public static void refreshNbContactsDeleteUndelete(List<Contact> lst){
        
        Set<String> idAccounts = new Set<String>();
        for(Contact cont : lst){
            idAccounts.add(cont.AccountId);
        }
        if (idAccounts.size() > 0 ){
            try{
                AggregateResult[] groupedResults = [SELECT COUNT(ID)  NbCont, accountId 
                                                    FROM CONTACT 
                                                    WHERE AccountId IN :idAccounts
                                                    GROUP BY AccountId  ];
                
                //store nb contacts relative to an account in a Map
                Map<String,Integer>  mapCounter = new Map<String,Integer>();                                
                for (AggregateResult ar : groupedResults)  {
                    mapCounter.put( (String) ar.get('accountId'), (Integer)ar.get('NbCont'));
                }
                List<Account> lstAccToUpdate = [SELECT ID, Number_of_contacts__c FROM ACCOUNT WHERE ID IN :mapCounter.keySet()  ];
                for(Account acc: lstAccToUpdate){
                    if (mapCounter.containsKey(acc.ID))
                    	acc.Number_of_contacts__c = mapCounter.get(acc.ID);
                    
                }
                
                Boolean changed = idAccounts.removeAll(mapCounter.keySet()); //check for only one  contact(before event) on  account to initialize to zero
                if (  (changed && idAccounts.size() > 0)  || (mapCounter.keySet().size() == 0  && idAccounts.size() > 0) ) {
                    List<Account> lstAcc = [SELECT ID, Number_of_contacts__c FROM ACCOUNT WHERE ID IN :idAccounts  ];
                    for(Account acc: lstAcc){
                        acc.Number_of_contacts__c = 0;
                        lstAccToUpdate.add(acc);
                    }
                    
                }
                
                
                
                if (!lstAccToUpdate.isEmpty())
                    update lstAccToUpdate;
                
            }catch(Exception ex){
                throw new CustomException('Error on update accounts in trigger UpdateNbContactsOnAccountHelper : ' + ex.getCause()+' Message: '+ex.getMessage()+' on Line: '+ex.getLineNumber());
            }
        }
        
        
    }    
    
    
    
    
    
    
    
    /**
* Update all nbContacts on account if no value. To use for initialization.
* @param rows nbAccount to handle.
* To adapt to a batch if it's necessary
*/
    /*
private static void initNbContactsOnAllAccounts(Integer rows){
AggregateResult[] groupedResults = [SELECT COUNT(ID)  NbCont, accountId 
FROM CONTACT 
WHERE AccountId != NULL
GROUP BY AccountId  ];

//store nb contacts relative to an account in a Map
Map<String,Integer>  mapCounter = new Map<String,Integer>();                                
for (AggregateResult ar : groupedResults)  {
mapCounter.put( (ID) ar.get('accountId'), (Integer)ar.get('NbCont'));
}
List<Account> lstAccToUpdate = [SELECT ID, Number_of_contacts__c FROM ACCOUNT WHERE ID IN :mapCounter.keySet() AND(Number_of_contacts__c =null OR Number_of_contacts__c =0 ) limit :rows];
for(Account acc: lstAccToUpdate){
acc.Number_of_contacts__c = mapCounter.get(acc.ID);
}  
try{
update lstAccToUpdate;

}catch(Exception ex){
throw new CustomException('Error on update accounts in trigger UpdateNbContactsOnAccountHelper');
}

}
*/
    
}