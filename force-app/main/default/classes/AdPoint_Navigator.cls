//##################################################################
//# Data navigation / data access class for Adpoint integration services
//# 
//# Lineup Systems , June 2013
//#
//#
//# Version			Date 		Author			Comments
//#
//#	initial			24/6/13		Craig Steen		Initial version.
//#

public class AdPoint_Navigator {


	private static string batchFields;
	private static string accountFields;
	private static string contactFields;
	private static string oppFields;
	private static string orderHdrFields;
	private static string orderLinFields;


	//#
	//# Get a batch by id.
	//# to reduce SOQL statements, let's get it's chidren too
	//# OBSOLETTE
	//public static Adpoint_Stage_Batch__c getBatchById(string batchId)
	//{
		
	//	Adpoint_Stage_Batch__c retval = null;
		
	//	if (batchFields == null)
	//	{
	//		batchFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Batch__c', false);
	//		accountFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Account__c', false);
	//		contactFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Contact__c', false);
	//		oppFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('Adpoint_Stage_Opportunity__c', false);
	//		//orderHdrFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('AdPoint_Stage_Order_Header__c', false);
	//		//orderLinFields = AdPoint_sObjectHelper.getObjectFieldListAsCSV('AdPoint_Stage_Order_Line__c', false);
	//	}

	//	string SOQL = ' select ' + batchFields   
	//		          + ', ( select ' + accountFields + 		' from AdPoint_Stage_Accounts__r)'
	//		          + ', ( select ' + contactFields +        	' from AdPoint_Stage_Contacts__r)'
	//		          + ', ( select ' + oppFields +      	  	' from AdPoint_Stage_Opportunities__r)'
	//		  //        + ', ( select ' + orderHdrFields +      	' from AdPoint_Stage_Order_Headers__r)'
	//		  //        + ', ( select ' + orderLinFields +      	' from AdPoint_Stage_Order_Lines__r)'			          
	//				  + '  from Adpoint_Stage_Batch__c '
	//				  + ' where id = \'' + batchId + '\'';	
	
	//	system.debug('##### SOQL BEING EXECUTED IS \n' + SOQL);
						

	//	Adpoint_Stage_Batch__c[] results = database.query(SOQL); 
	//	if (results.size() > 0)
	//		retval = results[0];
				
	//	return retval;
	//}

	//#
	//# See how many accounts are waiting to sync
	//#
	public static integer getCountOfAccountsToSync()
	{
		
		return   [select 	Count()
						From Account
						Where AdPoint_Sync_Due__c = true]; 
		
		
					
	}


	//#
	//# Get list of batches to delete. Only Batches with no errors
	//# that are more than a day old will be deleted.
	//#
	public static Adpoint_Stage_Batch__c[]  getBatchesToDelete()
	{
		
		return   [select Id, Name 
						from Adpoint_Stage_Batch__c 						
						Where Contains_Errors__c = false
						And LastModifiedDate <  YESTERDAY
						And Status__c = :Label.Processed
						LIMIT 5000]; 
		
		
					
	}



