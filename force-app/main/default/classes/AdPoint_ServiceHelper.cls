//################################################################
//# Helper class methods for Adpoint Service integration services
//# 
//# Lineup Systems , June 2013
//# 
//#
//# Version			Date 		Author			Comments
//#
//#	initial			24/6/13		Craig Steen		Initial version.
//# v1.4			06/8/13		Craig Steen		Remove Orders, Ads and Invoices
//#   											from this processing.
//#												These will be loaded via scheduled
//#		  										SSIS packages.
//#
//#					09/8/14		Maros Sitko		GetBatch method return isDataToProcess=false, when there is no account, contact or opps for sync
//#					10/3/16		Vladimir Nosian	Add new line related to Adpoint_Stage_Account_Relationship__c
//# 				25/9/18		Vladimir Nosian implements new stage object AdPoint_Stage_CustomField__c
public class AdPoint_ServiceHelper {
	public static final list<AdPoint_Field_Mapping__c> lstAccountRelationshipMapping = new list<AdPoint_Field_Mapping__c>([SELECT SalesForce_Object__c FROM AdPoint_Field_Mapping__c  WHERE AdPoint_Stage_Object__c = 'Adpoint_Stage_Account_Relationship__c' LIMIT 1]);
	public static final String AccountRelationshipObjectName = (lstAccountRelationshipMapping.size() > 0) ? lstAccountRelationshipMapping[0].SalesForce_Object__c : null;

    // michael.krivacek@lineup.com
	public static final list<AdPoint_Field_Mapping__c> lstAddressMapping = [SELECT SalesForce_Object__c FROM AdPoint_Field_Mapping__c WHERE AdPoint_Stage_Object__c = 'Adpoint_Stage_Address__c' LIMIT 1];
    public static final String AddressObjectName = (!lstAddressMapping.isEmpty()) ? lstAddressMapping[0].SalesForce_Object__c : null;
    
    //public static final list<Client_Agency_Relationship__c> listCAR = new list<Client_Agency_Relationship__c>();
	//public static final map<Id,set<Id>> mapAgencyIdByClient = new map<Id,set<Id>>();

	//#################################################################################
	//#
	//# PUBLIC METHODS
	//# 
	//#################################################################################
	
	public static Id generateInboundBatch(integer priority)
	{
		
		Id retval;
		Adpoint_Stage_Batch__c batch = CreateInboundBatch(3);
		if (batch!= null) retval = batch.Id;
		
		return retval;
			 
	}
	
	//#
	//# Generate an outbound batch of Accounts and Contacts
	//# For all records set to "Ready to sync".
	//# Move them into the staging tables and then set their
	//# "Ready to sync" flags back off.  
	//#
	public static Id generateOutboundBatch(integer priority, string accountId)
	{
		system.debug(LoggingLevel.Error, 'generateOutboundBatch start');
		Id  retval = null; 
		System.savepoint sp; 
		Adpoint_Stage_Batch__c batch;
			
		if (accountId == null && AdPoint_Navigator.getCountOfAccountsToSync() == 0)
		{
			return retval;
		}	
		system.debug(LoggingLevel.Error, 'generateOutboundBatch will do outboundBatch');
		try
		{
			batch= CreateOutBoundBatch(priority);
			String address;
			if (AddressObjectName != null) address = new AdPoint_sObjectHelper('Account').getPluralNameOfChildRelationShip(AddressObjectName);     

			//sp = database.setSavepoint(); // start a trans / rollback point
			Account[] accountsToExport = AdPoint_Navigator.getAccountDataForOutboundSync(accountId);
			Adpoint_Stage_Account__c[] stageAccs = CreateOutboundStagedAccounts(accountsToExport, batch.Id);
			Adpoint_Stage_Account_Relationship__c[] stageAccRelationships = CreateOutboundStagedAccountRelationships(accountsToExport, batch.Id);
			AdPoint_Stage_Contact__c[] stageCons = CreateOutboundStagedContacts(accountsToExport, batch.Id);
			AdPoint_Stage_Opportunity__c[] stageOpps = CreateOutboundStagedOpportunities(accountsToExport, batch.Id);
			AdPoint_Stage_CustomField__c[] stageCflds = CreateOutboundStagedCustomFields(accountsToExport, batch.Id, address);
			// michael.krivacek@lineup.com
            AdPoint_Stage_Address__c[] stageAdrs = CreateOutboundStagedAddresses(accountsToExport, batch.Id, address);
			
			sObject[] accsToUpdate = new sObject[]{};
			sObject[] consToUpdate = new sObject[]{};
			sObject[] oppsToUpdate = new sObject[]{};
			sObject[] addrsToUpdate = new sObject[]{};
			sObject[] errorsToInsert = new sObject[]{};
			map<string,string> stageFailureIds = new map<string,string>();
			
			batch.Status__c = 'Ready To Process';
			
			database.Saveresult[] rsAccs = database.insert(stageAccs,false);
			database.Saveresult[] rsCons = database.insert(stageCons,false);
			database.Saveresult[] rsOpps = database.insert(stageOpps,false);
			database.Saveresult[] rsCflds = database.insert(stageCflds,false);
			// michael.krivacek@lineup.com
			database.Saveresult[] rsAdrs = database.insert(stageAdrs, false);
			
			// connect relationship stage objects with Account stage objects
			connectRelationshipStageWithAccountStage(stageAccRelationships, stageAccs);
			database.Saveresult[] rsRelationships = database.insert(stageAccRelationships,false);
			
			//#
			//# Where there any problems inserting the Account or contact data?
			//# if so, create an Integration Error for them
			//#	
			integer loopid = 0;
			for (Database.SaveResult sr : rsAccs) {
			    if (!sr.isSuccess()) 
			    {				    	
			    	errorsToInsert.add(processErrorResult(sr, batch.Id, 'Account', stageAccs[loopId].SF_Account_Id__c));
			    	stageFailureIds.put(stageAccs[loopId].SF_Account_Id__c,stageAccs[loopId].SF_Account_Id__c);
			    }
			    loopid ++;
			}	
			loopid = 0;
			for (Database.SaveResult sr : rsRelationships) {
			    if (!sr.isSuccess()) 
			    {
			    	errorsToInsert.add(processErrorResult(sr, batch.Id, 'AdPoint_Stage_Account_Relationship__c',stageAccRelationships[loopId].Account_From_sfdc__c));
			    	if (!stageFailureIds.containsKey(stageAccRelationships[loopId].Account_From_sfdc__c)) 
			    		stageFailureIds.put(stageAccRelationships[loopId].Account_From_sfdc__c,stageAccRelationships[loopId].Account_From_sfdc__c);
			    }
			    loopid ++;
			}		
			loopid = 0;
			for (Database.SaveResult sr : rsCons) {
			    if (!sr.isSuccess()) 
			    {
			    	errorsToInsert.add(processErrorResult(sr, batch.Id, 'Contact',stagecons[loopId].SF_Contact_Id__c));
			    	stageFailureIds.put(stageCons[loopId].SF_Contact_Id__c,stagecons[loopId].SF_Contact_Id__c);
			    	if (!stageFailureIds.containsKey(stageCons[loopId].SF_Account_Id__c)) 
				    	stageFailureIds.put(stageCons[loopId].SF_Account_Id__c,stagecons[loopId].SF_Account_Id__c);
			    }
			    loopid ++;
			}
			loopid = 0;
			for (Database.SaveResult sr : rsOpps) {
			    if (!sr.isSuccess()) 
			    {
			    	errorsToInsert.add(processErrorResult(sr, batch.Id, 'Opportuntity',stageOpps[loopId].SF_Opportunity_Id__c));
			    	stageFailureIds.put(stageOpps[loopId].SF_Opportunity_Id__c,stageOpps[loopId].SF_Opportunity_Id__c);
				    if (!stageFailureIds.containsKey(stageOpps[loopId].SF_Account_Id__c)) 
				    	stageFailureIds.put(stageOpps[loopId].SF_Account_Id__c,stageOpps[loopId].SF_Account_Id__c);
			    }
			    loopid ++;
			}
			loopid = 0;
			for (Database.SaveResult sr : rsCflds) {
			    if (!sr.isSuccess()) 
			    {
			    	errorsToInsert.add(processErrorResult(sr, batch.Id, AdPoint_Util.MAP_SFDC_OBJ_BY_ADP_OBJ.get(stageCflds[loopId].apObjectType__c),stageCflds[loopId].SF_Record_Id__c));
					if (!stageFailureIds.containsKey(stageCflds[loopId].SF_Record_Id__c)) 
						stageFailureIds.put(stageCflds[loopId].SF_Record_Id__c,stageCflds[loopId].SF_Record_Id__c);
			    }
			    loopid ++;
			}
            // michael.krivacek@lineup.com
            loopid = 0;
            for (Database.SaveResult sr : rsAdrs) {
                if (!sr.isSuccess()) {
                    errorsToInsert.add(processErrorResult(sr, batch.Id, 'AdPoint_Address__c', stageAdrs[loopId].SF_Address_ID__c));
                    stageFailureIds.put(stageAdrs[loopId].SF_Address_ID__c, stageAdrs[loopId].SF_Address_ID__c);
                    if (!stageFailureIds.containsKey(stageAdrs[loopId].SF_Account_ID__c))
                    	stageFailureIds.put(stageAdrs[loopId].SF_Account_ID__c, stageAdrs[loopId].SF_Account_ID__c);
                }
                loopid ++;
            }   
            
			system.debug(LoggingLevel.Error, 'Errors to Insert: '+errorsToInsert);
			if (!errorsToInsert.isEmpty())
				Database.insert(errorsToInsert, false);
	
			//#
			//# Now update the account and contact objects and set the dirty flag off
			//#					
			for (Account a : accountsToExport)
			{
				//if (! stageFailureIds.containsKey(a.Id) && !a.IsDeleted )accsToUpdate.add(a);									
				if (! stageFailureIds.containsKey(a.Id)) accsToUpdate.add(a);

				try {
					for (Contact c : a.Contacts)
					{	
						//if (! stageFailureIds.containsKey(c.Id) && !c.IsDeleted) consToUpdate.add(c);
						if (! stageFailureIds.containsKey(c.Id)) consToUpdate.add(c);
					}					
				} catch (Exception e){System.debug(LoggingLevel.ERROR, e);}

				try {							
					for (Opportunity o : a.Opportunities)
					{	
						//if (! stageFailureIds.containsKey(o.Id) && !o.IsDeleted) oppsToUpdate.add(o);
						if (! stageFailureIds.containsKey(o.Id) ) oppsToUpdate.add(o);
					}
				} catch (Exception e){System.debug(LoggingLevel.ERROR, e);}

				if (address != null) {
					try {							
						for (sObject s : a.getSObjects(address))
						{	
							if (!stageFailureIds.containsKey((Id)s.get('Id'))) addrsToUpdate.add(s);
						}
					} catch (Exception e){System.debug(LoggingLevel.ERROR, e);}					
				}
			}		
			
			update batch;
			update accsToUpdate;
			update consToUpdate;
			update oppsToUpdate;
			update addrsToUpdate;

			retval = batch.id;
										
		}
		catch (exception ex)
		{
			//database.rollback(sp);
			if (batch != null) 
			{
				batch.Status__c = 'Processed';
				upsert batch;
				retval = batch.id;
			
				AdPoint_Integration_Error__c errLine = new AdPoint_Integration_Error__c();
				errLine.AdPoint_Integration_Batch__c = batch.id;
				errLine.Error_Info__c = 'Error building outbound batch: ' + ex;
				insert errLine;
			}
			
			
			throw new AdpointIntegrationServices.AdPointServiceException('Error building outbound batch: ' + ex);	
		}

		return retval;
	}

