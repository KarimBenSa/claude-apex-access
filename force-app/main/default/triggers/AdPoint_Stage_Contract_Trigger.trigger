/* Trigger to perform transition form AdPoint_Stage_Contract__c to 
 * SF Contract according to defined FieldMapping. */
trigger AdPoint_Stage_Contract_Trigger on AdPoint_Stage_Contract__c (before insert) {
	// temp SF Contract which is built from Stage Contract
	Contract tempContract;
    // List of SF Contracts which will be inserted to database
    list<Contract> listContracts = new list<Contract>();
    // Map representation of FieldMapping
    map<String, AdPoint_Field_Mapping__c> mapFieldMappingByString = AdPoint_Navigator.getSalesforceTableFieldMappings('AdPoint_Stage_Contract__c', 'Contract', true);
    // Map for searching StageContact by his AdPointId
    map<String, AdPoint_Stage_Contract__c> mapStageContractsByAdpointId = new map <String, AdPoint_Stage_Contract__c>();
    // Error handling variables
    String adminErrorMessage;
    map<String, AdPoint_Error__c> mapApErrorsByApID = new map<String, AdPoint_Error__c>();
    static final String Error_ObjectType	= 'AdPoint_Stage_Contract__c';
    static final String Error_Status		= 'Reported';
    static final String Error_StackTrace	= 'Adpoint_Stage_Contract_Trigger';

    // Loop all Stage objects to create SF objects according to defined FieldMapping
    for (AdPoint_Stage_Contract__c StageContract : Trigger.new ) {
    	tempContract = new Contract(AdPoint_Id__c = StageContract.AdPoint_Id__c);

    	// create map of all StageContracts be AdpointId
        mapStageContractsByAdpointId.put(StageContract.Adpoint_Id__c, StageContract);
    	
    	// setup SF Contract object according to defined FieldMapping
        for (String key : mapFieldMappingByString.keySet()) {
            try {
            	// special branch for TestCoverage
            	if ((System.Test.isRunningTest() == true) &&
            		(StageContract.Contract_Name__c == '##CCTest##_FMException')) {
            		// will throw exception for test purposes
            		tempContract.get('##CCTest##_NotExistingField');
            	} else {
            		tempContract.put(key, StageContract.get(mapFieldMappingByString.get(key).AdPoint_Stage_Object_Field__c));
            	} // else
            } // try
            // When an error occurs during mapping
            catch (Exception e){
                if (adminErrorMessage == null) {
                    adminErrorMessage = '';
                } // if
                
                // construct error message
                adminErrorMessage += 
                	Label.Err_During_Mapping + '(Contract) ' + key + ': ' + 
                	e.getMessage() + '\n' + 'Not entered value: ' + 
                	StageContract.get(mapFieldMappingByString.get(key).AdPoint_Stage_Object_Field__c) + '\n' + 
                	' Fix mapping: ' + URL.getSalesforceBaseUrl().toExternalForm() + '/' + 
                	mapFieldMappingByString.get(key).Id  + '\n\n';
            } // catch
        } // for
    	
        // Add tempContract to List for insert
        listContracts.add(tempContract);

        // Add error message to map for current Contract
        if(adminErrorMessage != null){
            mapApErrorsByApID.put(StageContract.AdPoint_Id__c, new AdPoint_Error__c(
            AdPoint_Id__c = StageContract.AdPoint_Id__c,
            Error_Message__c = Label.Err_During_Mapping + '\n' + adminErrorMessage,
            External_link_to_object__c = '',
            Fix_Url__c = '',
            Object_Type__c	= Error_ObjectType,
            Status__c		= Error_Status,
            Stack_Trace__c	= Error_StackTrace
            ));
            
            // clear error message after Error record was created 
            adminErrorMessage = '';
        } // if
    } // for

    // Upsert listContracts to database
    list<Database.UpsertResult> DBresults = Database.upsert(listContracts, Contract.Fields.AdPoint_Id__c, false);
        
    // Loop to create error records
    for (Integer i = 0; i < DBresults.size(); i++) {
        if (DBresults[i].isSuccess() == false) {
            for (Database.Error err : DBresults[i].getErrors()) {
                if (mapApErrorsByApID.get(listContracts[i].AdPoint_Id__c) != null) {
                    adminErrorMessage = 
                    	mapApErrorsByApID.get(listContracts[i].AdPoint_Id__c).Error_Message__c + 
                    	Label.Adpoint_Contract_Was_Not_Upserted + ' ' + 
                    	err.getMessage() + ' ->' + 
                    	String.valueOf(listContracts[i]);
                } else {
                	adminErrorMessage = 
                		Label.Adpoint_Contract_Was_Not_Upserted + ' ' + 
                		err.getMessage() + ' ->' + 
                		String.valueOf(listContracts[i]);
                } // else

                // Add error message to errrors map
                if (adminErrorMessage != null) {
                    mapApErrorsByApID.put(listContracts[i].AdPoint_Id__c, new AdPoint_Error__c(
                    AdPoint_Id__c = listContracts[i].AdPoint_Id__c,
                    Error_Message__c = adminErrorMessage + '\n' ,
                    External_link_to_object__c = '',
                    Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' +'apex/Adpoint_Contracts?accid=' + String.valueOf(listContracts[i].AccountId)+'&ContractID='+String.valueOf(listContracts[i].AdPoint_Id__c),
                    Object_Type__c	= Error_ObjectType,
                    Status__c		= Error_Status,
                    Stack_Trace__c	= Error_StackTrace
                    ));
                    
                    // clear error message after Error record was created 
                    adminErrorMessage = '';
                } // if
            } // for
        } // if
    } // for
    
    // if there are any errors, process them
    if (mapApErrorsByApID.isEmpty() == false){
    	// Insert error message to DB
    	insert mapApErrorsByApID.values();

    	// link Adpoint Adpoint Error to Stage Contracts
    	for (AdPoint_Error__c tmpError :mapApErrorsByApID.values()){
    		AdPoint_Stage_Contract__c tmp = mapStageContractsByAdpointId.get(tmpError.AdPoint_Id__c);
    		tmp.Unsuccessfully_copied_data__c = TRUE;
    		tmp.Error_from_Adpoint__c = mapApErrorsByApID.get(tmpError.AdPoint_Id__c).Id;
    	} // for
    } // if
}