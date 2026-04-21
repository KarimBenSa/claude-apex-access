/**
 * Helper class used in trigger on Contact to refresh the field "Nbr of contacts with email" in account.
 * @since 07/07/2017
 */

public with sharing class UpdateNbContactsWithMailHelper {
        /**
        * Adjust "number of contacts with email" on account.Uses on update contact event.
        * @param lstOld old map of contacts (state before update contact).
        * @param lstNew list of contacts updated.
        */
    public static void refreshNbContactsWithMailUpdated(Map<Id, Contact> lstOld, List<Contact> lstNew) {

        Set<ID> idAccounts = new Set<ID>();
        for (Contact cont : lstNew) {
            if (lstOld.get(cont.Id).AccountId != cont.AccountId) {
                // we notice changement of account on contact
                idAccounts.add(lstOld.get(cont.Id).AccountId);
            }
            idAccounts.add(cont.AccountId);

        }
        if (idAccounts.size() > 0) {
            try {
                AggregateResult[] groupedResults = [
                        SELECT COUNT(ID) NbCont, accountId
                        FROM CONTACT
                        WHERE ((AccountId IN :idAccounts) AND (Email != '') )
                        GROUP BY AccountId
                ]; //count number contacts with mail per account

                //store nb contacts relative to an account in a Map
                Map<ID, Integer> mapCounter = new Map<ID, Integer>();
                for (AggregateResult ar : groupedResults) {
                    mapCounter.put((ID) ar.get('accountId'), (Integer) ar.get('NbCont'));
                }

                // faire un delta entre  mapCounter.keySet() et idAccounts. pour société avec cont sans mail ou sans contact
                // Set<String> accToResetZero = idAccounts.removeAll(mapCounter.keySet());
                //  for (String idAcc: accToResetZero ) {
                //      mapCounter.put((ID) ar.get('accountId'), 0 );
                //   }


                List<Account> lstAccToUpdate = [SELECT ID, NumberofcontactswithEmail__c FROM ACCOUNT WHERE ID IN :mapCounter.keySet()];
                for (Account acc: lstAccToUpdate) {
                    if (mapCounter.containsKey(acc.ID)){
                        acc.NumberofcontactswithEmail__c = (Decimal) mapCounter.get(acc.ID);
                    }

                }

                Boolean changed = idAccounts.removeAll(mapCounter.keySet()); //check for only one  contact(before event) on  account to initialize to zero
                if ( (changed && idAccounts.size() > 0) || (mapCounter.keySet().size() == 0 && idAccounts.size() > 0) ) {
                    List<Account> lstAcc = [SELECT ID, NumberofcontactswithEmail__c FROM ACCOUNT WHERE ID IN :idAccounts ];
                    for(Account acc: lstAcc){
                        acc.NumberofcontactswithEmail__c = 0;
                        lstAccToUpdate.add(acc);
                    }

                }

                if (!lstAccToUpdate.isEmpty()){
                    update lstAccToUpdate;

                }

            } catch (Exception ex) {
                Integer indice;
                if ((indice = (ex.getMessage().indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION'))) > 0) { // it's an error validation rule
                    lstNew[0].addError('Error on Account: ' + ex.getMessage().substring(indice + 35).substringBefore(':'));
                    return;
                }

                throw new CustomException('Error on update accounts in trigger UpdateNbContactsWithMailHelper : ' + ex.getCause() + ' Message: ' + ex.getMessage() + ' on Line: ' + ex.getLineNumber());
            }
        }


    }

            /**
        * Adjust "number of contacts with email" on account.Uses on inserted contact event.
        * @param lstNew list of contacts updated.
        */

    public static void refreshNbContactsWithMailInserted(List<Contact> lstNew) {
        Set<Id> idAccounts = new Set<Id>();
        for (Contact cont : lstNew) {
            idAccounts.add(cont.AccountId);
        }
        if (idAccounts.size() > 0) {
            try {
                AggregateResult[] groupedResults = [SELECT COUNT(ID) NbCont, accountId
                FROM CONTACT
                WHERE ((AccountId IN :idAccounts) AND (Email != '') )
                GROUP BY AccountId
                ];
                //store nb contacts relative to an account in a Map
                Map<ID, Integer> mapCounter = new Map<ID, Integer>();
                for (AggregateResult ar : groupedResults) {
                    mapCounter.put((ID) ar.get('accountId'), (Integer) ar.get('NbCont'));
                }
                List<Account> lstAccToUpdate = [SELECT ID, NumberofcontactswithEmail__c FROM ACCOUNT WHERE ID IN :mapCounter.keySet()];
                for (Account acc: lstAccToUpdate) {
                    if (mapCounter.containsKey(acc.ID))
                        acc.NumberofcontactswithEmail__c = mapCounter.get(acc.ID);

                }
                Boolean changed = idAccounts.removeAll(mapCounter.keySet()); //check for only one  contact(before event) on  account to initialize to zero
                if ( (changed && idAccounts.size() > 0) || (mapCounter.keySet().size() == 0 && idAccounts.size() > 0) ) {
                    List<Account> lstAcc = [SELECT ID, NumberofcontactswithEmail__c FROM ACCOUNT WHERE ID IN :idAccounts ];
                    for(Account acc: lstAcc){
                        acc.NumberofcontactswithEmail__c = 0;
                        lstAccToUpdate.add(acc);
                    }

                }

                if (!lstAccToUpdate.isEmpty())
                    update lstAccToUpdate;

            } catch (Exception ex) {
                Integer indice;
                if ((indice = (ex.getMessage().indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION'))) > 0) { // it's an error validation rule
                    lstNew[0].addError('Error on Account: ' + ex.getMessage().substring(indice + 35).substringBefore(':'));
                    return;
                }

                throw new CustomException('Error on update accounts in trigger UpdateNbContactsWithMailHelper : ' + ex.getCause() + ' Message: ' + ex.getMessage() + ' on Line: ' + ex.getLineNumber() + ' with userID ' + userinfo.getuserid());
            }
        }
    }
/*
    * Adjust "number of contacts with email" on account.Uses on delete and undelete contact event.
    * @param lst list of contacts deleted or undelete depends on which event.
    */
    public static void refreshNbContactsWithMailDeleteUndelete(List<Contact> lst){

        Set<ID> idAccounts = new Set<ID>();
        for(Contact cont : lst){
            idAccounts.add(cont.AccountId);
        }

        if (idAccounts.size() > 0 ){
            try{
                AggregateResult[] groupedResults = [SELECT COUNT(ID) NbCont, accountId
                FROM CONTACT
                WHERE ((AccountId IN :idAccounts) AND (Email != '') )
                GROUP BY AccountId ];

//store nb contacts relative to an account in a Map
                Map<ID, Integer> mapCounter = new Map<ID, Integer>();
                for (AggregateResult ar : groupedResults) {
                    mapCounter.put( (String) ar.get('accountId'), (Integer)ar.get('NbCont'));
                }

                List<Account> lstAccToUpdate = [SELECT ID, NumberofcontactswithEmail__c FROM ACCOUNT WHERE ID IN :mapCounter.keySet() ];
                for(Account acc: lstAccToUpdate){
                    if (mapCounter.containsKey(acc.ID))
                        acc.NumberofcontactswithEmail__c = mapCounter.get(acc.ID);

                }

                Boolean changed = idAccounts.removeAll(mapCounter.keySet()); //check for only one  contact(before event) on  account to initialize to zero
                if ( (changed && idAccounts.size() > 0) || (mapCounter.keySet().size() == 0 && idAccounts.size() > 0) ) {
                    List<Account> lstAcc = [SELECT ID, NumberofcontactswithEmail__c FROM ACCOUNT WHERE ID IN :idAccounts ];
                    for(Account acc: lstAcc){
                        acc.NumberofcontactswithEmail__c = 0;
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


}