	//#
	//# trigger adpoint to process a batch immediately.
	//# this is a future "fire and forget" method
	//# so that we can decouple- page timeout issues
	//# if adpOint servers are running slowly
	//#
	
	@future
	public static void startSyncForBatch(id batchId)
	{
		//#
		//# Call Adpoint, and get adpoint to call
		//#
		//AdPointIntegrationServices.GetPendingSyncBatchById(batchId)
		//# LOAD DATA INTO ADPOINT
		//AdpointIntegrationServices.ConfirmBatch(syncBatch)
		//# And you're done.
	}
	
	
	//#
	//# Public method to get a batch and all related data by Batchid
	//#	
	public static AdpointIntegrationServices.OutboundSyncBatch getBatch(string batchId)
	{
		AdpointIntegrationServices.OutboundSyncBatch  retval = new AdpointIntegrationServices.OutboundSyncBatch();
		string batchFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Batch__c', false);
		Adpoint_Stage_Batch__c[] results = database.query('SELECT ' + batchFields+ '  from Adpoint_Stage_Batch__c where id = \'' + batchId + '\''); 
		if (results.isEmpty()) {	
			retval.Result = new  AdpointIntegrationServices.ServiceResult(false,'Batch Id not found');	
			retval.isDataToProcess = false;
		} else {
			Adpoint_Stage_Batch__c batch = results[0];

			string	accountFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Account__c', false);
			string	contactFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Contact__c', false);
			string	oppFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Opportunity__c', false);
			string	cfldFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('AdPoint_Stage_CustomField__c', false);
			// michael.krivacek@lineup.com
	        string  adrFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Address__c', false);
					
		//Adpoint_Stage_Batch__c batch = AdPoint_Navigator.getBatchById(batchId);
		//System.debug(loggingLevel.Error, 'direction: ' + batch.Integration_Directon__c); //2016-Oct-17 Alzbeta Sarnikova: commented line
		/*if (batch == null) 
		{	
			retval.Result = new  AdpointIntegrationServices.ServiceResult(false,'Batch Id not found');	
			retval.isDataToProcess = false;
		}
		else
		{*/
			retval.Result = new  AdpointIntegrationServices.ServiceResult(true,'');
			retval.StagedAccounts = getStageAccountsWithRelations(database.query('SELECT ' + accountFields+ '  from AdPoint_Stage_Account__c where AdPoint_Integration_Batch__c = \'' + batchId + '\''));
			retval.StagedContacts = database.query('SELECT ' + contactFields+ '  from AdPoint_Stage_Contact__c where AdPoint_Integration_Batch__c = \'' + batchId + '\'');
			retval.StagedOpportunities = database.query('SELECT ' + oppFields+ '  from AdPoint_Stage_Opportunity__c where AdPoint_Integration_Batch__c = \'' + batchId + '\'');
            retval.StagedCustomFields = database.query('SELECT ' + cfldFields+ '  from AdPoint_Stage_CustomField__c where AdPoint_Integration_Batch__c = \'' + batchId + '\'');
            // michael.krivacek@lineup.com
            retval.StagedAddresses = database.query('SELECT ' + adrFields + ' FROM AdPoint_Stage_Address__c WHERE AdPoint_Integration_Batch__c = \'' + batchId + '\' ORDER BY apCustomerId__c');  // Don't modify order!

			if(retval.StagedAccounts.isEmpty() && retval.StagedContacts.isEmpty() && retval.StagedOpportunities.isEmpty() && retval.StagedAddresses.isEmpty()){
				retVal.isDataToProcess = false;
			} else {
				retVal.isDataToProcess = true;
			}
			retval.StagedBatchHeader = batch;
			//batch.AdPoint_Stage_Accounts__r.clear();
			//batch.AdPoint_Stage_Contacts__r.clear();
			//batch.AdPoint_Stage_Opportunities__r.clear();
			// Maros Sitko we want delete batch with no data for synch
			if(!retval.isDataToProcess && batch.Integration_Directon__c == 'Outbound') {
				System.debug(LoggingLevel.Error, 'Delete batch');
				Database.delete([SELECT id FROM Adpoint_Stage_Batch__c WHERE Contains_Errors__c = false AND Total_Accounts_In_Batch__c = 0 AND Total_Contacts_In_Batch__c = 0 AND Total_Opportunities_In_Batch__c = 0 AND Id = :batchId],false);
			}	
		}
		
			
		return retval;
	}
		
	/**
	* Get Stage accounts with relationships
	*
	* @param list<AdPoint_Stage_Account__c> lstAccounts	list of Stage accounts for which we want get relationships
	* @return list of Stage accounts with relationships		
	*/
	private static list<AdPoint_Stage_Account__c> getStageAccountsWithRelations(list<AdPoint_Stage_Account__c> lstAccounts){
		list<AdPoint_Stage_Account__c> lstStageAccounts = new list<AdPoint_Stage_Account__c>();
		// get fields which we want select - all fields of objects
		String accountFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Account__c', false);
		String accountRelationshipFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('AdPoint_Stage_Account_Relationship__c', false);

		set<Id> accountIdForGetRealtionships = new set<Id>();
		// get Account ids if we need sync relationships, otherwise add stage account into result list
		for(AdPoint_Stage_Account__c objStageAcc : lstAccounts){
			if(objStageAcc.apAdpoint_Sync_Relationship__c){
				accountIdForGetRealtionships.add(objStageAcc.Id);
			} else {
				lstStageAccounts.add(objStageAcc);
			}
		}
		
		// select stage account include relationships
		String SOQL = 'SELECT ' + accountFields + ', (SELECT ' + accountRelationshipFields + ' FROM AdPoint_Stage_Account_Relationships_from__r) FROM AdPoint_Stage_Account__c WHERE Id IN :accountIdForGetRealtionships ';
		system.debug(LoggingLevel.Error, 'soql for relationships :' + SOQL);
		//List<AdPoint_Stage_Account__c> ListAccountsWithRelationships = Database.query(SOQL);
		lstStageAccounts.addAll((List<AdPoint_Stage_Account__c>)Database.query(SOQL));
		
		//debuging
		//system.debug(LoggingLevel.Error, lstStageAccounts);
		for(Adpoint_Stage_Account__c AdpointStageAcc : lstStageAccounts){
			if(AdpointStageAcc.AdPoint_Stage_Account_Relationships_from__r != null && AdpointStageAcc.AdPoint_Stage_Account_Relationships_from__r.size() > 0){
				system.debug(LoggingLevel.Error, AdpointStageAcc);
				system.debug(LoggingLevel.Error, AdpointStageAcc.AdPoint_Stage_Account_Relationships_from__r);
			} else {
				system.debug(LoggingLevel.Error, AdpointStageAcc);
				system.debug(LoggingLevel.Error, 'no relationships');
			}
		}
	
		return lstStageAccounts;
	}

	/**
	* Fction to check save result form DML operation and log error results
	*
	* @param aSaveResultToCheck
	* @return list of error objects
	*/
	public static List<sObject> checkSaveResult(database.SaveResult[] aSaveResultToCheck, Adpoint_Stage_Batch__c batch)
	{
		List<sObject> listOfResultErrObject = new List<sObject>();

		for (database.Saveresult sr : aSaveResultToCheck)
		{
			if(!sr.isSuccess())
			{
				log('### did not save ' + sr.getId());
				listOfResultErrObject.Add(processErrorResult(sr, batch.Id, ' ' , sr.getId()));
			}
		}
		return listOfResultErrObject;
	}