	//#
	//# Get all the Accounts with "ready to sync = Y"
	//# Limit the batch size so that we do not need to use
	//# Batch Apex. Hence the Account Sync Limit. 
	//# If Account Id is specified, then only get that account and Force a sync.
	//# Else, just get all the dirty ones.
	//#
	public static Account[] getAccountDataForOutboundSync(id accountId)
	{
		
		Account[] accounts = new List<Account>();
		string[] mappedFields = getSFMappingFields('Account',false);
		if (!mappedFields.isEmpty()) {
			string[] mappedContactFields = getSFMappingFields('Contact',false);
			string[] mappedOppFields = getSFMappingFields('Opportunity',false);

			string csvContact;
			string csvOpp;
			string csvAddr;

			String fromAddress;
			
			string csv = String.join(mappedFields,',').removeEnd(',');
			
			if (!mappedContactFields.isEmpty()) {		
				csvContact = String.join(mappedContactFields,',').removeEnd(',');
			}

			if (!mappedOppFields.isEmpty()) {
				csvOpp = String.join(mappedOppFields,',').removeEnd(',');
			}

			if (AdPoint_ServiceHelper.AddressObjectName != null) {
				fromAddress  = new AdPoint_sObjectHelper('Account').getPluralNameOfChildRelationShip(AdPoint_ServiceHelper.AddressObjectName);
				if (fromAddress != null) {
					string[] mappedAddressFields = getSFMappingFields(AdPoint_ServiceHelper.AddressObjectName,false);
					if (!mappedAddressFields.isEmpty()) {
						csvAddr = String.join(mappedAddressFields,',').removeEnd(',');
					}				
				}
			}

			string whereClause = (accountId == null) ? ' where AdPoint_Sync_Due__c = true ' : ' Where Id = \''	+ accountId + '\'';	
			whereClause = whereClause + ' AND AdPoint_Never_Sync__c = false';				
					
			string SOQL = 'select ' + csv
					+(csvContact == null ? '' : ', (Select ' + csvContact + ' From Contacts Where AdPoint_Sync_Due__c = true)')
					+(csvOpp == null ? '' : ', (Select ' + csvOpp + ' From Opportunities Where AdPoint_Sync_Due__c = true)')
					+(csvAddr == null ? '' : ', (Select ' + csvAddr + ' From '+fromAddress+' Where AdPoint_Sync_Due__c = true)')
					+' from Account '						
					+ whereClause
					+' LIMIT ' + AdPoint_Settings.getAccountSyncLimit(); 
					//+' ALL ROWS'; // INCLUDE DELETED ITEMS - THEN MAP THE IS DELETED FLAG
			 
			system.debug('#### Executing SOQL: '+ SOQL);
			
			accounts = database.query(SOQL);
		}
		return accounts;
	}



	//#
	//# Get accounts by SF Id so that the Adpoint Id can be set on the record
	//#
	public static Account[] getAccountsAndAdPointIds(string[] accountIds)
	{
		return [Select 	Id, AdPoint_Id__c, AdPoint_Sync_Due__c, Adpoint_Never_Sync__c
				From 	Account
				Where 	AdPoint_Id__c = null
				and ID in :accountIds];
		 		
	}

	//#
	//# get accounts that have already been synced previously and are in the list
	//#
	public static Account[] getPreSyncedAccounts(string[] accountIds)
	{
		return [Select 	Id, AdPoint_Id__c, AdPoint_Sync_Due__c, Adpoint_Never_Sync__c
				From 	Account
				Where 	AdPoint_Id__c != null
				and ID in :accountIds];
		 		
	}

	//#
	//# get Contacts that have already been synced previously and are in the list
	//#
	public static Contact[] getPreSyncedContacts(string[] contactIds)
	{
		return [Select 	Id, AdPoint_Id__c, AdPoint_Sync_Due__c
				From 	Contact
				Where 	AdPoint_Id__c != null
				and ID in :contactIds];
		 		
	}

	//#
	//# get Opps that have already been synced previously and are in the list
	//#
	public static Opportunity[] getPreSyncedOppOrtunities(string[] oppIds)
	{
		return [Select 	Id, AdPoint_Id__c, AdPoint_Sync_Due__c
				From 	Opportunity
				Where 	AdPoint_Id__c != null
				and ID in :oppIds];
		 		
	}

	//#
	//# get Addresses that have already been synced previously and are in the list
	//#
	public static sObject[] getPreSyncedAddresses(string[] addrIds, String address)
	{

		return Database.query('Select Id,AdPoint_Id__c,AdPoint_Sync_Due__c,'+(new AdPoint_sObjectHelper(address).getReferencedFieldName('Account'))+' From '+address+' Where AdPoint_Id__c != null and ID in :addrIds');		
	}



