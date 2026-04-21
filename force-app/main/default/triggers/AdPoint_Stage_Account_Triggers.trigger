/**
Trigger to get all the AdPoint Ids. Find the corresponding SF IDs for the Adpoint Ids (whene applicable) and set the SF Ids automatically from Adpoint_Stage_Account__c.
Created: month day,year
*/

	trigger AdPoint_Stage_Account_Triggers on Adpoint_Stage_Account__c (before insert, before update) {
	
		set<string> accids = new set<string>();
		map<string,id> accMap = new map<string,id>();
		
		//# Get all the AdPoint Ids
		for (Adpoint_Stage_Account__c a : Trigger.new)	
			if (a.apID__c != null) accIds.add(a.apID__c);
		
		//# Find the corresponding SF IDs for the Adpoint Ids (whene applicable)
		Account[] existingAccounts = [select Id, AdPoint_Id__c from Account where AdPoint_Id__c in :accids];
		for (Account a : existingAccounts ) accMap.put(a.Adpoint_id__c, a.id);
		
		//# Set the SF Ids automatically
		for (Adpoint_Stage_Account__c a : Trigger.new)	
			if (accMap.ContainsKey(a.apID__c)) a.SF_Account_Id__c = accMap.get(a.apId__c); 
	
	}