	//#
	//# UPDATE INBOUND OUTBOUND BATCH RECORDS AFTER BEING PROCESSED INTO ADPOINT
	//# OUTBOUND:
	//# set AdPoint IDs for newly inserted records and contains error status if required  
	//# INBOUND:
	//# insert the record into the stage, then map the records to the final SF objects
	//# such as Account or Opportunity
	//#
	public static void commitBatch(AdpointIntegrationServices.OutboundSyncBatch syncBatch)
	{		
		debugSyncBatch(syncBatch);
		
		//#
		//# Update the Batch
		//#
		List<sObject> objectListUpd = new List<sObject>();
		List<sObject> objectOrderHeaders = new List<sObject>();

		List<sObject> objectListIsrtAcc = new List<sObject>();
		List<sObject> objectListIsrtOpp = new List<sObject>();
		List<sObject> objectListIsrtCon = new List<sObject>();
		List<sObject> objectListIsrtCflds = new List<sObject>();
		// michael.krivacek@lineup.com
        List<sObject> objectListIsrtAdr = new List<sObject>();

		List<sObject> errObjectList = new List<sObject>();
		//map<string,ID> ordersByAdpointId = new map<string,Id>();

		//#
		//# get a refernce to the objects to update
		//#
		Adpoint_Stage_Batch__c batch = syncBatch.StagedBatchHeader;				
		Adpoint_Stage_Account__c[] accStages = (syncBatch.StagedAccounts != null) ? syncBatch.StagedAccounts : new Adpoint_Stage_Account__c[]{};
		AdPoint_Stage_Contact__c[] conStages = (syncBatch.StagedContacts != null) ? syncBatch.StagedContacts : new AdPoint_Stage_Contact__c[]{};
		AdPoint_Stage_Opportunity__c[] oppStages = (syncBatch.StagedOpportunities  != null) ? syncBatch.StagedOpportunities : new AdPoint_Stage_Opportunity__c[]{};
		AdPoint_Stage_CustomField__c[]	cfldStages = (syncBatch.StagedCustomFields  != null) ? syncBatch.StagedCustomFields : new AdPoint_Stage_CustomField__c[]{};
		//AdPoint_Stage_Order_Header__c[] ohStages = (syncBatch.StagedOrderHeaders  != null) ? syncBatch.StagedOrderHeaders: new AdPoint_Stage_Order_Header__c[]{};
		//AdPoint_Stage_Order_Line__c[] olStages = (syncBatch.StagedOrderLines  != null) ? syncBatch.StagedOrderLines: new AdPoint_Stage_Order_Line__c[]{};
		
        // michael.krivacek@lineup.com
        AdPoint_Stage_Address__c[] adrStages = (syncBatch.StagedAddresses != null) ? syncBatch.StagedAddresses : new AdPoint_Stage_Address__c[]{};

		//#
		//# add all of the objects to update to single sObjectList
		//# and set the batch status
		//#
		batch.Status__c = 'Processed';
		objectListUpd.add(batch);

		Set<String> setAccountParrentAdpointID = new Set<String>();
		for (Adpoint_Stage_Account__c acc : accStages) {
			if (// pass if field contained info about destination organisation is not defined in custom settings
					AdPoint_Settings.getSForgNameSyncField() == null
							// pass if field contained info about destination organisation is not populated
							|| acc.get(AdPoint_Settings.getSForgNameSyncField()) == null
							// pass if field contained info about destination eqals with organisation name
							|| acc.get(AdPoint_Settings.getSForgNameSyncField()) == AdPoint_Util.getOrgName()) {

				// populate set by account's adpoint id
				setAccountParrentAdpointID.add(acc.apID__c);

				// sort record to update or insert
				addRowToLists(acc,objectlistupd,objectListIsrtAcc);
			}
		}
		for (AdPoint_Stage_Contact__c con : conStages) {
			// find if master account records exist and if master account is for this org
			if (con.apCustomerId__c == null || setAccountParrentAdpointID.contains(con.apCustomerId__c)) {
				addRowToLists(con,objectlistupd,objectListIsrtCon);
			}
		}
		for (AdPoint_Stage_Opportunity__c opp: oppStages) {
			// find if master account records exist and if master account is for this org
			if (opp.apCustomerId__c == null || setAccountParrentAdpointID.contains(opp.apCustomerId__c)) {
				addRowToLists(opp,objectlistupd,objectListIsrtOpp);
			}
		}
		
		for (AdPoint_Stage_CustomField__c cfld : cfldStages) addRowToLists(cfld,objectListUpd,objectListIsrtCflds);
		//for (AdPoint_Stage_Order_Header__c oh: ohStages) objectOrderHeaders.add(oh);
		//for (AdPoint_Stage_Order_Line__c ol: olStages) addRowToLists(ol,objectListUpd,objectlistisrt); 
        // michael.krivacek@lineup.com
        for (AdPoint_Stage_Address__c adr: adrStages) addRowToLists(adr, objectListUpd, objectListIsrtAdr);
    
		//#
		//# Update the batch and all the records in one go (fail one, fail all)
		//#	
		try
		{
			//#
			//# Functions for orders
			//#
			/*
			database.Saveresult[] srsorders =  (batch.Integration_Directon__c == 'Inbound') ? database.insert(objectOrderHeaders,false) : database.update(objectOrderHeaders,false);
			for (sobject o: objectOrderHeaders)
			{
				AdPoint_Stage_Order_Header__c  oh = (AdPoint_Stage_Order_Header__c)o; 				
				if (!ordersByAdpointId.containsKey(oh.apId__c)) ordersByAdpointId.put(oh.apId__c,oh.id);
				 
			}

			Log('###### AdPoint Order Ids specified:' + ordersByAdpointId.values());

			for (AdPoint_Stage_Order_Line__c ol: olStages) 
			{
				if (ordersByAdpointId.containsKey(ol.apOrderId__c))
					ol.AdPoint_Stage_Order_Header__c = ordersByAdpointId.get(ol.apOrderId__c);
			
				Log('#### STAGE ORDER LINE' + ol);
			}			
			*/

			errObjectList.AddAll(checkSaveResult(database.update(objectListUpd,false), batch));
			errObjectList.AddAll(checkSaveResult(database.insert(objectListIsrtAcc,false), batch));
			errObjectList.AddAll(checkSaveResult(database.insert(objectListIsrtCon,false), batch));
			errObjectList.AddAll(checkSaveResult(database.insert(objectListIsrtOpp,false), batch));
			errObjectList.AddAll(checkSaveResult(database.insert(objectListIsrtCflds,false), batch));
			//srsisrt.addAll(srsorders);
            // michael.krivacek@lineup.com
            errObjectList.AddAll(checkSaveResult(database.insert(objectListIsrtAdr,false), batch));

			if (!errObjectList.isEmpty())
				Database.insert(errObjectList, false);
			
			//#
			//# Finally, call the @Future method to update the adpoint IDs on Accounts and contracts
			//# Using this to increase capacity.
			//#			
			if (syncBatch.StagedBatchHeader.Integration_Directon__c.tolowercase() == 'outbound') {
				UpdateAdPointIdsFromStage(syncBatch);				
			} else {
				UpdateSalesForceFromStage(syncBatch.StagedBatchHeader.Id);					
			}
			
			//#
			//# Finally, call a FUTURE method to clear down
			//# any old batches that have been created and have been processed
			//# successfully.
			//#
			AdPoint_ServiceHelper.clearDownBatches();
			
		}
		
		catch (Exception ex) 
		{
			//Log the disaster here
			try {
				AdPoint_Integration_Error__c errObj = processBatchException(ex, batch.Id);
				insert errObj;
			} 
			catch (Exception e2)
			{
				// swallow!
			}
			throw new AdpointIntegrationServices.AdPointServiceException('Problem committing batch ' + batch.id + ' Error: ' + ex.getStackTraceString() +';'+String.valueOf(ex.getLineNumber())+';'+ex );
		}
	}

	private static void addRowToLists(sObject row, list<sobject> updateList, list<sobject> insertList)
	{
		if (row.get('id') == null)  			 
		 	insertList.add(row);
		else
		 	updateList.add(row);
	}

	//#
	//# Functionality to find SF Ids for rows in a batch where only the Adpoint Id is specified
	//# We don't need to do this for order headers as we can use an external ID for those.
	//# DEPRICATED WITH TRIGGERS
	//#
	/*
	private static void setSFIdsOnStagedBatch(AdPointIntegrationServices.OutboundSyncBatch batch)
	{
		if (batch == null || batch.StagedBatchHeader.Integration_Directon__c.toLowercase() != 'inbound')
			return;
		
		
		map<string,string> AccountAdPointToSFMap = new map<string,string>();
		map<string,Contact> ContactAdPointToSFMap = new map<string,Contact>();
		map<string,Opportunity> OpportunityAdPointToSFMap = new map<string,Opportunity>();
		
		set<string> finalIds = new set<string>();
		finalIds.addAll(getAdPointIdsFromStagedObjects(batch.StagedAccounts));
		
		//#
		//# Also get the Account Ids for contacts and opps
		//#
		if (batch.StagedContacts!= null)
		{
			for (AdPoint_Stage_Contact__c sc: batch.StagedContacts) 
			 	if (sc.apCustomerId__c != null)  finalIds.add(sc.apCustomerId__c);		
		}	
		if (batch.StagedOpportunities != null)
		{
			for (AdPoint_Stage_Opportunity__c so: batch.StagedOpportunities) 
			 	if (so.apCustomerId__c != null)  finalIds.add(so.apCustomerId__c);			
		}	
		
		//#
		//# By now we have saved all of the ids
		//#		
		Account[] accounts = [select Id, AdPoint_id__c from Account where AdPoint_Id__c in :finalIds];		
		Contact[] contacts = [select Id, AdPoint_id__c , AccountId from Contact where AdPoint_Id__c in :getAdPointIdsFromStagedObjects(batch.StagedContacts)];
		Opportunity[] opps= [select Id, AdPoint_id__c , AccountId from Opportunity where AdPoint_Id__c in :getAdPointIdsFromStagedObjects(batch.StagedOpportunities)];
		
		for(Account a: accounts) AccountAdPointToSFMap.put(a.Adpoint_Id__c, a.id);
		for(Contact c: contacts) ContactAdPointToSFMap.put(c.Adpoint_Id__c, c);
		for(Opportunity o : opps) OpportunityAdPointToSFMap.put(o.Adpoint_Id__c, o);
		
		//#
		//# Link the accounts
		//#
		if (batch.StagedAccounts != null) 
		{
			for (Adpoint_Stage_Account__c a : batch.StagedAccounts)
			{
				if (AccountAdPointToSFMap.containsKey(a.apId__c) )
					a.SF_Account_Id__c = AccountAdPointToSFMap.get(a.apId__c);
			}
		}
		
		//#
		//# Link Contacts
		//#
		if (batch.StagedContacts != null)
		{
			for (AdPoint_Stage_Contact__c c : batch.StagedContacts)
			{
				if (ContactAdPointToSFMap.containsKey(c.apId__c) )
				{
					Contact co = ContactAdPointToSFMap.get(c.apId__c); 
					c.SF_Contact_Id__c = co.Id;
					if (AccountAdPointToSFMap.containsKey(c.apCustomerId__c ))
						c.SF_Account_Id__c = AccountAdPointToSFMap.get(c.apCustomerId__c);
				}
			}
		}

		//#
		//# Link Opps
		//#
		if (batch.StagedOpportunities != null)
		{
			for (AdPoint_Stage_Opportunity__c o : batch.StagedOpportunities)
			{
				if (OpportunityAdPointToSFMap.containsKey(o.apId__c) )
				{
					Opportunity opp = OpportunityAdPointToSFMap.get(o.apId__c);
					o.SF_Opportunity_Id__c = opp.Id;
					if (AccountAdPointToSFMap.containsKey(o.apCustomerId__c ))
						o.SF_Account_Id__c = AccountAdPointToSFMap.get(o.apCustomerId__c);
				
				}
			}
		}


		
	}
	*/



	//#
	//# Clear down old batches that have been processed without any errors.
	//# We can make it a future method so it doesn't use up our governor limits as 
	//# part of the transaction, and also increases the DML limits available to the
	//# the delete. 
	//# 
	@future
	public static void clearDownBatches()
	{
		Database.delete(AdPoint_Navigator.getBatchesToDelete(), false); 
	}

	
	
	//###########################################################################
	//# PRIVATE METHODS
	//#
	//###########################################################################
	//# CREATE AN INTEGRATION BATCH HEADER
	//###########################################################################
	private static Adpoint_Stage_Batch__c CreateOutBoundBatch(integer priority)
	{
		return CreateBatch(true,priority);
	}
	private static Adpoint_Stage_Batch__c CreateInboundBatch(integer priority)
	{
		return CreateBatch(false,priority);
	}
	//#
	//# Main method to create abatch header
	//#
	private static Adpoint_Stage_Batch__c CreateBatch(boolean isOutbound, integer priority)
	{
				
		Adpoint_Stage_Batch__c  batch = new Adpoint_Stage_Batch__c();
		
		if (priority > 5) priority = 5;
		if (priority < 1) priority = 1;
		
		batch.Integration_Directon__c = (isOutbound ? 'Outbound' : 'Inbound');
		batch.Status__c = 'New';
		batch.Priority__c = priority + '';
		
		insert batch;
		
		return batch;				
	} 


	//#
	//# Create Adpoint Stage Account records from the Accounts provided
	//#
	private static Adpoint_Stage_Account__c[] CreateOutboundStagedAccounts(Account[] accounts, id batchId)
	{
		Adpoint_Stage_Account__c[] retval = new Adpoint_Stage_Account__c[]{}; 
		map<string,string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings('Adpoint_Stage_Account__c', false);
		
		if (!fieldMapping.isEmpty() && !accounts.isEmpty()) {
			for(Account a: accounts)
			{
			
				Adpoint_Stage_Account__c newstage = new Adpoint_Stage_Account__c();
				newstage.AdPoint_Integration_Batch__c = batchId;
													
				for (string key : fieldMapping.keySet())
				{	

					try
					{					
						newstage.put(key,a.get(fieldMapping.get(key)));								
						a.AdPoint_Sync_Due__c = false;
					}
					catch (Exception e)
					{			
						//system.debug(LoggingLevel.ERROR, 'padol som tu'); //AS - zmazat
						a.AdPoint_Sync_Due__c = true;
						newstage.Contains_Errors__c = true;
						newstage.Error_Info__c = 'Error during mapping ' + key + ': ' +e.getMessage();
						
					}
				}
				
				if(AdPoint_Settings.getSForgNameSyncField() != null) {
					// setup SF org name
					newstage.put(AdPoint_Settings.getSForgNameSyncField(), UserInfo.getOrganizationName());
				}
				retval.add(newstage);
							
			}
		}
		return retval;
	}
		