	public static Account[] getAccountSyncStatus(string[] Ids, boolean useAccountIds)
	{
		if (useAccountIds)
		{
			return [Select 	Id, Name, AdPoint_Id__c, AdPoint_Sync_Due__c, Adpoint_Never_Sync__c
					From 	Account
					Where 	ID in :Ids];
		}
		else
		{
			return [Select 	Id, Name, AdPoint_Id__c, AdPoint_Sync_Due__c, Adpoint_Never_Sync__c
					From 	Account
					Where 	AdPoint_Id__c in :Ids];
			
		} 		
	}

	//#
	//# Get Contacts by SF Id so that the Adpoint Id can be set on the record
	//#
	public static Contact[] getContactAndAdPointIds(string[] contactIds)
	{
		return [Select 	Id, AdPoint_Id__c, AdPoint_Sync_Due__c
				From 	Contact
				Where 	AdPoint_Id__c = null
				and ID in :contactIds];
		 		
	}

	//#
	//# Get Contacts by SF Id so that the Adpoint Id can be set on the record
	//#
	public static Opportunity[] getOppOrtunityAndAdPointIds(string[] oppIds)
	{
		return [Select 	Id, AdPoint_Id__c, AdPoint_Sync_Due__c, AdPoint_SalesForce_Contact_Id__c
				From 	Opportunity
				Where 	AdPoint_Id__c = null
				and ID in :oppIds];
		 		
	}

	//#
	//# Get Contacts by SF Id so that the Adpoint Id can be set on the record
	//#
	public static sObject[] getAddressAndAdPointIds(string[] addrsIds, String address)
	{
		return database.query('Select Id, AdPoint_Id__c From '+address+' Where AdPoint_Id__c = null and ID in :addrsIds');
		 		
	}

	//#
	//# Get a specific order header by Adpoint Id
	//#
	public static Adpoint_Order_Header__c  getOrderHeaderByAdPointId(string adpointOrderid)
	{ 
	
		Adpoint_Order_Header__c  retval;
	
	
		Adpoint_Order_Header__c[] ohs =		[select Id from Adpoint_Order_Header__c 
									 			where AdPoint_Id__c = :adpointOrderid LIMIT 1];

		if (ohs.Size() == 1)
			retval = ohs[0];
	
		return retval;					
	
	}
	
	
	//#
	//# Method to extract the required salesforce fields for a given object mapping
	//#
	private static string[] getSFMappingFields(string sObjectName, boolean inBound)
	{
		string[] retval = new string[]{};				
		string direction = (inBound) ? 'Inbound' : 'Outbound';
		AdPoint_Field_Mapping__c[] fieldmappings = [Select 
										SalesForce_Object_Field__c
										From AdPoint_Field_Mapping__c
										Where SalesForce_Object__c = :sObjectName
										and direction__c = :direction];
		
		set<string> distinctFields = new set<string>();
		for (AdPoint_Field_Mapping__c afm : fieldmappings)
			distinctFields.add(afm.SalesForce_Object_Field__c.toLowerCase());
			
		distinctFields.add('id');
		distinctFields.add('adpoint_id__c');
		//distinctFields.add('IsDeleted');
		distinctFields.add('adpoint_sync_due__c');			


		retval.AddAll(distinctFields);
	
		return retval; 															
		
	}

	//#
	//# Get Map of mapping fields for a specific staging table
	//#
	public static map<string,string> getStagingTableFieldMappings(string stagingObjectName, boolean inBound)	
	{
		map<string,string> results = new map<string,string>();				
		
		string direction = (inBound) ? 'Inbound' : 'Outbound';
		AdPoint_Field_Mapping__c[] fieldmappings = [Select 
										SalesForce_Object_Field__c,
										AdPoint_Stage_Object_Field__c
										From AdPoint_Field_Mapping__c
										Where Adpoint_Stage_Object__c = :stagingObjectName
										and direction__c = :direction];
	
		for (AdPoint_Field_Mapping__c afm : fieldmappings)
		{
			if (!results.containsKey(afm.AdPoint_Stage_Object_Field__c))
				results.put(afm.AdPoint_Stage_Object_Field__c,afm.SalesForce_Object_Field__c);			
			
		}
	
		system.debug('##### ' + direction + ' STAGING FIELDS FOR ' + stagingObjectName + ' ARE :');
		for (string key : results.keyset())
			system.debug('##### ' + key + ' - ' + results.get(key));
	
		return results;
		
	}

