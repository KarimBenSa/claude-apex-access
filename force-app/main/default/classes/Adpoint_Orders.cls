public with sharing class Adpoint_Orders {
	public String oppId {get; set;}
	public Opportunity opp {get; set;}
	public String apCustomerID {get; set;}
	public String apOpportunityID {get; set;}
	public list<InnOrder> lstOrders {get; set;}
	public list<InnOLI> lstOLIs {get; set;}
	public list<InnOrderItem> lstOrderItems {get; set;}
	public string displayAdType {get; set;}
	public string displayAdforOrder {get; set;}
	public boolean showCanvas {get; set;}
	public String adForEdit {get; set;}
	public string displayCanvas {get; set;}
	public Adpoint_Order_Header__c newOrder {get; set;}
	public String newAds {get; set;}
	public String apOrderId {get; set;}
	public String orderOperation {get; set;}
	public map<String, Id> mapOrderSFDCIds {get; set;}
	
	public class InnOrder{
		public Adpoint_Order_Header__c ord {get; set;} 
		
		public InnOrder(Adpoint_Order_Header__c thisord){
			ord = thisord;
		} 
	}
	
	public class InnOli{
		public OpportunityLineItem oli {get; set;} 
		
		public InnOli(OpportunityLineItem thisoli){
			oli = thisoli;
		} 
	}
	
	public class InnOrderItem{
		public AdPoint_Order_Line__c Oitem {get; set;} 
		
		public InnOrderItem(AdPoint_Order_Line__c thisOI){
			Oitem = thisOI;
		} 
	}
	
	public Adpoint_Orders(){
		if(ApexPages.currentPage().getParameters().get('id') != null){
			oppId = ApexPages.currentPage().getParameters().get('id');
		}
		opp = [SELECT Id, Name, AdPoint_Id__c, AccountId, AdPoint_Customer_Id__c FROM Opportunity WHERE Id = :oppId];
		apCustomerID = opp.AdPoint_Customer_Id__c;
		apOpportunityID = opp.AdPoint_Id__c;
		lstOrders = new list<InnOrder>();
		lstOrderItems = new list<InnOrderItem>();
		showCanvas = false;
		loadOrders();
		
		newOrder = new Adpoint_Order_Header__c(AdPoint_Customer_Id__c = opp.AdPoint_Customer_Id__c, AdPoint_Opportunity_Id__c = opp.AdPoint_Id__c, Account__c = opp.AccountId, Opportunity__c = oppId);
		newAds = '';
	}
	
	public void loadOrders(){
		if(oppId == null) return;
		set<String> required = new set<String>{'adpoint_id__c'};
		
		String query = 'SELECT ';
        for(Schema.FieldSetMember f : this.getOrderFields()) {
        	if(!required.contains(f.getFieldPath().tolowercase())) {
            	query += f.getFieldPath() + ', ';
        	}
        }
        query += 'AdPoint_Id__c,Id FROM Adpoint_Order_Header__c WHERE Opportunity__c = :oppId';
        lstOrders.clear();
        mapOrderSFDCIds = new map<String, Id>();
        for(Adpoint_Order_Header__c objOrder : Database.query(query)){
        	lstOrders.add(new InnOrder(objOrder));
        	mapOrderSFDCIds.put(objOrder.AdPoint_Id__c, objOrder.Id);
        }
	}
	
	public void loadAds(){
		//showCanvas = false;
		/*if(displayAdforOrder == null || displayAdforOrder == ''){
			return;
		}*/
		/*String query = 'SELECT Id, PricebookEntry.Product2.Name, PricebookEntry.Product2.Id, Digital_Size__c, Digital_Size_Id__c,Digital_Ad_Type__c,Digital_Ad_Type_Id__c, Digital_Volume__c, PositionSection__c, PositionSection_Id__c';
        /*for(Schema.FieldSetMember f : this.getOLIFields()) {
            query += f.getFieldPath() + ', ';
        }
        query += ' FROM OpportunityLineItem WHERE AdPoint_Order_Id__c = :apOrderId';
        lstOLIs.clear();
        for(OpportunityLineItem objOLI : Database.query(query)){
        	lstOLIs.add(new InnOLI(objOLI));
        }*/
        Id orderId = mapOrderSFDCIds.get(apOrderId); 
        String query = 'SELECT Id, AdPoint_Id__c, AdPoint_Order__c, Ad_Type__c, Ad_Name__c, Ad_Size__c, Agency_Gross__c, Publication__c, Starts__c, Ends__c, Gross_Price__c, Net_Price__c, Sales_Package__c, Section__c';
        query += ' FROM AdPoint_Order_Line__c WHERE AdPoint_Order__c = :orderId';
        system.debug(LoggingLevel.Error, query);
        system.debug(LoggingLevel.Error, orderId);
        lstOrderItems.clear();
        for(AdPoint_Order_Line__c orderLine : Database.query(query)){
        	lstOrderItems.add(new InnOrderItem(orderLine));
        }
	}
	
	public void newAd(){
		adForEdit = null;
	}
	
	public List<Schema.FieldSetMember> getOrderFields() {return null;
       // return SObjectType.Adpoint_Order_Header__c.FieldSets.Adpoint_Order.getFields();
    }
    
    public void upsertOrder(){
		Boolean newO = true;
		newOrder.Id = null;
		/*if(newOrder.Id != null){
			newO = false;
		}*/
		
		upsert newOrder AdPoint_Id__c;
		if(newO) {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Order was created.'));
		} else {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Order was edited.'));
		}
		loadOrders();
		newOrder = new Adpoint_Order_Header__c(AdPoint_Customer_Id__c = opp.AdPoint_Customer_Id__c, AdPoint_Opportunity_Id__c = opp.AdPoint_Id__c, Account__c = opp.AccountId, Opportunity__c = oppId);
	}
	
	public void upsertAd(){
		list<AdPoint_Order_Line__c> lstAds = new list<AdPoint_Order_Line__c>();
		list<map<String, Object>> jsonListOfAds = deserializeJSON(newAds); // map contains lowe case keys!!!!
		for(map<String, Object> obj : jsonListOfAds) {
			lstAds.add(new AdPoint_Order_Line__c(
				AdPoint_Id__c = String.valueOf(obj.get('orderitemid')), 
				AdPoint_Order__c = mapOrderSFDCIds.get(apOrderId), 
				Opportunity__c = oppId,
				Ad_Type__c = displayAdType,
				Ad_Name__c = String.valueOf(obj.get('adname')),
				// obj.Pattern,
				Ad_Size__c = String.valueOf(obj.get('adsize')),
				Agency_Gross__c = double.valueOf(obj.get('agencygross')),
				Publication__c = String.valueOf(obj.get('edition')),
				Ends_On__c = DateTime.valueOf(String.valueOf(obj.get('enddate')) + ' 23:59:00'),
				Gross_Price__c = double.valueOf(obj.get('grossprice')),
				//Net_Price__c = obj.InvoiceableNetPrice,
				//obj.IssueName
				//ItemNumber
				Net_Price__c = double.valueOf(obj.get('netprice')),
				//obj.PublDate
				Sales_Package__c = String.valueOf(obj.get('section')),
				Section__c = String.valueOf(obj.get('section')),
				Starts_On__c = DateTime.valueOf(String.valueOf(obj.get('startdate')) + ' 00:00:00')
			));
		}
		system.debug(LoggingLevel.Error, lstAds);
		Boolean newO = true;
		/*if(lstAds.Id != null){
			newO = false;
		}*/
		
		upsert lstAds AdPoint_Id__c;
		if(newO) {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Ad was saved.'));
		} else {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Ad was saved.'));
		}
		loadOrders();
		loadAds();
		newAds = '';
	}
	
	public static list<map<String, Object>> deserializeJSON(String myJSON){
    	list<map<String, Object>> result = new list<map<String, Object>>();
    	map<String, Object> tempMap;
    	map<String, Object> jsonMap;
	
			list<Object> lstObjs = (list<Object>)JSON.deserializeuntyped(myJSON);
			for(Object obj : lstObjs) {
				jsonMap = (map<String, Object>)obj;
				tempMap = new map<String, Object>();
				for(String mapKey : jsonMap.keySet()){
					tempMap.put(mapKey.toLowerCase(), jsonMap.get(mapKey));
				}
				result.add(tempMap);
			}

		
		if(result.isEmpty()) {
			return null;
		} else {
			return result;
		}
    }
    
    public List<Schema.FieldSetMember> getOLIFields() {return null;
       /* if(displayAdType == 'display') {
			return this.getOLIDisplayFields();
		} else if(displayAdType == 'online') {
			return this.getOLIOnlineFields();
		} else if(displayAdType == 'classified') {
			return this.getOLIClassifiedFields();
		} else {
			return null;
		}*/
    }
    
    public List<Schema.FieldSetMember> getOLIDisplayFields() {return null;
        //return SObjectType.OpportunityLineItem.FieldSets.Adpoint_OLIDisplay.getFields();
    }
    
    public List<Schema.FieldSetMember> getOLIOnlineFields() {return null;
        //return SObjectType.OpportunityLineItem.FieldSets.Adpoint_OLIOnline.getFields();
    }
    
    public List<Schema.FieldSetMember> getOLIClassifiedFields() {return null;
        //return SObjectType.OpportunityLineItem.FieldSets.Adpoint_OLIClassified.getFields();
    }
}