	//#
	//# Create Adpoint Stage Account records from the Accounts provided
	//#
	private static Adpoint_Stage_Contact__c[] CreateOutboundStagedContacts(Account[] accounts, id batchId)
	{
				
		
		AdPoint_Stage_Contact__c[] retval = new AdPoint_Stage_Contact__c[]{}; 
		map<string,string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings('Adpoint_Stage_Contact__c', false);
		
		if (!fieldMapping.isEmpty() && !accounts.isEmpty()) {
			for(Account a : accounts)
			{
				try {
					for(Contact c : a.Contacts)
					{
						AdPoint_Stage_Contact__c newstage = new AdPoint_Stage_Contact__c();
						newstage.AdPoint_Integration_Batch__c = batchId;
						
						for (string key : fieldMapping.keySet())
						{

							try
							{
								newstage.put(key,c.get(fieldMapping.get(key)));														
								c.AdPoint_Sync_Due__c = false;
							}
							catch (Exception e)
							{ 
								c.AdPoint_Sync_Due__c = true;
								a.AdPoint_Sync_Due__c = true;
								newstage.Contains_Errors__c = true;
								newstage.Error_Info__c = 'Error during mapping ' + key + ' : ' +e.getMessage();
							}					
						}

						if(AdPoint_Settings.getSForgNameSyncField() != null) {
							// setup SF org name
							newstage.put(AdPoint_Settings.getSForgNameSyncField(), UserInfo.getOrganizationName());
						}
						retval.add(newstage);
					}	
				} catch (Exception e) {}
			}
		}
		return retval;
	}
	
	/**
	* Get relationships for accounts which need to be sync	
	*/
	private static AdPoint_Stage_Account_Relationship__c[] CreateOutboundStagedAccountRelationships(Account[] accounts, id batchId) {
		list<AdPoint_Stage_Account_Relationship__c> retval = new list<AdPoint_Stage_Account_Relationship__c>(); 
		//List<Adpoint_Stage_Account__c> listMissingStageAccounts = new List<Adpoint_Stage_Account__c>();
		if (AccountRelationshipObjectName != null && !accounts.isEmpty()) {
			map<string,string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings('AdPoint_Stage_Account_Relationship__c', false);
			map<string,string> fieldMappingAccount = AdPoint_Navigator.getStagingTableFieldMappings('AdPoint_Stage_Account__c', false);
			set<Id> setInvalidAccount = new set <Id>();
			map<Id,Id> mapRelation = new map<Id,Id>();
			String clientField = fieldMapping.get('Account_From_sfdc__c');
			String clientFieldRelation = clientField.replace('__c', '__r');
			String agencyField = fieldMapping.get('Account_To_sfdc__c');
			String agencyFieldRelation = agencyField.replace('__c', '__r');
			String accountAdpointIdField = fieldMappingAccount.get('apID__c');

			set<Id> setOfAccountIdforSyncRelationships = new set<Id>();
			for(Account a: accounts) {
				// only if we need sync relationships
				if(a.Adpoint_Sync_Relationship__c) {
					setOfAccountIdforSyncRelationships.add(a.Id);		
				}
			}

			String fieldsCSV = String.valueOf(fieldMapping.values());
			fieldsCSV = fieldsCSV.removeStart('(');
			fieldsCSV = fieldsCSV.removeEnd(')');
			
			String soqlForSelectRelationships = 'SELECT ' + fieldsCSV + ', '+clientFieldRelation+'.'+accountAdpointIdField+', '+agencyFieldRelation+'.'+accountAdpointIdField+' FROM ' + AccountRelationshipObjectName + ' WHERE ' + fieldMapping.get('Account_From_sfdc__c') + ' IN :setOfAccountIdforSyncRelationships AND ' + fieldMapping.get('Account_To_sfdc__c') + ' != null AND Relationship_Status__c = \'Active\''; 
			system.debug(LoggingLevel.ERROR, soqlForSelectRelationships);
			list<sObject> lstRelationships = Database.query(soqlForSelectRelationships);
			system.debug(LoggingLevel.ERROR, lstRelationships);
			AdPoint_Stage_Account_Relationship__c newStage;
			set<Id> setAccountNotSuccessMapped = new set<Id>();

			for(sObject objRelationship : lstRelationships) {
				newStage = new AdPoint_Stage_Account_Relationship__c();
				newstage.AdPoint_Integration_Batch__c = batchId;
				mapRelation.put((ID)objRelationship.get(agencyField),(ID)objRelationship.get(clientField));
				if(objRelationship.getSObject(clientFieldRelation).get(accountAdpointIdField) == null 
					|| objRelationship.getSObject(agencyFieldRelation).get(accountAdpointIdField) == null){
					setAccountNotSuccessMapped.add((Id)objRelationship.get(fieldMapping.get('Account_From_sfdc__c')));
				} else {
					newStage.Account_To_AdPoint_Id__c = (String)objRelationship.getSObject(agencyFieldRelation).get(accountAdpointIdField);
					for (string key : fieldMapping.keySet()) {	
		
						try {					
							newStage.put(key,objRelationship.get(fieldMapping.get(key)));								
						} catch (Exception e) {			
							setAccountNotSuccessMapped.add((Id)objRelationship.get(fieldMapping.get('Account_From_sfdc__c'))); // get SFDC of account which need to be sync again based on field which is mapped with stage field Account_From_sfdc__c
							newStage.Contains_Errors__c = true;
							newStage.Error_Info__c = 'Error during mapping ' + key + ': ' +e.getMessage();
							
						}
					}
					retval.add(newStage);
				}
			}
			for(Account acc: [Select Id,Validated_Account__c FROM Account WHERE id IN :mapRelation.keySet()]){
				if(acc.Validated_Account__c == FALSE){
					setInvalidAccount.add(mapRelation.get(acc.Id));
				}
			} 
			for(Account objAcct : accounts){
				if(setAccountNotSuccessMapped.contains(objAcct.Id)) {
					objAcct.AdPoint_Sync_Due__c = true;
					if(objAcct.Validated_Account__c == TRUE && !setInvalidAccount.contains(objAcct.Id)) {
						objAcct.Adpoint_Sync_Relationship__c = true;
					} else {
						objAcct.Adpoint_Sync_Relationship__c = false;
					}
				} else {
					objAcct.AdPoint_Sync_Due__c = false;
					objAcct.Adpoint_Sync_Relationship__c = false;
				}
			} 			
		}
		return retval;
	}
	
	/**
	* Populate Lookup to Stage Account from Stage Relationship object
	*/
	private static void connectRelationshipStageWithAccountStage(AdPoint_Stage_Account_Relationship__c[] stageRelationships, AdPoint_Stage_Account__c[] stageAccounts){
		Map<Id, Id> mapStageIdByAccountId = new Map<Id, Id>(); 
		for(AdPoint_Stage_Account__c objStageAcct : stageAccounts){
			mapStageIdByAccountId.put(objStageAcct.SF_Account_Id__c, objStageAcct.Id);
		}
		
		for(AdPoint_Stage_Account_Relationship__c objStageRelationship : stageRelationships){
			if(mapStageIdByAccountId.get(objStageRelationship.Account_From_sfdc__c) != null){
				objStageRelationship.Account_From_Stage__c = mapStageIdByAccountId.get(objStageRelationship.Account_From_sfdc__c);
			} else {
				objStageRelationship.Contains_Errors__c = true;
				objStageRelationship.Error_Info__c = 'Stage Account ' + objStageRelationship.Account_From_sfdc__c + 'was not found for this Realtionships. ' + objStageRelationship.Error_Info__c;
			}
			/*if(mapStageIdByAccountId.get(objStageRelationship.Account_To_sfdc__c) != null){
				objStageRelationship.Account_To_Stage__c = mapStageIdByAccountId.get(objStageRelationship.Account_To_sfdc__c);
			} else {
				objStageRelationship.Contains_Errors__c = true;
				objStageRelationship.Error_Info__c = 'Stage Account ' + objStageRelationship.Account_To_sfdc__c + ' was not found for this Realtionships. ' + objStageRelationship.Error_Info__c;
			}*/
		}
	}
		

	//#
	//# Create Staged Opportunies
	//#
	private static AdPoint_Stage_Opportunity__c[] CreateOutboundStagedOpportunities(Account[] accounts, id batchId)
	{
				
		
		AdPoint_Stage_Opportunity__c[] retval = new AdPoint_Stage_Opportunity__c[]{}; 
		map<string,string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings('Adpoint_Stage_Opportunity__c', false);
		
		if (!fieldMapping.isEmpty() && !accounts.isEmpty()) {
			for(Account a: accounts)
			{
				Map<Id, Contact> mapContactforOpp;
            	try {
					mapContactforOpp = new Map<Id, Contact>(a.Contacts);
				} catch(Exception e){}

				try {
					for(Opportunity o : a.Opportunities)
					{
						AdPoint_Stage_Opportunity__c newstage = new AdPoint_Stage_Opportunity__c();
						newstage.AdPoint_Integration_Batch__c = batchId;
						
						for (string key : fieldMapping.keySet())
						{

							try
							{
								newstage.put(key,o.get(fieldMapping.get(key)));														
								o.AdPoint_Sync_Due__c = false;				
							}
							catch (Exception e)
							{ 
								String error = 'Error during mapping ' + key + ' : ' +e.getMessage();
								o.AdPoint_Sync_Due__c = true;
								a.AdPoint_Sync_Due__c = true;
								newstage.Contains_Errors__c = true;
								if (mapContactforOpp != null && mapContactforOpp.containsKey((Id)o.get(fieldMapping.get('AdPoint_SalesForce_Contact_Id__c')))) {
									mapContactforOpp.get((Id)o.get(fieldMapping.get('AdPoint_SalesForce_Contact_Id__c'))).AdPoint_Sync_Due__c = true;
								} else {
									error += ' and relating contact was not loaded';
								}

								newstage.Error_Info__c = error;
							}					
						}
						if(AdPoint_Settings.getSForgNameSyncField() != null) {
							// setup SF org name
							newstage.put(AdPoint_Settings.getSForgNameSyncField(), UserInfo.getOrganizationName());
						}
						retval.add(newstage);
					}
				} catch(Exception e){}
			}			
		}

		return retval;
	}

    //#
    //# Create Staged Addresses
    //# michael.krivacek@lineup.com
    //#
    private static Adpoint_Stage_Address__c[] CreateOutboundStagedAddresses(Account[] accounts, id batchId, String address)
    {
        Adpoint_Stage_Address__c[] retval = new Adpoint_Stage_Address__c[]{};
  
        if (address != null && !accounts.isEmpty()) {        
            // get field mappings for addresses in stage object
            map<string, string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings('Adpoint_Stage_Address__c', false);
            
            // create stage object rows based on returned data from source object
            for (Account a: accounts) {
            	try {
	                for (sObject s : a.getSObjects(address)) {
	                    Adpoint_Stage_Address__c newstage = new Adpoint_Stage_Address__c();
	                    newstage.AdPoint_Integration_Batch__c = batchId;
	                    
	                    for (string key : fieldMapping.keySet())
	                    {
	                        try
	                        {
	                            newstage.put(key, s.get(fieldMapping.get(key)));
	                            s.put('AdPoint_Sync_Due__c', false);                          
	                        }
	                        catch (Exception e)
	                        { 
	                            s.put('AdPoint_Sync_Due__c', true);
	                            a.AdPoint_Sync_Due__c = true;
	                            newstage.Contains_Errors__c = true;
	                            newstage.Error_Info__c = 'Error during mapping ' + key + ' : ' + e.getMessage();
	                        }          
	                    }

	                    if(AdPoint_Settings.getSForgNameSyncField() != null) {
							// setup SF org name
							newstage.put(AdPoint_Settings.getSForgNameSyncField(), UserInfo.getOrganizationName());
						}		                    
	                    retval.add(newstage);
	                }		                		
	            } catch (Exception e){}
            }
        }
        return retval;
    } 

