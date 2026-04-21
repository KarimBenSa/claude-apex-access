/**
	Trigger to get the AdPoint Ids. Find the corresponding SF IDs for the Adpoint Ids (when applicable) and set the SF Ids automatically from AdPoint_Stage_Opportunity__c.
	Created: month day,year
*/
	trigger AdPoint_Stage_Opportunity_Triggers on AdPoint_Stage_Opportunity__c (before insert, before update) {
	set<string> accids = new set<string>();
		set<string> oppids = new set<string>();
		map<string,id> accMap = new map<string,id>();
		map<string,id> oppMap = new map<string,id>();
		
		//# Get all the AdPoint Ids
		for (AdPoint_Stage_Opportunity__c o: Trigger.new){	
			if (o.apID__c != null) oppIds.add(o.apID__c);
			if (o.apCustomerID__c != null) accIds.add(o.apCustomerID__c);
		}
		//# Find the corresponding SF IDs for the Adpoint Ids (when applicable)
		Account[] existingAccounts = [select Id, AdPoint_Id__c from Account where AdPoint_Id__c in :accids];
		for (Account a : existingAccounts ) accMap.put(a.Adpoint_id__c, a.id);
		Opportunity[] existingOpps = [select Id, AdPoint_Id__c from Opportunity where AdPoint_Id__c in :oppids];
		for (Opportunity o : existingOpps ) oppMap.put(o.Adpoint_id__c, o.id);
	
		//# Set the SF Ids automatically
		for (AdPoint_Stage_Opportunity__c o : Trigger.new){
			if (oppMap.ContainsKey(o.apID__c)) o.SF_Opportunity_ID__c = oppMap.get(o.apId__c);
			if (accMap.ContainsKey(o.apCustomerID__c)) o.SF_Account_Id__c = accMap.get(o.apCustomerID__c); 	
		}
	}