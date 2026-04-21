/**
* Controller for page Adpoint_Book_Ads.page. It's for comunicate with Adpoint throw canvas technology.
* @autor Maros Sitko (maros.sitko@lineup.com)
* @autor Pavol Pilc
* Created: 2015
*/

public with sharing class Adpoint_Book_Ads {
	public Id accid {get; set;}
	public Id oppid {get; set;}
	public String AdOppid {get; set;}
	public String returnURL {get; set;}
	public String displayCanvas {get; set;}
	public String title {get; set;}
	public String newAdsFromAp {get; set;}
	public String newOrderFromAp {get; set;}
	public String adForEdit {get; set;}
	public String Adtype {get; set;}
	public String apOrderId {get; set;}
	public Boolean showErrorButtons {get; set;}
	public String adminErrorMessage {get; set;}
	public String ignoreOrderId {get; set;}
	public String AdResult {get; set;}
	public OrderRecord newOrder {get; set;}
	public String NameOrder  {get; set;}
	public String RefNumOrder {get; set;}
	public String usedCurrency {get; set;}

	public Adpoint_Book_Ads(){
		displayCanvas = 'showBooking';
		title = Label.Booking_Ads;

		// get paramaters from ApexPages
		if(ApexPages.currentPage().getParameters().get('accid') != null && ApexPages.currentPage().getParameters().get('accid') != ''){
			accid = ApexPages.currentPage().getParameters().get('accid');
			returnURL = '/'+accid;
		}
		else if(ApexPages.currentPage().getParameters().get('oppid') != null && ApexPages.currentPage().getParameters().get('oppid') != ''){
			// get paramaters (opportunity id) from ApexPages
			oppid = ApexPages.currentPage().getParameters().get('oppid');
			returnURL = '/'+oppid;
			// Obtain values from current opportunity based on id from ApexPages
			list<Opportunity> lstOpp = new list<Opportunity>([SELECT Id, Adpoint_Id__c, Adpoint_Booking_Requires__c, Adpoint_Default_Order_Id__c FROM Opportunity WHERE Id = :oppid]);
			// If opportunity doesn't exist display error message
			if(lstOpp.isEmpty()) {
				ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Opp_Not_Exist_Or_Id_wrong));
				displayCanvas = null;
				return;
			}
			// If Adpoint Booking Requires isn't ok, display error message
			if(lstOpp[0].Adpoint_Booking_Requires__c != 'OK') {
				system.debug(logginglevel.error,'Adpoint_Booking_Requires__c: ' + lstOpp[0].Adpoint_Booking_Requires__c);
				ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Requirements_Eliminate_Before_Adding + '<br><br>' + lstOpp[0].Adpoint_Booking_Requires__c));
				displayCanvas = null;
				return;
			}
			AdOppid = lstOpp[0].Adpoint_Id__c;
			ignoreOrderId = lstOpp[0].Adpoint_Default_Order_Id__c;
			usedCurrency = 'EUR';
		}
		// If opportunity id is missing, display error message
		else {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Acc_Or_Opp_Id_Missing));
			displayCanvas = null;
			return;
		}
	}

	/**
        Method for parsed jason to simple form and called method for the processing of these data
    */
	public void bookAd(){
		list<String> results = AdResult.split(':');
		system.debug(logginglevel.error,'results[0]' +results[0]);
		// Condition whether result from AdPoint is correct. If result is not correct display error message.
		/*if(!Adpoint_Canvas_Helper.isNumber(results[results.size()-1]) && results[0] != 'OK') { //ToDo po uprave posielaneho parametra, ODKOMENTOVAT !!
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Err_From_Adpoint + '<b>'+results[results.size()-1]+'</b>.' + Label.Contact_Admin));
			showErrorButtons = true;
			adminErrorMessage = Label.Err_From_Adpoint + AdResult;
			contactAdmin();
			return; //AS-uncommented
		}*/
		list<AdPoint_Order_Line__c> lstAds = new list<AdPoint_Order_Line__c>();
		list<map<String, Object>> jsonOrder;
		system.debug(logginglevel.error,'newOrderFromAp' + newOrderFromAp);
		try {
			// make list of objects from one order by adding [] in json format, because deserializeJSON() method need list of objects
			jsonOrder = Adpoint_Canvas_Helper.deserializeJSON('['+newOrderFromAp+']'); // map contains lower case keys!!!!
		}
		// Problem with getting information from AdPoint.
		catch (Exception ex){
			system.debug(loggingLevel.ERROR,'padol na 91'); //AS-added-debug
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Problem_With_Response + ex.getMessage()));
			showErrorButtons = true;
			adminErrorMessage = Label.Order_Not_Decoded + ex.getMessage();
			contactAdmin();
			return;
		}
		// No response from AdPoint or not correct order response
		if(jsonOrder == null) {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.No_Order_Response + newAdsFromAp));
			showErrorButtons = true;
			adminErrorMessage = Label.No_Order_Response + '<br>'+String.valueOf(newOrderFromAp);
			contactAdmin();
			return;
		}
		// Obtain information about current order
		apOrderId = String.valueOf(jsonOrder[0].get('orderid')); // need it for error message if there will be any error
		NameOrder = String.valueOf(jsonOrder[0].get('name'));
		RefNumOrder = String.valueOf(jsonOrder[0].get('RefNum'));



		// insert Ads
		list<map<String, Object>> jsonListOfAds;
		system.debug(logginglevel.error,'newOrderFromAp' + newAdsFromAp);
		// Parse json from AdPoint
		try {
			newAdsFromAp = AdPoint_LegacyCompatibilityUtils.ConvertJsonDataToLegacyFormat(newAdsFromAp);
			// List jsonListOfAds filled with parse JSON.
			jsonListOfAds = Adpoint_Canvas_Helper.deserializeJSON(newAdsFromAp); // map contains lower case keys!!!!
			system.debug(loggingLevel.ERROR,jsonListOfAds); //AS-added-debug
		}
		// Problem with getting information from AdPoint.
		catch (Exception ex){
			system.debug(loggingLevel.ERROR,'padol na 124'); //AS-added-debug
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Problem_With_Response + ex.getMessage()));
			showErrorButtons = true;
			adminErrorMessage = Label.Problem_With_Deserialize_Response + ex.getMessage();
			contactAdmin();
			return;
		}
		// No response from AdPoint or not correct response from AdPoint
		if(jsonListOfAds == null || jsonListOfAds.isEmpty()) {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.No_JSON_Response + newAdsFromAp));
			showErrorButtons = true;
			adminErrorMessage = Label.No_JSON_Response_Ads + newAdsFromAp;
			contactAdmin();
			return;
		}
		// Call a method for writing data from AdPoint
		CreateAdpointOrderLines(jsonListOfAds);
	}

	/**
        Method to fill an object with data from the AdPoint
        @param		jsonListOfAds			List which contains parsing data from AdPoint
    	@return

    */
	private void CreateAdpointOrderLines(list<map<String, Object>> jsonListOfAds){
		// New list for AdPoint_Stage_Ad__c
		list<AdPoint_Stage_Ad__c> lstAds = new list<AdPoint_Stage_Ad__c>();
		//list<OpportunityLineItem> lstOLIs = new list<OpportunityLineItem>();
		AdPoint_Stage_Ad__c tempAd;
		String adTypeTemp;
		Integer neworderid;

		// Loop for filled new object with data from AdPoint
		for(map<String, Object> obj : jsonListOfAds) {
            if ((obj.get('nationalad')) != 'LOC') {
			tempAd = AdPoint_LegacyCompatibilityUtils.GenerateStageAdFromJson(obj,
					null, apOrderId, neworderid, NameOrder, RefNumOrder, oppid, accid, usedCurrency
			);
            }     
			// Call external method for obtain type (0 - 'Display' 1 - 'Classified', 2 - 'Digital', 3 - 'Radio', 4 - 'TV', 5 - 'Insert')
			//			adTypeTemp = Adpoint_Canvas_Helper.getPatterName(Integer.valueOf(obj.get('adpattern')));
			//			system.debug(loggingLevel.ERROR,obj.get('adtype')); //AS-added-debug
			//			system.debug(loggingLevel.ERROR,obj); //AS-added-debug
			//			// Created new record
			//			tempAd = new AdPoint_Stage_Ad__c(
			//				AdPattern__c = adTypeTemp,
			//            	AdSize__c = String.valueOf(obj.get('adsize')),
			//                AdStatus__c = String.valueOf(obj.get('adstatus')),
			//                AdType__c = adTypeTemp,//(obj.get('adtype') != null) ? String.valueOf(obj.get('adtype')) : '3rd Party Display Advtg (Int)', //ToDo Default settings
			//                Edition__c = (obj.get('edition')!= null) ? String.valueOf(obj.get('edition')) : 'Media',  //ToDo Default settings
			//                EditionID__c = (obj.get('editionid') != null) ? String.valueOf(obj.get('editionid')) : '2', //ToDo Default settings
			//                EndDate__c = (obj.get('enddate') != null) ? Date.valueOf(String.valueOf(obj.get('enddate'))) : null,
			//                GrossPrice__c = ((Decimal)Double.valueOf(obj.get('grossprice'))).setScale(2, RoundingMode.HALF_UP),
			//                IssueName__c = String.valueOf(obj.get('issuename')),
			//                MaterialName__c = (obj.get('materialname') != null) ? String.valueOf(obj.get('materialname')): null,
			//                NetPrice__c = ((Decimal)Double.valueOf(obj.get('netprice'))).setScale(2, RoundingMode.HALF_UP),
			//                OrderID__c = (apOrderId == null) ? neworderid : Long.valueOf(apOrderId), //apOrderId
			//                OrderItemID__c = String.valueOf(obj.get('orderitemid')),
			//                PublDate__c = (obj.get('publdate') != null) ? DateTime.valueOfGmt(String.valueOf(obj.get('publdate')) + ' 00:00:00') : null,
			//                QuantityOrdered__c = (obj.get('quantityordered') != null) ? Integer.valueOf(obj.get('quantityordered')) : null, //ToDo Default settings
			//                Section__c = String.valueOf(obj.get('section')),
			//                OppId__c = oppid,
			//                Opportunity__c = oppid,
			//                AccId__c = accid,
			//                // Order
			//                Name__c = NameOrder,
			//                RefNum__c = RefNumOrder,
			//                OrderIdHeader__c = apOrderId,
			//                currency__c = usedCurrency
			//
			//			);
			//            if(adTypeTemp == 'Digital') {
			//                tempAd.StartDate__c = (obj.get('startdate') != null) ? Date.valueOf(String.valueOf(obj.get('startdate'))) : null;
			//            } else if(adTypeTemp == 'Display' || adTypeTemp == 'Classified'){
			//                tempAd.StartDate__c = (obj.get('publdate') != null) ? Date.valueOf(String.valueOf(obj.get('publdate'))) : null;
			//            } else if(adTypeTemp == 'Insert'){
			//                tempAd.StartDate__c = (obj.get('publdate') != null) ? Date.valueOf(String.valueOf(obj.get('publdate'))) : null;
			//            }
			lstAds.add(tempAd);
		}


		adForEdit = lstAds[0].OrderItemID__c;
		adType = lstAds[0].AdType__c;

		system.debug(LoggingLevel.Error, lstAds);

		// Insert new record to AdPoint Stage Ad
		try {
			Database.insert(lstAds);
		} catch (Exception ex){
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Issue_With_Err+ ex.getMessage()));
			showErrorButtons = true;
			adminErrorMessage = Label.Issue_With_Err + ex.getMessage();
			contactAdmin();
			return;
		}
		// Display message when insert record to DB was successful.
		if(lstAds.size() == 1) {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, Label.Ad_Was_Booked));
		} else if(lstAds.size() > 1) {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, Label.Ads_Were_Booked));
		}
	}

	public String getCanvasParams(){
		if(displayCanvas == null) {
			return null;
		}

		prepareOrder(oppid);

		JSONGenerator gen = JSON.createGenerator(true);
		gen.writeStartObject();
		gen.writeStringField('Operation', 'MoveAdsBetweenOrders');
		gen.writeStringField('FormMode', 'SFDC');
		gen.writeStringField('OpportunityID', AdOppid);
		gen.writeObjectField('NewOrder', newOrder);
		gen.writeEndObject();
		gen.close();

		return gen.getAsString();
	}

	/**
  *   Method on prepare Order
  *   @param	oppid

  */
	private void prepareOrder(Id oppid){
		// Declare variable
		newOrder = new OrderRecord();
		// If opportunity id isn't null
		if(oppid != null) {
			Opportunity opp;
			list<Opportunity> lstOpps = [SELECT Id, AdPoint_Customer_Id__c, AdPoint_Media_Agency_Id__c, AdPoint_Opportunity_Contact__c,
			Adpoint_Order_Name__c, AdPoint_OrderType_Isconsolidated__c, AdPoint_Id__c, Adpoint_Currency__c,
			PO_Reference__c, Client_Product_and_id__c, NMR_Major_Cat__c, Is_Consolidated_Order__c,Media_Agency__c,
			Media_Agency__r.Payment_Type__c, Account.Payment_Type__c, Account.Credit_Status__c,
			Account.AdPointPaymentConditions__c, Media_Agency__r.AdPointPaymentConditions__c  FROM Opportunity WHERE Id = :oppid];
			if(lstOpps.isEmpty()){
				ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Opp_Id_Not_Exist));
				return;
			}
			opp = lstOpps[0];
			// Created new Order record
			newOrder.CustomerID = Integer.valueOf(opp.AdPoint_Customer_Id__c); // Integer
			newOrder.MediaAgencyID = string.isBlank(opp.AdPoint_Media_Agency_Id__c) ? 0 : Integer.valueOf(opp.AdPoint_Media_Agency_Id__c); // Integer
			newOrder.ContactID = string.isBlank(opp.AdPoint_Opportunity_Contact__c) ? 0 : Integer.valueOf(opp.AdPoint_Opportunity_Contact__c); // Integer
			newOrder.OrderName = Adpoint_Canvas_Helper.cutString(opp.Adpoint_Order_Name__c,80,'.'); // String
			newOrder.PipelineID = (opp.AdPoint_Id__c == null) ? 0 : Integer.valueOf(opp.AdPoint_Id__c); // Integer
			newOrder.CurrencyID = Integer.valueOf(opp.Adpoint_Currency__c); // Integer
			newOrder.RefNo1 = opp.PO_Reference__c; // String
			newOrder.RefNo2 = null; // String
			newOrder.BrandName = opp.Client_Product_and_id__c; // String
			//newOrder.MarketLocalName = opp.NMR_Major_Cat__c; // String
			newOrder.MarketID = 0; // Integer
			if(Integer.valueOf(opp.AdPoint_OrderType_Isconsolidated__c) == 3) {
				newOrder.AutoCalculatePrepayment = 1; // Boolean
			} else {
				newOrder.AutoCalculatePrepayment = 0; // Boolean
			}
			String paymentType;
			if(opp.Media_Agency__c == null || opp.AdPoint_Media_Agency_Id__c == '0'){
				paymentType = opp.Account.Payment_Type__c;
				newOrder.InvoiceTo = 'customer';
				newOrder.PaymentConditions = opp.Account.AdPointPaymentConditions__c; // String
			} else {
				paymentType = opp.Media_Agency__r.Payment_Type__c;
				newOrder.InvoiceTo = 'agency'; // String
				newOrder.PaymentConditions = opp.Media_Agency__r.AdPointPaymentConditions__c; // String
			}
			if(paymentType == Label.Acc_Payment_Type_Pre_pay_Order) {
				newOrder.PrepaymentRequiredCode = 1;
			} else if(paymentType == Label.Acc_Payment_Type_Pre_pay_Ad) {
				newOrder.PrepaymentRequiredCode = 2;
			} else {
				newOrder.PrepaymentRequiredCode = 0;
			}


			newOrder.InvoicingOfficeID = 1;
			if(opp.Account.Credit_Status__c.toUpperCase() == Label.Acc_Credit_Status_HOLD || opp.Account.Credit_Status__c.toUpperCase() == Label.Acc_Credit_Status_STOP) {
				newOrder.CreditCheck = 1; // Integer 0/1
			} else {
				newOrder.CreditCheck = 0; // Integer 0/1
			}

			if(opp.Is_Consolidated_Order__c) {
				newOrder.InvoicingMethod = 'ByOrder';
				newOrder.InvoicingOption = 'MultiChannel';
				newOrder.InvoiceType = 0; //2;MAN20200907
			} else {
				newOrder.InvoicingMethod = 'ByAd';
				newOrder.InvoicingOption = 'SingleChannel';
				newOrder.InvoiceType = 0; //1;MAN20200907
			}
		}
	}

	/**
        Method is called from the page when the user clicks on an error in the "Contact Administrator"
    */
	public void messageAboutcontactAdmin(){
		ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, Label.Admin_Informed_About_Err + '<a href="' +returnURL+'">'+Label.Close+'</a>'));
		showErrorButtons = false;
	}

	/**
        Method to fill error object with missing data and contact administrator
    */
	public void contactAdmin(){
		system.debug('dbg : contact Admin');
		//String retURL = 'apex/Adpoint_Ads?';
		String retURL = 'apex/Adpoint_Book_Ads?';
		String objType = 'Opportunity';
		String objID = '';
		if(adtype != null) {
			retURL += 'adtype='+adtype;
		}
		if(oppid != null) {
			retURL += '&oppid='+oppid;
			objID = oppid;
		}

		if(apOrderId != null) {
			retURL += '&orderid='+apOrderId;
		}
		retURL += '&orderadid='+adForEdit;

		Adpoint_Canvas_Helper.addErrorLog(objType, objID, title, adForEdit,  adminErrorMessage, 'Order:<br>'+newOrderFromAp+'<br><br>Ads:<br>'+newAdsFromAp, retURL);
		// Created new record
		if(adminErrorMessage != null){
			AdPoint_Error__c adpError = new AdPoint_Error__c(
					AdPoint_Id__c = (adForEdit == null ? null : adForEdit.left(50)),
					Error_Message__c = adminErrorMessage,
					External_link_to_object__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + objID,
					Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + retURL,
					Object_Type__c = objType,
					Status__c = 'Reported',
					Stack_Trace__c = 'Adpoint_Books_Ads',
					Received_data__c = Label.Orders + '<br>'+newOrderFromAp+'<br><br>'+Label.Ads +':<br>'+newAdsFromAp
			);
			// Insert error messages to Db
			insert adpError;
		}
	}

	public class OrderRecord {
		public Integer CustomerID {get; set;}
		public Integer MediaAgencyID {get; set;}
		public Integer ContactID {get; set;}
		public String OrderName {get; set;}
		public Integer InvoicingOfficeID {get; set;}
		public Integer PipelineID {get; set;}
		public Integer CurrencyID {get; set;}
		public String RefNo1 {get; set;}
		public String RefNo2 {get; set;}
		public String BrandName {get; set;}
		public String MarketLocalName {get; set;}
		public Integer MarketID {get; set;}
		public Integer PrepaymentRequiredCode {get; set;}
		public Integer AutoCalculatePrepayment {get; set;}
		public Integer CreditCheck {get; set;}
		public String InvoiceTo {get; set;}
		public String InvoicingMethod {get; set;}
		public String InvoicingOption {get; set;}
		public Integer InvoiceType {get; set;}
		public String PaymentConditions {get; set;}
		public String Enforce1OrderPerInvoice {get; set;}
	}
}