	//#
	//# Create Staged Opportunies
	//# todo 
	private static AdPoint_Stage_CustomField__c [] CreateOutboundStagedCustomFields(Account[] accounts, id batchId, String address)
	{
		AdPoint_Stage_CustomField__c[] retval = new AdPoint_Stage_CustomField__c[]{}; 

		map<string, map<string, string>> fieldMapping = AdPoint_Navigator.getStagingTableForStageCustomFields(false);
		map<string,string> oppMapping = AdPoint_Navigator.getSFDCTableFieldMappings('AdPoint_Stage_Opportunity__c',false);

		if (!fieldMapping.isEmpty() && !accounts.isEmpty()) {
			AdPoint_sObjectHelper acctObjHelper = new AdPoint_sObjectHelper('Account');
			AdPoint_sObjectHelper conObjHelper = new AdPoint_sObjectHelper('Contact');
			AdPoint_sObjectHelper oppObjHelper = new AdPoint_sObjectHelper('Opportunity');
			AdPoint_sObjectHelper addrObjHelper;
			if (address != null)
				addrObjHelper = new AdPoint_sObjectHelper(AddressObjectName);

			for(Account a: accounts)
			{
				Map<Id, Contact> mapContactforOpp;
				AdPoint_Stage_CustomField__c newstage;

				if (fieldMapping.containsKey('Account')) {
					system.debug(fieldMapping.get('Account').keySet());
					for (string key : fieldMapping.get('Account').keySet())
					{	
						newstage = new AdPoint_Stage_CustomField__c();
						try
						{
							newstage.AdPoint_Integration_Batch__c = batchId;
							newstage.SF_Record_Id__c = a.Id;
							newstage.apRecordId__c = a.AdPoint_Id__c;					
							newstage.apName__c = key;
							newstage.apObjectType__c = AdPoint_Util.MAP_ADP_OBJ_BY_SFDC_OBJ.get('Account');
							newstage.apValue__c = a.get(fieldMapping.get('Account').get(key)) == null ? '' : String.valueOf(a.get(fieldMapping.get('Account').get(key)));
							newstage.apDataType__c = acctObjHelper.getFieldSoapType(fieldMapping.get('Account').get(key));						
						}
						catch (Exception e)
						{			
							a.AdPoint_Sync_Due__c = true;
							newstage.Contains_Errors__c = true;
							newstage.Error_Info__c = 'Error during mapping ' + key + ': ' +e.getMessage();
							
						}
						retval.add(newstage);
						system.debug(newstage);			
					}
					system.debug(retval.size());			
				}								

				if (fieldMapping.containsKey('Contact')) {
					try {
						mapContactforOpp = new Map<Id, Contact>(a.Contacts);
						for(Contact c : a.Contacts)
						{	
							for (string key : fieldMapping.get('Contact').keySet())
							{
								newstage = new AdPoint_Stage_CustomField__c();
								try
								{
									newstage.AdPoint_Integration_Batch__c = batchId;
									newstage.SF_Record_Id__c = c.Id;
									newstage.apRecordId__c = c.AdPoint_Id__c;					
									newstage.apName__c = key;
									newstage.apObjectType__c = AdPoint_Util.MAP_ADP_OBJ_BY_SFDC_OBJ.get('Contact');
									newstage.apValue__c =  c.get(fieldMapping.get('Contact').get(key)) == null ? '' : String.valueOf(c.get(fieldMapping.get('Contact').get(key)));
									newstage.apDataType__c = conObjHelper.getFieldSoapType(fieldMapping.get('Contact').get(key));													
								}
								catch (Exception e)
								{ 
									c.AdPoint_Sync_Due__c = true;
									a.AdPoint_Sync_Due__c = true;
									newstage.Contains_Errors__c = true;
									newstage.Error_Info__c = 'Error during mapping ' + key + ' : ' +e.getMessage();
								}
								retval.add(newstage);					
							}
						}	
					} catch (Exception e) {}
				}
				if (fieldMapping.containsKey('Opportunity')) {
					try {
						for(Opportunity o : a.Opportunities)
						{	
							for (string key : fieldMapping.get('Opportunity').keySet())
							{
								newstage = new AdPoint_Stage_CustomField__c();
								try
								{
									newstage.AdPoint_Integration_Batch__c = batchId;
									newstage.SF_Record_Id__c = o.Id;
									newstage.apRecordId__c = o.AdPoint_Id__c;					
									newstage.apName__c = key;
									newstage.apObjectType__c = AdPoint_Util.MAP_ADP_OBJ_BY_SFDC_OBJ.get('Opportunity');
									newstage.apValue__c = o.get(fieldMapping.get('Opportunity').get(key)) == null ? '' : String.valueOf(o.get(fieldMapping.get('Opportunity').get(key)));
									newstage.apDataType__c = oppObjHelper.getFieldSoapType(fieldMapping.get('Opportunity').get(key));													
								}
								catch (Exception e)
								{ 
									String error = 'Error during mapping ' + key + ' : ' +e.getMessage();
									o.AdPoint_Sync_Due__c = true;
									a.AdPoint_Sync_Due__c = true;
									if (oppMapping.containsKey('AdPoint_SalesForce_Contact_Id__c')) {
										if (o.get(oppMapping.get('AdPoint_SalesForce_Contact_Id__c')) != null) {
											if (mapContactforOpp != null && mapContactforOpp.containsKey((Id)o.get(oppMapping.get('AdPoint_SalesForce_Contact_Id__c')))) {
												mapContactforOpp.get((Id)o.get(oppMapping.get('AdPoint_SalesForce_Contact_Id__c'))).AdPoint_Sync_Due__c = true;
											} else {
												error += ' and relating contact was not loaded';
											}
										}							
									}
									newstage.Contains_Errors__c = true;
									newstage.Error_Info__c = error;
								}
								retval.add(newstage);					
							}
						}
					} catch(Exception e){}
				}

				if (address != null && fieldMapping.containsKey(AddressObjectName)) {
                	try {
		                for (sObject s : a.getSObjects(address)) {
		                    for (string key : fieldMapping.get(AddressObjectName).keySet())
		                    {
		                    	newstage = new AdPoint_Stage_CustomField__c();		                    
		                        try
		                        {
		                            newstage.AdPoint_Integration_Batch__c = batchId;
									newstage.SF_Record_Id__c = (String)s.get('Id');
									newstage.apRecordId__c = (String)s.get('AdPoint_Id__c');					
									newstage.apName__c = key;
									newstage.apObjectType__c = AdPoint_Util.MAP_ADP_OBJ_BY_SFDC_OBJ.get(AddressObjectName);
									newstage.apValue__c = s.get(fieldMapping.get(AddressObjectName).get(key)) == null ? '' : String.valueOf(s.get(fieldMapping.get(AddressObjectName).get(key)));
									newstage.apDataType__c = addrObjHelper.getFieldSoapType(fieldMapping.get(AddressObjectName).get(key));                           
		                        }
		                        catch (Exception e)
		                        { 
		                            a.AdPoint_Sync_Due__c = true;
		                            s.put('AdPoint_Sync_Due__c', true);
		                            newstage.Contains_Errors__c = true;
		                            newstage.Error_Info__c = 'Error during mapping ' + key + ' : ' + e.getMessage();
		                        }
		                        retval.add(newstage);          
		                    }
		                }		                		
		            } catch (Exception e){}				
				}
			}			
		}
		system.debug(LoggingLevel.ERROR, retval);
		return retval;
	} 	
	
