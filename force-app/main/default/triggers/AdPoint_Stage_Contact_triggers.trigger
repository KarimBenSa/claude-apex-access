/**
	Trigger to get all the AdPoint Ids. Find the corresponding SF IDs for the Adpoint Ids (whene applicable). Set the SF Ids automatically from AdPoint_Stage_Contact__c.
	Created: month day,year
*/
	trigger AdPoint_Stage_Contact_triggers on AdPoint_Stage_Contact__c (before insert, before update) {
	
		set<string> accids = new set<string>();
		set<string> conids = new set<string>();
		map<string,id> accMap = new map<string,id>();
		map<string,id> conMap = new map<string,id>();
		
		//# Get all the AdPoint Ids
		for (AdPoint_Stage_Contact__c c: Trigger.new){	
			if (c.apID__c != null) conIds.add(c.apID__c);
			if (c.apCustomerID__c != null) accIds.add(c.apCustomerID__c);
		}
		//# Find the corresponding SF IDs for the Adpoint Ids (whene applicable)
		Account[] existingAccounts = [select Id, AdPoint_Id__c from Account where AdPoint_Id__c in :accids];
		for (Account a : existingAccounts ) accMap.put(a.Adpoint_id__c, a.id);
		Contact[] existingContacts = [select Id, AdPoint_Id__c from Contact where AdPoint_Id__c in :conids];
		for (Contact c : existingContacts ) conMap.put(c.Adpoint_id__c, c.id);
		
		//# Set the SF Ids automatically
		for (AdPoint_Stage_Contact__c c : Trigger.new){
			if (conMap.ContainsKey(c.apID__c)) c.SF_Contact_Id__c = conMap.get(c.apId__c);
			if (accMap.ContainsKey(c.apCustomerID__c)) c.SF_Account_Id__c = accMap.get(c.apCustomerID__c);
		}
	}