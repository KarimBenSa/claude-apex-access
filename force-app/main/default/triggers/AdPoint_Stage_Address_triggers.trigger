/**
  Trigger to get all the AdPoint Ids. Find the corresponding SF IDs for the Adpoint Ids (whene applicable). Set the SF Ids automatically from AdPoint_Stage_Address__c.
  Created: month day,year
*/
  trigger AdPoint_Stage_Address_triggers on AdPoint_Stage_Address__c (before insert, before update) {
    set<string> accids = new set<string>();
    set<string> adrids = new set<string>();
    map<string,id> accMap = new map<string,id>();
    map<string,id> adrMap = new map<string,id>();
    
    //# Get all the AdPoint Ids
    for (AdPoint_Stage_Address__c a : Trigger.new){  
      if (a.apID__c != null) adrIds.add(a.apID__c);
      if (a.apCustomerID__c != null) accIds.add(a.apCustomerID__c);
    }
    
    //# Find the corresponding SF IDs for the Adpoint Ids (whene applicable)
    Account[] existingAccounts = [select Id, AdPoint_Id__c from Account where AdPoint_Id__c in :accids];
    for (Account a : existingAccounts) accMap.put(a.Adpoint_id__c, a.id);
    AdPoint_Address__c[] existingAddresses = [select Id, AdPoint_ID__c from AdPoint_Address__c where AdPoint_ID__c in :adrids];
    for (AdPoint_Address__c a : existingAddresses) adrMap.put(a.AdPoint_ID__c, a.id);
    
    //# Set the SF Ids automatically
    for (AdPoint_Stage_Address__c a : Trigger.new){
      if (adrMap.ContainsKey(a.apID__c)) a.SF_Address_Id__c = adrMap.get(a.apId__c);
      if (accMap.ContainsKey(a.apCustomerID__c)) a.SF_Account_Id__c = accMap.get(a.apCustomerID__c);
    }
  }