	//#
	//#  method to take the values from the staged tables and update the
	//# account and Contact Objects
	//#
	//@future
	@TestVisible private static void UpdateAdPointIdsFromStage(string batchId)
	{
		AdpointIntegrationServices.OutboundSyncBatch syncBatch = getBatch(batchId);
		UpdateAdPointIdsFromStage(syncBatch);
	}
	
	
	//#
	//# Load data from the stagiong tables INTO salesforce
	//# So when we call this, we've already created the batches in the tables
	//# and saved them.
	//#	
	//@future
	private static void UpdateSalesForceFromStage(string batchId)
	{
		
		AdpointIntegrationServices.OutboundSyncBatch syncBatch = getBatch(batchid);

		if (syncBatch == null)
			return;
		
		log('##### Updating Sales Force From Stage');
		debugSyncBatch(syncBatch);

		//#
		//# Set the SF Ids if we'r updating
		//#
		Adpoint_Stage_Batch__c batch = syncBatch.StagedBatchHeader;				
		Adpoint_Stage_Account__c[] accStages = (syncBatch.StagedAccounts != null) ? syncBatch.StagedAccounts : new Adpoint_Stage_Account__c[]{};
		AdPoint_Stage_Contact__c[] conStages = (syncBatch.StagedContacts != null) ? syncBatch.StagedContacts : new AdPoint_Stage_Contact__c[]{};
		AdPoint_Stage_Opportunity__c[] oppStages = (syncBatch.StagedOpportunities  != null) ? syncBatch.StagedOpportunities : new AdPoint_Stage_Opportunity__c[]{};
		//AdPoint_Stage_Order_Header__c[] ohStages = (syncBatch.StagedOrderHeaders  != null) ? syncBatch.StagedOrderHeaders: new AdPoint_Stage_Order_Header__c[]{};
		//AdPoint_Stage_Order_Line__c[] olStages = (syncBatch.StagedOrderLines  != null) ? syncBatch.StagedOrderLines: new AdPoint_Stage_Order_Line__c[]{};	
		AdPoint_Stage_Address__c[] adrStages = (syncBatch.StagedAddresses != null) ? syncBatch.StagedAddresses : new AdPoint_Stage_Address__c[]{};
		AdPoint_Stage_CustomField__c[]	cfldStages = (syncBatch.StagedCustomFields  != null) ? syncBatch.StagedCustomFields : new AdPoint_Stage_CustomField__c[]{};
		
		try
		{
			// generate map of stage sobject contained adpoint id, sfdc id and sync due.
			map<id,sObject> recsToUpdate = getExistingSFObjectsForStage(accStages, conStages, oppStages ,adrStages);
			Map<String, List<AdPoint_Stage_CustomField__c>> mapCustomFieldsByIds = getMapCustomFieldsForInbound(cfldStages);

			List<sObject> lstParentsToInsert = new List<sObject>();
			List<sObject> lstObjToInsert = new List<sObject>();
			List<sObject> lstObjToUpdate = new List<sObject>();

			Database.SaveResult[] lstSaveResult = new List<Database.SaveResult>();

			map<string,string> parentSfdcIdMapByAdpId = new map<string,string>();

			for (AdPoint_Stage_Account__c  a : accStages) 
			{
				if (a.SF_Account_ID__c != null && !parentSfdcIdMapByAdpId.containsKey(a.apId__c))
					parentSfdcIdMapByAdpId.put(a.ApId__c, a.SF_Account_ID__c);
			}

			//#
			//# Save Accounts so we have the IDs for Contacts and Opps
			//#
			CreateInboundSFRecordsFromStage(accStages,'Adpoint_Stage_Account__c', 'Account', recsToUpdate, parentSfdcIdMapByAdpId, mapCustomFieldsByIds, lstParentsToInsert, lstObjToUpdate) ;
			if (!lstParentsToInsert.isEmpty()) {
				lstSaveResult.addAll(database.insert(lstParentsToInsert,false));
				for (Integer i = 0; i < lstSaveResult.size(); i++) {
					if (lstSaveResult[i].isSuccess()) {
						parentSfdcIdMapByAdpId.put((String)lstParentsToInsert[i].get('AdPoint_id__c'), (String)lstSaveResult[i].getId());
					}
				} 		
			}
			// for shure
			parentSfdcIdMapByAdpId.remove(null);

			//### TO DO Set the Contact's Account ID if it's in this Account Id map above!!
			//#
			//# Save Contacts so opps can use them
			//#
			CreateInboundSFRecordsFromStage(conStages,'Adpoint_Stage_Contact__c', 'Contact', recsToUpdate, parentSfdcIdMapByAdpId, mapCustomFieldsByIds, lstObjToInsert, lstObjToUpdate) ;		

			//#
			//# Save the opportunities
			//#	
			//### TO DO Set the Opps's Account ID if it's in this Account Id map above!!
			CreateInboundSFRecordsFromStage(oppStages,'AdPoint_Stage_Opportunity__c', 'Opportunity', recsToUpdate, parentSfdcIdMapByAdpId, mapCustomFieldsByIds, lstObjToInsert, lstObjToUpdate) ;				

			//# ORDER STUFF DEPRECATED
			//list<Adpoint_Order_Header__c> orders  = CreateInboundSFRecordsFromStage(accStages,'AdPoint_Stage_Order_Header__c', 'AdPoint_Order_Header__c') ;
			//list<AdPoint_Order_Line__c> orderlines  = CreateInboundSFRecordsFromStage(accStages,'AdPoint_Stage_Order_Line__c', 'AdPoint_Order_Line__c') ;			
			//#
			//# Solid cas from sObject to string type
			//#
			/*
			Adpoint_Order_Header__c[] hdrsToUpdate = new Adpoint_Order_Header__c[]{};
			hdrsToUpdate.addall(orders);
			AdPoint_Order_Line__c[] linesToUpdate = new AdPoint_Order_Line__c[]{};
			linesToUpdate.addall(orderlines);
			log('about to upsert headers ' + hdrsToUpdate.size());
			insert hdrsToUpdate;
			insert linesToUpdate;
			*/
			//database.UpsertResult[] rsOrders = database.upsert(hdrsToUpdate,Adpoint_Order_Header__c.Fields.AdPoint_id__c, false);
			//log('about to upsert lines');
			//database.UpsertResult[] rsLines = database.upsert(linesToUpdate,AdPoint_Order_Line__c.Fields.AdPoint_id__c,false);

			//#
			//# Save Address so account can use them
			//#
			if (AddressObjectName != null)
				CreateInboundSFRecordsFromStage(adrStages,'AdPoint_Stage_Address__c', AddressObjectName, recsToUpdate, parentSfdcIdMapByAdpId, mapCustomFieldsByIds, lstObjToInsert, lstObjToUpdate);

			//#
			//# Link Contact, Account and Opp items from their AdPoint Id to their SF ID
			//#	We don't need to do this for 
			//# 

			batch.Status__c = 'Processed';
			update batch;
		
			//#
			//# Now set the SF Ids For the ones we have just inserted (link them back to the batch)
			//#	
			//log('Setting Ids on staged batch');
			//setSFIdsOnStagedBatch(syncBatch);
			lstObjToUpdate.addAll((List<sObject>)accStages);
			lstObjToUpdate.addAll((List<sObject>)conStages);
			lstObjToUpdate.addAll((List<sObject>)oppStages);			
			lstObjToUpdate.addAll((List<sObject>)adrStages);
			lstObjToUpdate.addAll((List<sObject>)cfldStages);

			if (!lstObjToInsert.isEmpty())
				lstSaveResult.addAll(database.insert(lstObjToInsert,false));
			if (!lstObjToUpdate.isEmpty())
				lstSaveResult.addAll(database.update(lstObjToUpdate,false));
			
			list<sobject> errorsToInsert= new sObject[]{};
			Integer INSERT_SIZE = lstParentsToInsert.size() + lstObjToInsert.size();
			for (Integer i = 0; i < lstSaveResult.size(); i++) 
			{
			    if (!lstSaveResult[i].isSuccess()) 
			    {
			    	log('##### inbound error' + lstSaveResult[i]);	
			    	errorsToInsert.add(
			    		processErrorResult(
			    			lstSaveResult[i],
			    			batch.Id,
			    			(i < lstParentsToInsert.size() ? lstParentsToInsert[i].getSObjectType().getDescribe().getLabel():
			    			 i < lstObjToInsert.size() ? lstObjToInsert[i].getSObjectType().getDescribe().getLabel():
			    			 lstObjToUpdate[i].getSObjectType().getDescribe().getLabel()),
			    			(i < INSERT_SIZE ? null : (Id)lstObjToUpdate[i].get('Id'))
			    		)
			    	);
			    }
			}
				
			log('#####inserting errors' + errorsToInsert.Size());
			if (!errorsToInsert.isEmpty())
				Database.insert(errorsToInsert, false);
	
		}
		catch (Exception ex)
		{
	
			log('#####thown exception' + ex);
			
			if (batch != null) 
			{
				batch.Status__c = 'Processed';
				upsert batch;
			
				AdPoint_Integration_Error__c errLine = new AdPoint_Integration_Error__c();
				errLine.AdPoint_Integration_Batch__c = batch.id;
				errLine.Error_Info__c = 'Error processing inbound batch: ' + ex;
				insert errLine;
			}
			
			throw new AdpointIntegrationServices.AdPointServiceException('Error processing inbound batch: ' + ex);
		}
	}


	//#
	//# Create / update records in the main SF objects from the stage objects 
	//#	
	private static void CreateInboundSFRecordsFromStage(sobject[] stageObjects, string stageSObjectName, string sfTargetObjectType, map<id,sObject> objsToUpdate, map<string,string> parentSfdcIdMapByAdpId, Map<String, List<AdPoint_Stage_CustomField__c>> mapCustomFieldsByIds, List<sObject> lstToInsert, List<sObject> lstToUpdate)
	{
		log('##### mapping inbound staged objects ' +stageSObjectName + ' - ' + stageObjects.size() );
		if (!stageObjects.isEmpty()) {
			map<string,string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings(stageSObjectName, true);
			map<string,string> customFieldMapping = AdPoint_Navigator.getStagingTableForStageCustomFields(sfTargetObjectType, true);
			AdPoint_sObjectHelper sHelper = new AdPoint_sObjectHelper(sfTargetObjectType);

			String accountReferenceField;
			String sfdcIdonStage;

			if (sfTargetObjectType == 'Account')
				sfdcIdonStage = 'SF_Account_ID__c';
			else if (sfTargetObjectType == 'Contact') {
				sfdcIdonStage = 'SF_Contact_ID__c';
				accountReferenceField = 'AccountId';
			}
			else if (sfTargetObjectType == 'Opportunity') {
				sfdcIdonStage = 'SF_Opportunity_ID__c';
				accountReferenceField = 'AccountId';
			}
			else if (AddressObjectName != null && sfTargetObjectType == AddressObjectName) {
				sfdcIdonStage = 'SF_Address_ID__c';
				accountReferenceField = sHelper.getReferencedFieldName('Account');
			}

			for (sObject o : stageObjects)
			{		
				Boolean existId = false;
				sObject newsObj;
				List<AdPoint_Stage_CustomField__c> lstCustomFields = mapCustomFieldsByIds.get((String)o.get('apId__c'));
				if (objsToUpdate.containskey((id)o.get(sfdcIdonStage))) {
					existId = true;
					newsObj = objsToUpdate.get((id)o.get(sfdcIdonStage));
				} else {						
				 	newsObj = sHelper.getNewSobjectInstance();
				}

				Log('>>>> object is :' + newsObj);
				Log('>>>> INBOUND MAPPING OF :' + sfTargetObjectType);
				
				string stageField = '';	
				try
				{		
					for( string s : fieldMapping.keySet())
					{
						stageField  = s;
						string targetField =fieldMapping.get(stageField); 
				 		Log('>>>> INBOUND MAPPING:' + targetField + ' With '+ stageField);
				 		Log('>>>> Setting:' + targetField + ' To ' + o.get(stageField));				 		
				 		
				 		newsObj.put(targetField,o.get(stageField));
					}
					//newsObj.create();

					if (accountReferenceField != null) {
						if (existId == false || sHelper.isUpdateable(accountReferenceField)) {
							stageField = 'apCustomerId__c';
							Log('>>>> INBOUND:' + stageField +' With '+ accountReferenceField);
					 		Log('>>>> Setting:' + stageField + ' To ' + o.get(stageField));
					 		Log('>>>> Setting:' + accountReferenceField + ' To ' + parentSfdcIdMapByAdpId.get((String)o.get(stageField)));
							if (newsObj.get(accountReferenceField) == null) {
								newsObj.put(accountReferenceField, parentSfdcIdMapByAdpId.get((String)o.get(stageField)));   				
							}
						}
						else if (existId && objsToUpdate.get((id)o.get(sfdcIdonStage)).get(accountReferenceField) != parentSfdcIdMapByAdpId.get((String)o.get(stageField))) {
							o.put('Contains_Errors__c', true);
							o.put('Error_Info__c',
								'Error during building of inbound SFDC object: '+accountReferenceField+' cannot be changed. from: '
								+objsToUpdate.get((id)o.get(sfdcIdonStage)).get(accountReferenceField)
								+' to '+parentSfdcIdMapByAdpId.get((String)o.get(stageField)));
						}
					}

					// generate custom fields
					if (lstCustomFields != null && customFieldMapping != null)
					{
						for (AdPoint_Stage_CustomField__c cf : lstCustomFields)
						{
							stageField = cf.apName__c;
							if (customFieldMapping.containsKey(stageField)) {
								string targetField =customFieldMapping.get(stageField); 
						 		Log('>>>> INBOUND CUSTOM FIELD:' + targetField + ' With '+ stageField);
						 		Log('>>>> Setting:' + targetField + ' To ' + cf.get('apValue__c'));				 		
						 		newsObj.put(targetField, convertFromString(cf.get('apValue__c'), sHelper.getFieldSoapType(targetField)));								
					 		} else {
								cf.Contains_Errors__c = true;
								cf.Error_Info__c = 'Error during mapping: not exist mapping for this custom field';
								Log('>>>> INBOUND CUSTOM FIELD ERROR: ' + cf);
								Log('>>>> INBOUND CUSTOM FIELD ERROR STAGE FIELD: ' + stageField);
								Log('>>>> INBOUND CUSTOM FIELD ERROR MAPPING: ' + customFieldMapping.keySet());						 			
					 		}
						}
					}				

					if (existId) {
						lstToUpdate.add(newsObj);
					} else {
						lstToInsert.add(newsObj);
					}
				}
				catch (Exception e)
				{
					o.put('Contains_Errors__c', true);
					o.put('Error_Info__c','Error during mapping ' + stageField + ' : ' + e.getMessage());
				}
			}
		}
	}

