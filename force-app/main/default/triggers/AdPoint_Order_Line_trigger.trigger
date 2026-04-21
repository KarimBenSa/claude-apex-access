trigger AdPoint_Order_Line_trigger on AdPoint_Order_Line__c (before insert, before update) {

	//# 
	//# Find the SalesForce Ids for parent Objects based on the AdPoint Ids.
	//# Normally we would do this with an Upsert using an External ID,
	//# but as this is being fired from an SSIS / ADO.Net wrapper from AdPoint,
	//# the Upsert / External Id options are not provided.
	//#	
	set<string> adPointOrderIds = new set<string>();
	map<string,AdPoint_order_header__c> AdPointorderMap = new map<string,AdPoint_order_header__c>();
	AdPoint_Order_Line__c[] linesToProcess = new AdPoint_Order_Line__c[]{};
	
	//#
	//# Find all the objects with null parent Adpoint Order Ids.
	//#
	for (AdPoint_Order_Line__c oh : Trigger.new )
	{		
		// 2015-05-08 Maros Sitko - Adpoint is using Online, but in Salesforce we use Digital
		if(oh.Ad_Type__c == 'Online') {
			oh.Ad_Type__c = 'Digital';
		}		
		if (oh.AdPoint_Order__c== null ||  oh.Opportunity__c == null)
		{
			adPointOrderIds.add(oh.AdPoint_parent_order_id__c);
			linesToProcess.add(oh);
		}
	}
	
	//#
	//# Now get the Order Ids based on the AdPoint Ids	
	//#
	
	
	AdPoint_order_header__c[] orders = [select Id,AdPoint_Id__c,Opportunity__c  
										from AdPoint_order_header__c 
										where AdPoint_Id__c in :adPointOrderIds];
	for (AdPoint_order_header__c o : orders) 
	{
		if (!AdPointorderMap.containsKey(o.AdPoint_Id__c)) AdPointorderMap.put(o.AdPoint_Id__c, o);
	}
	
	//#
	//# Final loop around, and update the ones with the blank Order
	//#
	for (AdPoint_Order_Line__c ol : linesToProcess)
	{		
		if (AdPointorderMap.containsKey(ol.AdPoint_parent_order_Id__c))
		{			
			if (ol.AdPoint_Order__c  == null) ol.AdPoint_Order__c = AdPointorderMap.get(ol.AdPoint_parent_order_Id__c).Id;
			if (ol.Opportunity__c == null) ol.Opportunity__c = AdPointorderMap.get(ol.AdPoint_parent_order_Id__c).Opportunity__c;			
		}
	}
	




}