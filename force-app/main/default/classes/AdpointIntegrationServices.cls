/**
 *	Adpoint Integration webservices. 
 * 	@autor Craig Steen
 * 	Created: Jun 24, 2013
 */

global class AdpointIntegrationServices {

	/**
	* 	Web service methods.
	*	Called by the Scheduled Polling Agent in Adpoint every 3-5 minutes. Creates a new batch of Accounts, Contacts etc where the Adpoit_Sync_Due__c flag is set. 
 	*	The batch, accounts and contacts ready to be processed in Adpoint.
	*/ 
	webservice static OutboundSyncBatch CreatePendingSyncBatch(){
		OutboundSyncBatch retVal = new OutboundSyncBatch(); 
							
		try{
			/**
			*	Default Priority is 3 (priority can be set between 1(highest) and 5(lowest)). Setting account to null will get all Accounts with the "ready to sync" flag set on.
			*		@see						AdpointIntegrationServices.cls
			*		@param 		integer			Priority 
			*		@param 		string			Account Id
			*		@return    	retVal			Batch Id
    		*/	
			 string batchId = AdPoint_ServiceHelper.generateOutboundBatch(3, null);
			 if (batchId != null)
			 	retval = AdPoint_ServiceHelper.getBatch(batchId);			
			
		}
		catch (Exception ex){
			retval.Result.success = false;
			retval.Result.message = 'Problem occurred processing / retrieving the batch:' + ex.getMessage();
		}
		system.debug(LoggingLevel.Error, retVal);
		return retVal;		
	}
	
	/** 
	*	Service to force an account to sync, along with any "dirty" child items such as contacts.
	*/
	webservice static OutboundSyncBatch CreateOutboundSyncBatchForAccount(string accountId){
		OutboundSyncBatch retVal = new OutboundSyncBatch(); 
							
		try{
			
			/**
			*	Default Priority is 3 (priority can be set between 1(highest) and 5(lowest)). Setting account to null will get all Accounts with the "ready to sync" flag set on.
			*	The priority is set to 1 if calling this method because we are assuming that it's being called foe a specific account.
	    	*		@see						AdpointIntegrationServices.cls
			*		@param 		integer			Priority 
			*		@param 		string			Account Id
			*		@return    	retVal			Batch Id
			*/
			
			 string batchId = AdPoint_ServiceHelper.generateOutboundBatch(1, accountId);
			 retval = AdPoint_ServiceHelper.getBatch(batchId);					
		}
		catch (Exception ex){
			retval.Result.success = false;
			retval.Result.message = 'Problem occurred processing / retirving the batch:' + ex.getMessage();
		}
		system.debug(LoggingLevel.Error, 'Inbound' + retVal);
		return retVal;		
	}
	
	/** 
	*	Service to create a batch - used for when pushing orderlines back to SF such as contacts.
	*/
	webservice static OutboundSyncBatch CreateInboundSyncBatch(integer priority){
		OutboundSyncBatch retVal = new OutboundSyncBatch(); 
					 		
		try{ 
			if (!AdPoint_Settings.getInboundSyncEnabled())
				throw new AdPointServiceException('Inbound synchronisation to SalesForce is not Enabled. This must be turned in in the SalesForce Adpoint Configuration custom settings.');
			
			/**
			*	Default Priority is 3 (priority can be set between 1(highest) and 5(lowest)). Setting account to null will get all Accounts with the "ready to sync" flag set on.
			*	The priority is set to 1 if calling this method because we are assuming that it's being called foe a specific account.
	    	*		@see						AdpointIntegrationServices.cls
			*		@param 		integer			Priority 
			*		@return    	retVal			Batch Id
			*/
			
			 string batchId = AdPoint_ServiceHelper.generateInboundBatch(priority);
			 retval = AdPoint_ServiceHelper.getBatch(batchId);			
		}
		catch (Exception ex){
			retval.Result.success = false;
			retval.Result.message = 'Problem occurred creating batch: ' + ex.getMessage();
		}
		system.debug(LoggingLevel.Error, 'Inbound' + retVal);
		return retVal;		
	}
	
	/**
	*	Service to retrieve a batch by ID that has been pre-generated within SalesForce.
	*/
	webservice static OutboundSyncBatch GetSyncBatchById(string batchId){
		OutboundSyncBatch retVal = new OutboundSyncBatch(); 
		retVal.Result = new ServiceResult(true,'');
					
		try{
			retval = AdPoint_ServiceHelper.getBatch(batchId);						
		}
		catch (Exception ex){
			retval.Result.success = false;
			retval.Result.Message = 'Problem occurred processing / retrieving the batch:' + ex.getMessage(); 
		}		
		return retVal;		
	}

	/**
	*	Service method to update the batch header to show the outbound batch has been downloaded and processed correctly.
	*/
	webservice static ServiceResult ConfirmBatch(OutboundSyncBatch syncBatch){
		
		/**
		*	Called at the and of the Sync Agent Process once all of the records have been processed into Adpoint.
		*	Any records not processed can be flagged with the list of list of Error Record Ids. 
		*		@param 
	    *		@return     retVal		New Service Result	
    	**/
		
		system.debug(LoggingLevel.Error, syncBatch);
		ServiceResult retval = new ServiceResult(true,'');

		try{
			 AdPoint_ServiceHelper.commitBatch(syncBatch);
		}
		catch (Exception ex){
			retVal.Success= false;
			retval.message = 'Error committing batch: ' + ex;
			 	
		}	
		system.debug(LoggingLevel.Error,'FINISH: '+retval);	
		return retval;
	}

	/**
	*	DTOs used to serialise/deserialize webservice results. These will be included in the WSDL for the services.
	*/
    	
	/** 
	*	DTO class containsing Lists of Accounts, Contacts and Opportunities to process from the staging tables.
	*/
	global class OutboundSyncBatch{
		
		webservice ServiceResult Result {get;set;}
		webservice boolean isDataToProcess {get; set;}
		webservice Adpoint_Stage_Batch__c StagedBatchHeader;
		webservice List<Adpoint_Stage_Account__c> StagedAccounts;		
		webservice List<AdPoint_Stage_Contact__c> StagedContacts;
		webservice List<AdPoint_Stage_Opportunity__c> StagedOpportunities;
		webservice List<AdPoint_Stage_Opportunity_Split__c> StagedOpportunitySplits;
		//webservice List<AdPoint_Stage_Order_Header__c> StagedOrderHeaders;
		//webservice List<AdPoint_Stage_Order_Line__c> StagedOrderLines;

        // michael.krivacek@lineup.com
        webservice List<AdPoint_Stage_Address__c> StagedAddresses;
        webservice List<AdPoint_Stage_CustomField__c> StagedCustomFields;

		public OutboundSyncBatch(){
			this.Result = new ServiceResult(true,'');
			this.isDataToProcess = false;
		}
	}

	/**
	* DTO for Service Result. 
	*/
	global class ServiceResult{
		webservice boolean success {get;set;}
		webservice string  message {get;set;}
		 		 
		public ServiceResult(boolean inSuccess, string inMessage){
			this.success = inSuccess;
			this.message = inMessage;
		}
	}
	
	/**
	*	Concrete Exception class.
	*/
	global class AdPointServiceException extends Exception {}
}