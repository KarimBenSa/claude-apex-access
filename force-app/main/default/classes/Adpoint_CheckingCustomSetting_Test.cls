/**
* This test class verify requiared fields for Custom Setting and Field Mapping for Adpoint.
*
*/
@isTest(seeAlldata=true) 
private class Adpoint_CheckingCustomSetting_Test {

    static testMethod void customSettings() {
	     String emailRegex = '([a-zA-Z0-9_\\-\\.]+)@((\\[a-z]{1,3}\\.[a-z]{1,3}\\.[a-z]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})';
		 Pattern MyPattern = Pattern.compile(emailRegex);
		 
		 // Get instance from Adpoint Configuration
	     AdPoint_Configuration__c AdPointConfigurations = AdPoint_Configuration__c.getInstance();
	     
		     //Account Merge Notify
		     string adresses = AdPoint_Configuration__c.GetOrgDefaults().Account_Merge_Notify__c;
					if(string.isNotBlank(adresses) ) {// emails in corect format
						for(String emailAdress : adresses.split(',')){
							Matcher MyMatcher = MyPattern.matcher(emailAdress);
								system.assert(MyMatcher.matches(), 'Account Merge Notify contains invalid email adress/es: '+ emailAdress); 
						}
					}
					
			// Accounts To Process Per Batch
			system.assertNotEquals(null,AdPoint_Configuration__c.Accounts_Per_Batch__c,'Accounts To Process Per Batch is empty.'); 
			
			// PricebookId
			system.assertNotEquals(null, AdPointConfigurations.PricebookId__c,'PricebookId is empty.'); 
			list<Pricebook2> activepbs = [SELECT Id FROM Pricebook2 WHERE isActive = true AND id = :AdPointConfigurations.PricebookId__c LIMIT 1]; // if pricebook is active 
			
			// Service Account Name
			system.assertNotEquals(null,AdPointConfigurations.Service_Account_Name__c,'Service Account Name is empty.'); // user exist
			User u1 = [SELECT Id, Username FROM User WHERE Name = 'adpoint.sync' AND isActive = true LIMIT 1];
			system.assertEquals(u1.Username, AdPointConfigurations.Service_Account_Name__c,'User is not Adpoint Sync.' + AdPointConfigurations.Service_Account_Name__c); 
			
			// Service Base URL
			//system.assert(AdPointConfigurations.Service_Base_URL__c.contains('https://'),'Service Base URL has invalid format: ' + AdPointConfigurations.Service_Base_URL__c); //in future there is https:// in string
			
			// Sync Acc Service URL
			//system.assert(AdPointConfigurations.Sync_Acc_Service_URL__c.contains('https://'),'Sync Acc Service URL has invalid format: ' + AdPointConfigurations.Sync_Acc_Service_URL__c);//in future there is https:// in string
			
			// UI Integration Base URL
			//system.assert(AdPointConfigurations.UI_Integration_Base_URL__c .contains('http://'),'UI Integration Base URL has invalid format: ' + AdPointConfigurations.UI_Integration_Base_URL__c); //in future there is https:// in string
      
       
    } // customSettings()

  /**
   * This test method checks correct required values if mapping exists.
   */
    static testMethod void testValues() {
    	if(mapOfAdpointFieldMapping == null) {
    		fillFieldMappigMap();
    	}
    	
    	// Account						   Direction	Adpoint Stage Object				 AdPoint Stage Object Field			SFDC Object Field	
    	system.assert(checkIfMappingExist('outbound', 	'adpoint_stage_account__c', 		 'SF_Account_Id__c', 				'id'), 									'Id field is not corrected mapped.');
    	
    	// Contact
    	system.assert(checkIfMappingExist('outbound', 	'adpoint_stage_contact__c', 		'SF_Contact_Id__c', 				'id'), 									'Id field is not corrected mapped.');
    	system.assert(checkIfMappingExist('outbound', 	'adpoint_stage_contact__c', 		'SF_Account_Id__c', 				'AccountId'), 							'Id field is not corrected mapped.');
    	
    	// Opportunity
    	system.assert(checkIfMappingExist('outbound', 	'adpoint_stage_opportunity__c', 	'SF_Opportunity_id__c', 			'id'), 									'Id field is not corrected mapped.');
    	system.assert(checkIfMappingExist('outbound', 	'adpoint_stage_opportunity__c', 	'SF_Account_id__c', 				'AccountId'), 							'Id field is not corrected mapped.');
    	system.assert(checkIfMappingExist('outbound', 	'adpoint_stage_opportunity__c', 	'SF_Contact_ID__c', 				'AdPoint_SalesForce_Contact_Id__c'), 	'Id field is not corrected mapped.');
    	
    }// testValues()
  