	private static Object convertFromString(Object value, String soaptype) {
		if (value != null && String.isNotBlank((String)value)) {
			switch on soaptype {
				when 'INTEGER' {
					return Integer.valueOf(String.valueOf(value));
				}
				when 'DOUBLE' {
					return Double.valueOf(String.valueOf(value));
				}
				when 'DATE' {
					return Date.valueOf(String.valueOf(value));
				}
				when 'DATETIME' {
					return DateTime.valueOf(String.valueOf(value));
				}
				when 'BOOLEAN' {
					return Boolean.valueOf(String.valueOf(value));
				}
				when 'ID' {
					return Id.valueOf(String.valueOf(value));
				}
				when 'BASE64BINARY' {
					return Blob.valueOf(String.valueOf(value));
				}
			}			
		} else {
			value = null;
		}
		return value;
	}	
	
	
	//#
	//# Build a list of AdPoint Ids for a specified sObject list
	//#
	@TestVisible private static list<string> getAdPointIdsFromSObjects(list<sobject> objects)
	{
		list<string> retval = new list<string>();
		for (sObject o : objects) retval.add(string.valueOf( o.get('AdPoint_Id__c')));
		
		return retval;
		 
	}
	
	//#
	//# Build a list of APiDs Ids for a specified staging sObject list
	//#
	@TestVisible private static list<string> getAdPointIdsFromStagedObjects(list<sobject> objects)
	{
		list<string> retval = new list<string>();
		
		if (objects != null)
		{
			for (sObject o : objects) 
				retval.add(string.valueOf( o.get('apID__c')));
		}
		return retval;
		 
	}

	
	private static void UpdateAdPointIdsFromStage(AdpointIntegrationServices.OutboundSyncBatch syncBatch)
	{
//		system.savepoint sp = new database.setSavePoint();
		if (syncBatch == null)
			return;

		map<Id,sObject> stageSFidToMap = new map<Id,sObject>();

		map<Id, Account> mapAccountsToUpdate = new map<Id, Account>();
		map<Id, Contact> mapContactsToUpdate = new map<Id, Contact>();

		List<sObject> objectsToUpdate = new List<sObject>();

		map<string,string> mapAdpIdbBySFId = new map<string,string>();	
		
		if (syncBatch.StagedAccounts != null && !syncBatch.StagedAccounts.isEmpty())
		{
			//# Map of staged accounts by SFID
			for (Adpoint_Stage_Account__c a : syncBatch.StagedAccounts) 
			{
				if (a.SF_Account_Id__c != null) {
					if (string.isNotBlank(a.apID__c))
					{
						mapAdpIdbBySFId.put(a.SF_Account_Id__c, a.apID__c);
						stageSFidToMap.put(a.SF_Account_Id__c, a);
					} else if(a.Contains_Errors__c == false) {
						mapAccountsToUpdate.put(a.SF_Account_Id__c, new Account(Id = a.SF_Account_Id__c, AdPoint_Sync_Due__c = true));
						stageSFidToMap.put(a.SF_Account_Id__c, a);
					}					
				}
			}

			for (account a : AdPoint_Navigator.getAccountsAndAdPointIds(new List<String>(mapAdpIdbBySFId.keyset())))
			{
				a.AdPoint_Id__c = mapAdpIdbBySFId.get(a.id);
				mapAccountsToUpdate.put(a.Id, a);
			}
		}

		if (syncBatch.StagedContacts != null && !syncBatch.StagedContacts.isEmpty())
		{
			mapAdpIdbBySFId = new map<string,string>();
			//# map of stages contacts by SF ID
			for (AdPoint_Stage_Contact__c c : syncBatch.StagedContacts) 
			{
				if (c.SF_Contact_Id__c != null) {
					if (string.isNotBlank(c.apID__c))
					{
						mapAdpIdbBySFId.put(c.SF_Contact_Id__c, c.apID__c);
						stageSFidToMap.put(c.SF_Contact_Id__c, c);
					} else if(c.Contains_Errors__c == false && c.SF_Account_id__c != null) {
						// check accounts added above
						if (mapAccountsToUpdate.containsKey(c.SF_Account_Id__c))
							mapAccountsToUpdate.get(c.SF_Account_Id__c).AdPoint_Sync_Due__c = true;
						else
							mapAccountsToUpdate.put(c.SF_Account_Id__c, new Account(Id = c.SF_Account_id__c, AdPoint_Sync_Due__c = true));

						mapContactsToUpdate.put(c.SF_Contact_Id__c, new Contact(Id = c.SF_Contact_Id__c, AdPoint_Sync_Due__c = true));
						stageSFidToMap.put(c.SF_Contact_Id__c, c);
					}					
				}		
			}
					
			for (Contact c : AdPoint_Navigator.getContactAndAdPointIds(new List<String>(mapAdpIdbBySFId.keyset())))
			{
				c.AdPoint_Id__c = mapAdpIdbBySFId.get(c.id);
				mapContactsToUpdate.put(c.Id, c);
			}
		}
		

		if (syncBatch.StagedOpportunities != null && !syncBatch.StagedOpportunities.isEmpty())
		{
			mapAdpIdbBySFId = new map<string,string>();
			map<string,string> fieldMapping = AdPoint_Navigator.getSFDCTableFieldMappings('AdPoint_Stage_Opportunity__c',false);
			//# map of stages oppsby SF ID
			for (AdPoint_Stage_Opportunity__c o : syncBatch.StagedOpportunities) 
			{
				if (o.SF_Opportunity_Id__c != null) {
					if (string.isNotBlank(o.apID__c))
					{
						mapAdpIdbBySFId.put(o.SF_Opportunity_Id__c, o.apID__c);
						stageSFidToMap.put(o.SF_Opportunity_Id__c, o);
					} else if(o.Contains_Errors__c == false && o.SF_Account_id__c != null) {
						// check accounts added above
						if (mapAccountsToUpdate.containsKey(o.SF_Account_id__c))
							mapAccountsToUpdate.get(o.SF_Account_id__c).AdPoint_Sync_Due__c = true;
						else
							mapAccountsToUpdate.put(o.SF_Account_id__c, new Account(Id = o.SF_Account_id__c, AdPoint_Sync_Due__c = true));

						// check contacts added above
						if (fieldMapping.containsKey('AdPoint_SalesForce_Contact_Id__c') && o.get(fieldMapping.get('AdPoint_SalesForce_Contact_Id__c')) != null) {
							if (mapContactsToUpdate.containsKey((Id)o.get(fieldMapping.get('AdPoint_SalesForce_Contact_Id__c'))))
								mapContactsToUpdate.get((Id)o.get(fieldMapping.get('AdPoint_SalesForce_Contact_Id__c'))).AdPoint_Sync_Due__c = true;
							else
								mapContactsToUpdate.put((Id)o.get(fieldMapping.get('AdPoint_SalesForce_Contact_Id__c')), new Contact(Id = (Id)o.get(fieldMapping.get('AdPoint_SalesForce_Contact_Id__c')), AdPoint_Sync_Due__c = true));
						}

						objectsToUpdate.add(new Opportunity(Id = o.SF_Opportunity_Id__c, AdPoint_Sync_Due__c = true));
						stageSFidToMap.put(o.SF_Opportunity_Id__c, o);
					}					
				}		
			}

			//# Opps					
			for (Opportunity o : AdPoint_Navigator.getOpportunityAndAdPointIds(new List<String>(mapAdpIdbBySFId.keyset())))
			{
				o.AdPoint_Id__c = mapAdpIdbBySFId.get(o.id);
				objectsToUpdate.add(o);
			}
		}
		
        // michael.krivacek@lineup.com        
        if (syncBatch.StagedAddresses != null && AddressObjectName != null && !syncBatch.StagedAddresses.isEmpty()) {
        	mapAdpIdbBySFId = new map<string,string>();
        	AdPoint_sObjectHelper sobjHelper = new AdPoint_sObjectHelper(AddressObjectName);

            for (AdPoint_Stage_Address__c adr : syncBatch.StagedAddresses) {
            	if (adr.SF_Address_ID__c != null) {
	                if (string.isNotBlank(adr.apID__c)) {
	                    mapAdpIdbBySFId.put(adr.SF_Address_ID__c, adr.apID__c);
	                    stageSFidToMap.put(adr.SF_Address_ID__c, adr);
	                } else if (adr.Contains_Errors__c == false && adr.SF_Account_ID__c != null) {
	                	// check accounts added above
						if (mapAccountsToUpdate.containsKey(adr.SF_Account_id__c))
							mapAccountsToUpdate.get(adr.SF_Account_id__c).AdPoint_Sync_Due__c = true;
						else 
							mapAccountsToUpdate.put(adr.SF_Account_id__c, new Account(Id = adr.SF_Account_id__c, AdPoint_Sync_Due__c = true));
												
						sObject tmpAddress = sobjHelper.getNewSobjectInstance((Id)adr.SF_Address_ID__c);
	                    tmpAddress.put('AdPoint_Sync_Due__c', true);
	                    objectsToUpdate.add(tmpAddress);
	                    stageSFidToMap.put(adr.SF_Address_ID__c, adr);
	                }            		
            	}     
            }
                                    
            for (sObject adr : AdPoint_Navigator.getAddressAndAdPointIds(new List<String>(mapAdpIdbBySFId.keySet()), AddressObjectName)) {
				adr.put('AdPoint_Id__c', mapAdpIdbBySFId.get((Id)adr.get('Id')));
				objectsToUpdate.add(adr);
            }
        }   

		objectsToUpdate.addAll((List<sObject>)mapAccountsToUpdate.values());
		objectsToUpdate.addAll((List<sObject>)mapContactsToUpdate.values());

		//#
		//# Save the Accounts and contacts. any that didn't work, mar as errors in the batch
		//#
		if (!objectsToUpdate.isEmpty())
		{
			list<sObject> objectsErrorsToUpdate = new list<sObject>();
			database.Saveresult[] srs = database.update(objectsToUpdate,false);
			for(Integer i = 0; i < srs.size(); i++)
			{
				if(!srs[i].isSuccess())	
				{		
					system.debug(LoggingLevel.Error, srs[i]);
					system.debug(LoggingLevel.Error, objectsToUpdate[i]);

					if (stageSFidToMap.containsKey((Id)objectsToUpdate[i].get('Id')))
					{
						sObject badStage = stageSFidToMap.get((Id)objectsToUpdate[i].get('Id'));
						badStage.put('Contains_Errors__c', true);
						badStage.put('Error_Info__c',
							badStage.get('apId__c') != null ? 'Could not synchronise Adpoint Id to object' : 'Object was not synchronised and also update flag(sync due) to do it again was not sucessful'
						);
						objectsErrorsToUpdate.add(badStage);
					}
				}
			}
			if (!objectsErrorsToUpdate.isEmpty())
				database.update(objectsErrorsToUpdate, false);
		}
	}