	//#
	//# Get Map of sfdc mapping fields as key for a specific staging table
	//#
	public static map<string,string> getSFDCTableFieldMappings(string stagingObjectName, boolean inBound)	
	{
		Map<String, String> results = new map<string,string>();	
		Map<String, String> staginMap = getStagingTableFieldMappings(stagingObjectName, inBound);
		for (String key : staginMap.keySet()) {
			results.put(staginMap.get(key), key);
		}
		return results;
		
	}

	//#
	//# Get Map of mapping fields for a custo fields table
	//#
	public static map<string, map<string, string>> getStagingTableForStageCustomFields(boolean inBound)	
	{
		map<string, map<string, string>> results = new map<string, map<string, string>>();				
		
		string direction = (inBound) ? 'Inbound' : 'Outbound';
		for (AdPoint_Field_Mapping__c afm : [Select
										SalesForce_Object__c,
										SalesForce_Object_Field__c,
										AdPoint_Stage_Object_Field__c
										From AdPoint_Field_Mapping__c
										Where Adpoint_Stage_Object__c = 'AdPoint_Stage_CustomField__c'
										and direction__c = :direction])
		{
			if (results.containsKey(afm.SalesForce_Object__c)) {
				results.get(afm.SalesForce_Object__c).put(afm.AdPoint_Stage_Object_Field__c, afm.SalesForce_Object_Field__c);	
			} else {
				results.put(afm.SalesForce_Object__c, new Map<string, string>{afm.AdPoint_Stage_Object_Field__c => afm.SalesForce_Object_Field__c});
			}
		}
	
		system.debug('##### ' + direction + ' STAGING FIELDS FOR AdPoint_Stage_CustomField__c ARE :');
		for (string key : results.keyset())
			system.debug('##### ' + key + ' - ' + results.get(key));
	
		return results;
	}

	//#
	//# Get Map of mapping fields for a custo fields table
	//#
	public static map<string, string> getStagingTableForStageCustomFields(String sObjectName, boolean inBound)	
	{
		return getStagingTableForStageCustomFields(inBound).get(sObjectName);
	}

	public static map<string,AdPoint_Field_Mapping__c> getSalesforceTableFieldMappings(string salesforceOliName,string salesforceOrderLineName, boolean inBound )	
	{
		map<string,AdPoint_Field_Mapping__c> results = new map<string,AdPoint_Field_Mapping__c>();				
		string direction = (inBound) ? 'Inbound' : 'Outbound';
		AdPoint_Field_Mapping__c[] fieldmappings = [Select
										Id, 
										SalesForce_Object_Field__c,
										AdPoint_Stage_Object_Field__c
										From AdPoint_Field_Mapping__c
										Where AdPoint_Stage_Object__c = :salesforceOliName
										and   SalesForce_Object__c = : salesforceOrderLineName
										and direction__c = :direction];
	
		for (AdPoint_Field_Mapping__c afm : fieldmappings)
		{
			if (!results.containsKey(afm.SalesForce_Object_Field__c))
				results.put(afm.SalesForce_Object_Field__c,afm);			
			
		}
	
		system.debug('#####' + direction + 'STAGING FIELDS FOR ' + salesforceOrderLineName + ' ARE :');
		for (string key : results.keyset())
			system.debug('##### ' + key + ' - ' + results.get(key));
	 
		return results;
		
	}

	

}