  /**
   * This method return true if mapping individual objects (Direction, Adpoint Object, Adpoint Field,   ) was successful otherwise return false.
   */
    static boolean checkIfMappingExist(String direction, String APObject, String APfield, string SFField) {
    	map<string, map<string, AdPoint_Field_Mapping__c>> tempMapAFMByObject;
    	map<string, AdPoint_Field_Mapping__c> tempMapAFMByField;
    	AdPoint_Field_Mapping__c tempAFMRecord;
    	
    	tempMapAFMByObject = mapOfAdpointFieldMapping.get(direction.toLowerCase());
    	if(tempMapAFMByObject == null) { // field mapping for Direction
    		return false;
    	}  
    	
    	tempMapAFMByField = tempMapAFMByObject.get(APObject.toLowerCase());
    	if(tempMapAFMByField == null) { // field mapping for Adpoint Object
    		return false;
    	}	
    	
    	tempAFMRecord = tempMapAFMByField.get(APfield.toLowerCase());
    	if(tempAFMRecord == null) { // field mapping for Adpoint Field
    		return false;
    	} 
    	
    	if('adpoint_stage_'+tempAFMRecord.SalesForce_Object__c.toLowerCase()+'__c' != APObject) { 
    		return false; // field mapping for Adpoint Stage Object
    	}
    	
    	if(tempAFMRecord.SalesForce_Object_Field__c.toLowerCase() != SFField.toLowerCase()) { 
    		return false; // field mapping for Salesforce Object Field
    	}
    	
    	return true;
    } 
	
	/**
	* Map for field Mapping
	*/   
	static map< string, map<string, map<string, AdPoint_Field_Mapping__c>>> mapOfAdpointFieldMapping; 
		
	static void fillFieldMappigMap() {
		
			mapOfAdpointFieldMapping = new map < string, map<string, map<string, AdPoint_Field_Mapping__c>>>();
		    map<string, map<string, AdPoint_Field_Mapping__c>> tempMapAFMByObject;
		    map<string, AdPoint_Field_Mapping__c> tempMapAFMByField;
		    
			list<AdPoint_Field_Mapping__c> allAFMs = [SELECT a.SalesForce_Object__c, a.SalesForce_Object_Field__c, a.Id, a.Direction__c, a.AdPoint_Stage_Object__c, a.AdPoint_Stage_Object_Field__c 
														FROM AdPoint_Field_Mapping__c a ORDER BY a.Direction__c, a.SalesForce_Object__c];
			for(AdPoint_Field_Mapping__c  objAFM : allAFMs){
				if(mapOfAdpointFieldMapping.get(objAFM.Direction__c.toLowerCase()) == null){
					mapOfAdpointFieldMapping.put(objAFM.Direction__c.toLowerCase(), new map<string, map<string, AdPoint_Field_Mapping__c>>());
				} 
				tempMapAFMByObject = mapOfAdpointFieldMapping.get(objAFM.Direction__c.toLowerCase());  
				
				if(tempMapAFMByObject.get(objAFM.AdPoint_Stage_Object__c.toLowerCase()) == null){
					tempMapAFMByObject.put(objAFM.AdPoint_Stage_Object__c.toLowerCase(), new map<string, AdPoint_Field_Mapping__c>());
				}	
				tempMapAFMByField = tempMapAFMByObject.get(objAFM.AdPoint_Stage_Object__c.toLowerCase());	
				
				tempMapAFMByField.put(objAFM.AdPoint_Stage_Object_Field__c.toLowerCase(), objAFM);	
			}
	   
	   } //fillFieldMappigMap()
 
}