	//#
	//# Get accounts we're updating from a staged batch
	//#
	private static map<id,sObject> getExistingSFObjectsForStage(Adpoint_Stage_Account__c[] stageAccounts, AdPoint_Stage_Contact__c[] stageContacts , AdPoint_Stage_Opportunity__c[] stageOpps, AdPoint_Stage_Address__c[] stageAddrs)
	{
		set<string> ids;
		map<id,sObject> retVal = new map<id,sObject>();

		// ACOUNTS
		if (!stageAccounts.isEmpty()) {
			ids = new set<string>();
			for (Adpoint_Stage_Account__c a: stageAccounts) 
				ids.add(a.SF_Account_Id__c);
			
			ids.remove(null);
			if (!ids.isEmpty()) {
				for (Account a : AdPoint_Navigator.getPreSyncedAccounts(new List<String>(ids)))
					retVal.put(a.id,a);					
			}							
		}			


		// CONTACTS
		if (!stageContacts.isEmpty()) {
			ids = new set<string>();
			for (AdPoint_Stage_Contact__c a: stageContacts) 
				ids.add(a.SF_Contact_Id__c);

			ids.remove(null);
			if (!ids.isEmpty()) {
				for (contact con : AdPoint_Navigator.getPreSyncedContacts(new List<String>(ids)))
					retVal.put(con.Id,con);
			}				
		}
	

		// OPPS
		if (!stageOpps.isEmpty()) {
			ids = new set<string>();
			for (AdPoint_Stage_Opportunity__c a: stageOpps) 
				ids.add(a.SF_Opportunity_Id__c);

			ids.remove(null);
			if (!ids.isEmpty()) {
				for (Opportunity op : AdPoint_Navigator.getPreSyncedOpportunities(new List<String>(ids)))
					retVal.put(op.Id,op);
			}
		}

		if (AddressObjectName != null && !stageAddrs.isEmpty()) {
			ids = new set<string>();
			for (AdPoint_Stage_Address__c a : stageAddrs)
				ids.add(a.SF_Address_ID__c);

			ids.remove(null);
			if (!ids.isEmpty()) {
				for (sObject s : AdPoint_Navigator.getPreSyncedAddresses(new List<String>(ids), AddressObjectName))
					retVal.put((Id)s.get('Id'),s);
			}
		}

		log('####>>> Existing items map keys looks like:' + retVal.keyset());
		log('####>>> Existing items map values looks like:' + retVal.values());


		return retVal;
				
	}

	private static Map<String, List<AdPoint_Stage_CustomField__c>> getMapCustomFieldsForInbound(List<AdPoint_Stage_CustomField__c> lstStageCustom) {
		Map<String, List<AdPoint_Stage_CustomField__c>> retMap = new Map<String, List<AdPoint_Stage_CustomField__c>>();
		if (!lstStageCustom.isEmpty())
		{
			for (AdPoint_Stage_CustomField__c cf : lstStageCustom)
			{
				if (retMap.containsKey(cf.apRecordId__c))
					retMap.get(cf.apRecordId__c).add(cf);
				else
					retMap.put(cf.apRecordId__c, new List<AdPoint_Stage_CustomField__c>{cf});
			}
		}
		retMap.remove(null);

		log('####>>> Existing items map keys looks like:' + retMap.keyset());
		log('####>>> Existing items map values looks like:' + retMap.values());

		return retMap;
	}



	//#
	//# Build an Adpoint Integration error from
	//# a saveResult
	//#
	private static AdPoint_Integration_Error__c processErrorResult(database.saveResult sr, string batchId, string sObjectType, string idInError)
	{
		
		AdPoint_Integration_Error__c retval = new AdPoint_Integration_Error__c();
		string message = 'Problem creating / mapping staged data: ';
	
		if (!sr.isSuccess()) {                
	        for(Database.Error err : sr.getErrors()) {
	            message += err.getStatusCode() + ': ' + err.getMessage() + err.getFields() + '\n';	                                
	        }
	    }
	    
	    retval.AdPoint_Integration_Batch__c = batchid;
	    retval.Object_Id__c = idInError;
	    retval.Object_Type__c = sObjectType;
	    retval.Error_Info__c = message;
	    
	    return retval;
	    
	} 

	private static AdPoint_Integration_Error__c processErrorResult(database.upsertResult sr, string batchId, string sObjectType, string idInError)
	{
		
		AdPoint_Integration_Error__c retval = new AdPoint_Integration_Error__c();
		string message = 'Problem creating / mapping staged data: ';
	
		if (!sr.isSuccess()) {                
	        for(Database.Error err : sr.getErrors()) {
	            message += err.getStatusCode() + ': ' + err.getMessage() + err.getFields() + '\n';	                                
	        }
	    }
	    
	    retval.AdPoint_Integration_Batch__c = batchid;
	    retval.Object_Id__c = idInError;
	    retval.Object_Type__c = sObjectType;
	    retval.Error_Info__c = message;
	    
	    return retval;
	    
	}

	private static AdPoint_Integration_Error__c processBatchException(Exception ex, string batchId)
	{
		
		AdPoint_Integration_Error__c retval = new AdPoint_Integration_Error__c();
		string message = 'Problem processing batch: ';
	
		
	    
	    retval.AdPoint_Integration_Batch__c = batchid;
	    //retval.Object_Id__c = idInError;
	    //retval.Object_Type__c = sObjectType;
	    retval.Error_Info__c = '' + ex;
	    
	    return retval;
	    
	} 

	//#
	//# Push out the contents of the syncbatch to the debug log
	//#
	public static void debugSyncBatch(AdpointIntegrationServices.OutboundSyncBatch syncBatch)
	{
		log('############################ Syncbatch ##########################');
		log('##### SYNCBATCH HEADER: #####');
		log('##' + syncBatch.StagedBatchHeader);
		log('##### SYNCBATCH Accounts: #####');
		if (syncBatch.StagedAccounts != null)
		{
			for (Adpoint_Stage_Account__c a : syncBatch.StagedAccounts)
				system.debug('# ' + a);
		}
		log('##### SYNCBATCH Contacts: #####');
		if (syncBatch.StagedContacts != null)
		{		
			for (Adpoint_Stage_Contact__c c : syncBatch.StagedContacts)
				system.debug('# ' + c);
		}
		log('##### SYNCBATCH Opportunities: #####');
		if (syncBatch.StagedOpportunities != null)
		{		
			for (Adpoint_Stage_Opportunity__c c : syncBatch.StagedOpportunities)
				system.debug('# ' + c);
		}
        
        // michael.krivacek@lineup.com
        log('##### SYNCBATCH Addresses: #####');
        if (syncBatch.StagedAddresses != null) {    
            for (Adpoint_Stage_Address__c c : syncBatch.StagedAddresses) {
                system.debug('# ' + c);
            }
        }
        
		/*
		log('##### SYNCBATCH Order Headers: #####');
		if (syncBatch.StagedOrderHeaders != null)
		{		
			for (Adpoint_Stage_Order_Header__c c : syncBatch.StagedOrderHeaders)
				system.debug('# ' + c);
		}

		log('##### SYNCBATCH Order Lines: #####');
		if (syncBatch.StagedOrderLines != null)
		{		
			for (Adpoint_Stage_Order_Line__c c : syncBatch.StagedOrderLines)
				system.debug('# ' + c);
		}
		*/

		log('######################### END Syncbatch ##########################');
		
	}



	
	public static void log(string message)
	{
	 	system.debug(logginglevel.Error, '#' + message);
	}
	
	/**
	*	Public static method for check checkbutton on synchronization after merge Account.  		
	*	@param		set			Set master account ID
    */
	public static void moveRelationshipsOnMasterAccount(set<id> setMasterId){
		// map fields from field mapping
		map<string,string> fieldMapping = AdPoint_Navigator.getStagingTableFieldMappings('AdPoint_Stage_Account_Relationship__c', false);
		// variable contains field from field mapping
		String clientField = fieldMapping.get('Account_From_sfdc__c');
		// variable contains field from field mapping
		String agencyField = fieldMapping.get('Account_To_sfdc__c');
		system.debug(logginglevel.error,'setMergeAcctIds' + setMasterId);
		system.debug(logginglevel.error,'clientField' + clientField);
		system.debug(logginglevel.error,'agencyField' + agencyField);
		
		if (clientField != null && agencyField != null) {
			// variable contains soql string
			String soqlForSelectRelationshipsAgency = 'SELECT MIN(LastModifiedDate),COUNT(id), ' + clientField + ', '+agencyField+' FROM Client_Agency_Relationship__c WHERE (' + clientField + ' IN :setMasterId OR ' + agencyField + ' IN :setMasterId) AND Relationship_Status__c = \'Active\' GROUP BY ' + clientField + ',' + agencyField ; 
			// list sOject which contains data from soql
			//list<sObject> lstRelationshipsAgency = Database.query(soqlForSelectRelationshipsAgency);
			AggregateResult[] lstRelationshipsAgency = Database.query(soqlForSelectRelationshipsAgency);
			// Set Accounts Ids which will be update
			set<Id> setUpdateAccount = new set<Id>();
			set<String> setAgency = new set<String>();
			map<String,Datetime> mapLstModified = new map<String,Datetime>();
			set<String> setDuplicate = new set<String>();
			set<Id> setIdDelAcc = new set<Id>();
			//list<Client_Agency_Relationship__c>  listClientAgencyRel = (list<Client_Agency_Relationship__c>) lstRelationshipsAgency;

			system.debug(logginglevel.error,'listClientAgencyRel' + lstRelationshipsAgency);
			//system.debug(logginglevel.error,'listCAR' + listCAR);
			
			for(AggregateResult sObAgency : lstRelationshipsAgency){
				if(((Integer)sObAgency.get('expr1')) > 1){
					setAgency.add( (String)sObAgency.get(agencyField));
					setUpdateAccount.add((String)sObAgency.get(clientField));
					mapLstModified.put((String)sObAgency.get(agencyField) + ';' + (String)sObAgency.get(clientField) ,(Datetime)sObAgency.get('expr0'));
				}
				else{
					setUpdateAccount.add((String)sObAgency.get(clientField));
				}	
			}
			system.debug(logginglevel.error,'setAgency ' + setAgency);
			system.debug(logginglevel.error,'setUpdateAccount ' + setUpdateAccount);
			system.debug(logginglevel.error,'mapLstModified ' + mapLstModified);
			String soqlForSelectDeleteRelationshipsAgency = 'Select id,LastModifiedDate, ' + clientField + ', '+agencyField+' FROM Client_Agency_Relationship__c WHERE ' + agencyField +' IN : setAgency AND ' +  clientField + ' IN : setUpdateAccount';	
			
			for (Client_Agency_Relationship__c clagDel: Database.query(soqlForSelectDeleteRelationshipsAgency)){
				if(clagDel.get(agencyField) == clagDel.get(clientField)){
					setIdDelAcc.add(clagDel.Id);
				}
				else if(clagDel.LastModifiedDate > mapLstModified.get(clagDel.get(agencyField) + ';' + clagDel.get(clientField))){
					setIdDelAcc.add(clagDel.Id);
				}
				else if(clagDel.LastModifiedDate == mapLstModified.get(clagDel.get(agencyField) + ';' + clagDel.get(clientField))){
					if(setDuplicate.contains(clagDel.get(agencyField) + ';' + clagDel.get(clientField))){
						setIdDelAcc.add(clagDel.Id);
					}
					setDuplicate.add(clagDel.get(agencyField) + ';' + clagDel.get(clientField));
				}	
			}
			system.debug(logginglevel.error,'setUpdateAccount ' + setUpdateAccount);
			system.debug(logginglevel.error,'setIdDelAcc ' + setIdDelAcc);
			updateCheckOnAccount(setUpdateAccount,setIdDelAcc);			
		}
	}
	
	@future
    public static void updateCheckOnAccount(set<Id> setIdMasterAccount, set<Id> setIdDelAcc)
    {  
    	if (setIdMasterAccount != null && !setIdMasterAccount.isEmpty()) {
	        list<Account> updateAccount = [Select id FROM Account WHERE id IN: setIdMasterAccount];
			for(Account acc: updateAccount){
				acc.Adpoint_Sync_Relationship__c = TRUE;
			}
			system.debug(logginglevel.error,'updateAccount ' + updateAccount);
			Database.update(updateAccount, false);    		
    	}

		if (setIdDelAcc != null && !setIdDelAcc.isEmpty())
			Database.delete([SELECT id FROM Client_Agency_Relationship__c WHERE id IN:setIdDelAcc ], false);
    }
}