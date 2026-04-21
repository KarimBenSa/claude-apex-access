/**
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
*/

public without sharing class Adpoint_Canvas_Helper {
    
    /**
        Public static method to get Patter Name.
       @see                         Adpoint_Canvas_Helper.cls, Adpoint_Ads.cls, Adpoint_Book_Ads.cls                    
       @param    patterNumber       Number of Object Pattern
       @return   string             Based on the patterNumber:
                                    0   -   'Display' ad
                                    1   -   'Classified' ad
                                    2   -   'Digital/Online' ad
                                    3   -   'Radio' ad
                                    4   -   'TV' ad
                                    5   -   'Insert'
    */
    public static String getPatterName(Integer patterNumber){
        if(patterNumber == 0) {
            return Label.Display;
        } else if(patterNumber == 1) {
            return Label.Classified;
        } else if(patterNumber == 2) {
            return Label.Digital; // Online
        } else if(patterNumber == 3) {
            return Label.Radio;
        } else if(patterNumber == 4) {
            return Label.TV;
        } else if(patterNumber == 5) {
            return Label.Insert;
        } else {
            return null;
        }
    }
    
    /**
        Public static method get Id of confimed status for adpoint.
        @see                Adpoint_Canvas_Helper.cls, Adpoint_Ads.cls
        @param      null
        @return     Id      Id of confirmed status for adpoint
    */
    public static String getConfirmedStatusId(){
        return '2';
    }
    
    /**
        Public static method get adpoint id of currency based on salesforce currency iso code.
        @see                        Adpoint_Canvas_Helper.cls, Adpoint_Ads.cls
        @param      currencyCode    String      
        
        @return     integer         Adpoint id of currency based on:
                                    BRL return 1,
                                    CAD return 2, 
                                    CLP return 3, 
                                    CZK return 4, 
                                    DKK return 5, 
                                    EUR return 6, 
                                    SEK return 7, 
                                    GBP return 8, 
                                    HKD return 9, 
                                    HRK return 10, 
                                    HUF return 11, 
                                    KRW return 12,
                                    MXN return 13,
                                    PLN return 14, 
                                    USD return 15, 
                                    RUB return 16, 
                                    GTQ return 17, 
                                    COP return 18, 
                                    CNY return 19, 
                                    NIO return 20,
                                    for other return 8
        
    */
    public static Integer getAdpointCurrency(String currencyCode){
        return  (currencyCode == 'BRL') ? 1 :
                (currencyCode == 'CAD') ? 2 :
                (currencyCode == 'CLP') ? 3 :
                (currencyCode == 'CZK') ? 4 :
                (currencyCode == 'DKK') ? 5 :
                (currencyCode == 'EUR') ? 6 :
                (currencyCode == 'SEK') ? 7 :
                (currencyCode == 'GBP') ? 8 :
                (currencyCode == 'HKD') ? 9 :
                (currencyCode == 'HRK') ? 10 :
                (currencyCode == 'HUF') ? 11 :
                (currencyCode == 'KRW') ? 12 :
                (currencyCode == 'MXN') ? 13 :
                (currencyCode == 'PLN') ? 14 :
                (currencyCode == 'USD') ? 15 :
                (currencyCode == 'RUB') ? 16 :
                (currencyCode == 'GTQ') ? 17 :
                (currencyCode == 'COP') ? 18 :
                (currencyCode == 'CNY') ? 19 :
                (currencyCode == 'NIO') ? 20 : 8;
                 
    }
    
    /**
        Public static method for deserialize JSON objects which are returned from adpoint.
        
        @see                                Adpoint_Canvas_Helper.cls
        @param      String JSONresponse     String with JSON objects for deserialize.
        @return     List of objects.        Values of object are stored in map.
    */
    public static list<map<String, Object>> deserializeJSON(String JSONresponse){
        list<map<String, Object>> result = new list<map<String, Object>>();
        map<String, Object> tempMap;
        map<String, Object> jsonMap;
        
        // deserialize JSON into list of objects
        list<Object> lstObjs = (list<Object>)JSON.deserializeuntyped(JSONresponse);
        // put values of object into map
        for(Object obj : lstObjs) {
            jsonMap = (map<String, Object>)obj;
            tempMap = new map<String, Object>();
            for(String mapKey : jsonMap.keySet()){
                tempMap.put(mapKey.toLowerCase(), jsonMap.get(mapKey));
            }
            result.add(tempMap);
        }
        
        system.debug(loggingLevel.ERROR,result); //AS-added-debug

        if(result.isEmpty()) {
            return null;
        } else {
            return result;
        }
    }
    /**
        Method to create error in Adpoint Canvas Error.
        @see                    Adpoint_Canvas_Helper.cls, Adpoint_Ads.cls, Adpoint_Book_Ads.cls
        @param ObjType          String object type
        @param SFDCId           String Id from SFDC
        @param processName      String Process name
        @param adPointId        String AdPoint Id
        @param msg              String message
        @param resp             String response
        @param fixURL           String FixURL address
        @return 
    */
    public static void addErrorLog(String ObjType, String SFDCId, String processName, String adPointId,  String msg, String resp, String fixURL){
        system.debug(URL.getSalesforceBaseUrl().toExternalForm() + '/');
        // print full error message into LOGS
        system.debug(loggingLevel.ERROR, msg);
        
        Adpoint_Canvas_Error__c imLog = new Adpoint_Canvas_Error__c();
                imLog.AdPoint_Id__c = (adPointId == null ? null : adPointId.left(50));
                imLog.AdPoint_Process_Name__c = processName;
                imLog.Object_Type__c = ObjType;
                imLog.Error_Message__c = (msg != null) ? msg.replace('<br>', '\n').left(Adpoint_Canvas_Error__c.Error_Message__c.getDescribe().getLength()) : null;
                imLog.Object_SFDC_Id__c = SFDCId;
                imLog.Fix_URL__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + fixURL;
                imLog.json__c = (resp != null) ? resp.replace('<br>', '\n') : null;
        
        system.debug(loggingLevel.ERROR,'dbg : contact Admin insert');  
        insert imLog;      
    }
    
    /**
        Public static method to create quick booking opportunity.
        @see                Adpoint_Canvas_Helper.cls, Adpoint_Ads.cls, 
        @param thisAcc      Id of object Account
        @param contactId    Id of object Contact
        
        @return returnId    Opportunity Id from QuickBooking for adpoint
    */
    public static Id CreateQuickBookOpp(Account thisAcc, Id contactId){
        
        if (test.isRunningTest() && thisAcc.Name == 'not create quick book test'){
            return null;
        }
        
        // use 'Opportunity Rossel Quick Booking' RecordType for Quick booking opportunity
        Id oppRecordTypeId = AdPoint_Settings.QuickBookingOppRecordTypeId;
        
        // create record for Quick booking opportunity
        Opportunity quickBookOpp = new Opportunity(
                Name = thisAcc.Name + ' - Quick Booking',
                RecordTypeId = oppRecordTypeId,
                AccountId = thisAcc.Id,
                StageName = 'Closed Won',
                CloseDate = Date.Today(),
                Account_Contact__c = contactId,
                AdPoint_Never_Sync__c = true,
                Is_Quick_Book_Opp__c = true,
                // SF org specific mandatory fields
		Enterprise_Contact_Quote__c = contactId,
		Type = 'PC'
            );
        
        Id returnId;
        try {
            insert quickBookOpp;
            returnId = quickBookOpp.Id;
        } catch (Exception ex){
            returnId = null;
        }
        
        return returnId;
    }
    /**
        Public method to update Contact.
        @see                Adpoint_Canvas_Helper.cls, Adpoint_Ads.cls, 
        @param contactId    Id of object Contact
        @return 
    */
    public static void ImmediateCreateContact(Id contactId){
        Adpoint_SangSync.SangSyncServicesSoap svc = new Adpoint_SangSync.SangSyncServicesSoap();
        //svc.endpoint_x          = 'https://conf.ipc.adpoint.me/AgentAccessB/services/sangsyncservices.asmx?op=UpdateContacts';
        svc.endpoint_x          = AdPoint_Settings.getSyncAccServiceURL()+'?op=UpdateContacts';
        string userPassWordHash = AdPoint_Settings.getBookingServiceUserPasswordHash();
        svc.inputHttpHeaders_x = new map<string,string>();
        svc.inputHttpHeaders_x.put('Authorization', userPassWordHash);
        svc.timeout_x = 30000; // timeout in milliseconds
        
        Adpoint_SangSync.ArrayOfSyncContactRecord newContacts = new Adpoint_SangSync.ArrayOfSyncContactRecord();
        newContacts.SyncContactRecord = new list<Adpoint_SangSync.SyncContactRecord>();
        
        Adpoint_SangSync.SyncContactRecord newContact = new Adpoint_SangSync.SyncContactRecord();
        Contact sContact = [SELECT Id, FirstName, LastName, Account.Adpoint_Id__c, 
                            AdPoint_Job_function__c,Fax,MobilePhone,Email,Salutation, DoNotCall FROM Contact WHERE Id = :contactId];
        newContact.FirstName = sContact.FirstName;
        newContact.LastName = sContact.LastName;
        newContact.CustomerID = Integer.valueOf(sContact.Account.Adpoint_Id__c);
        newContact.ContactID = -1;
        newContact.MiddleName = '';
        newContact.Position = '';
        newContact.Role = String.valueOf(sContact.AdPoint_Job_function__c);
        newContact.Phone = '';
        newContact.Fax = String.valueOf(sContact.Fax);
        newContact.Mobile = String.valueOf(sContact.MobilePhone);
        newContact.Mail = String.valueOf(sContact.Email);
        newContact.ContactTitle = String.valueOf(sContact.Salutation);
        newContact.OptIn = false;
        newContact.DoNotCall = false;
        newContact.DoNotFax = false;
        newContact.Active = true;
        newContact.ContactCategory = '';
        newContact.DoNotSMS = false;
        
        newContacts.SyncContactRecord.add(newContact);
        Adpoint_SangSync.ArrayOfSyncContactRecord response;
        system.debug(newContacts);
         //User currentUser = [Select AdPoint_id__c from User where id =: System.Userinfo.getUserId()];
        //if(!Test.isRunningTest()){
            //response = svc.UpdateContacts(Integer.valueOf(currentUser.AdPoint_id__c),newContacts);
            //response = svc.UpdateContacts(Integer.valueOf('1338'),newContacts);// 1338, 1174 / todo remove hard coded Id
            system.debug(logginglevel.error,'newContacts Canavas' + newContacts );
            system.debug(logginglevel.error,'newContacts Integer' + Integer.valueOf(AdPoint_Settings.getSFBookingSvcProxy_AdpointID()));
            system.debug(logginglevel.error,'newContacts contactId' + contactId );
            system.debug(logginglevel.error,'Adpoint Canavas svc' + svc.UpdateContacts(Integer.valueOf(AdPoint_Settings.getSFBookingSvcProxy_AdpointID()),newContacts) );
            response = svc.UpdateContacts(Integer.valueOf(AdPoint_Settings.getSFBookingSvcProxy_AdpointID()),newContacts);//    1338, 1174 / todo remove hard coded Id
            system.debug(logginglevel.error,'Adpoint Canavas' + response );
       // } else {
            //response = AdPoint_Test_Helper.CreateOrderResponse(iUserID,CreateOrdList);
        //}
        system.debug(LoggingLevel.Error, response);
        sContact.Adpoint_Id__c = String.valueOf(response.SyncContactRecord[0].ContactID);
        sContact.Adpoint_Sync_Due__c = true;
        sContact.Adpoint_Temporary_Not_sync__c = false;
        update sContact;
        
    }
    /**
        Public method for compile string from Pattern to number.
        @see                    Adpoint_Canvas_Helper.cls, Adpoint_Book_Ads.cls, 
        @param      str         String
        @return                 numberMatch.Matches()
    */
    public static Boolean isNumber(String str) {
         Pattern isnumbers = Pattern.Compile('^?[0-9]+$');
         Matcher numberMatch = isnumbers.matcher(str);
         return numberMatch.Matches();
    }
    
     public static String cutString(String RecordName,Integer maxLength,String nextCharacter){
        String newRecordName;
        
        if((RecordName).length() > maxLength ){
            newRecordName = (RecordName.substring(0,maxLength - 1) + nextCharacter);
        }
        else{
            newRecordName = RecordName;
        }
            
        return newRecordName; 
    }
    
    /* maybe it will be used in future
    public class ResponseObj {
        public Boolean success {get; set;}
        public String adminErrorMessage {get; set;}
        public String customPageMessage {get; set;}
        public Boolean showErrorButtons {get; set;}
        public String newOrderId {get; set;}
        
        public ResponseObj(){
            success = false;
            customPageMessage = 'Something is wrong. Please contact Administrator.';
            adminErrorMessage = 'Something unexpected happened. There is no details. Ask user, to reproduce what he did.';
            showErrorButtons = false;
            newOrderId = null;
        }
    }
    
    public static Adpoint_Canvas_Helper.ResponseObj CreateOpportunityLines(list<map<String, Object>> jsonListOfAds, Id oppid, String apOrderId, String usedCurrency){
        Adpoint_Canvas_Helper.ResponseObj result = new Adpoint_Canvas_Helper.ResponseObj();
        list<OpportunityLineItem> lstAds = new list<OpportunityLineItem>();
        OpportunityLineItem tempAd;
        set<String> setExistAdpointAdId = new set<String>();
        map<String, OpportunityLineItem> mapExistOLIbyAdpointId = new map<String, OpportunityLineItem>();
        for(OpportunityLineItem objOLI : [SELECT Id, AdPoint_Id__c, Adpoint_External_Product_ID__c, PricebookEntryId FROM OpportunityLineItem WHERE OpportunityId = :oppid]){
            setExistAdpointAdId.add(objOLI.AdPoint_Id__c);
            mapExistOLIbyAdpointId.put(objOLI.AdPoint_Id__c, objOLI);  
        }
        
        String adTypeTemp;
        String neworderid;
        Boolean errorWithProductid = false;
        list<OpportunityLineItem> lstOLIforDel = new list<OpportunityLineItem>();
        map<String, String> mapProductSFDCIds = new map<String, String>();
        
        for(map<String, Object> obj : jsonListOfAds) {
            adTypeTemp = Adpoint_Canvas_Helper.getPatterName(Integer.valueOf(obj.get('adpattern')));
            system.debug(obj);
            if(apOrderId == null && neworderid == null) {
                neworderid = String.valueOf(obj.get('orderid'));
            }
            tempAd = new OpportunityLineItem(
                AdPoint_Id__c = String.valueOf(obj.get('orderitemid')), 
                AdPoint_Order_Id__c = (apOrderId == null) ? neworderid : apOrderId, 
                TotalPrice = double.valueOf(obj.get('grossprice')),
                OpportunityId = oppid,
                Quantity = 1,
                Status__c = String.valueOf(obj.get('adstatus')),
                Ad_Type__c = adTypeTemp
            );
            
            if(adTypeTemp == 'Digital') {
                //tempAd.Adpoint_External_Product_ID__c = String.valueOf(obj.get('externalproductid'));
                tempAd.Adpoint_External_Product_ID__c = String.valueOf(obj.get('editionid'));
                tempAd.End_Date__c = (obj.get('enddate') != null) ? Date.valueOf(String.valueOf(obj.get('enddate'))) : null;
                tempAd.Start_Date__c = (obj.get('startdate') != null) ? Date.valueOf(String.valueOf(obj.get('startdate'))) : null;
                tempAd.PositionSection__c = String.valueOf(obj.get('section'));
                tempAd.PositionSection_Id__c = Integer.valueOf(obj.get('sp_place_id'));
                tempAd.Digital_Size__c = String.valueOf(obj.get('adsize'));
                tempAd.Digital_Size_Id__c = Integer.valueOf(obj.get('ad_size_id'));
                tempAd.Digital_Ad_Type__c = String.valueOf(obj.get('adtype'));
                tempAd.Digital_Ad_Type_Id__c = Integer.valueOf(obj.get('adtype_id'));
                tempAd.Digital_Volume__c = Integer.valueOf(obj.get('quantityordered'));
                tempAd.Agency_Commission__c = Math.round(Double.valueOf(obj.get('agencycommission'))/Double.valueOf(obj.get('grossprice')) *100);
                tempAd.Month__c = (obj.get('startdate') != null) ? Date.valueOf(String.valueOf(obj.get('startdate'))) : null;
            } else if(adTypeTemp == 'Display' || adTypeTemp == 'Classified'){
                tempAd.Adpoint_External_Product_ID__c = String.valueOf(obj.get('editionid'));
                tempAd.Month__c = (obj.get('publdate') != null) ? Date.valueOf(String.valueOf(obj.get('publdate'))) : null;
                tempAd.Digital_Ad_Type__c = String.valueOf(obj.get('adtype'));
                tempAd.Print_Size__c = String.valueOf(obj.get('adsize'));
                tempAd.PositionSection__c = String.valueOf(obj.get('section'));
                tempAd.PositionSection_Id__c = Integer.valueOf(obj.get('sp_place_id'));
            } else if(adTypeTemp == 'Insert'){
                tempAd.Adpoint_External_Product_ID__c = String.valueOf(obj.get('editionid'));
                tempAd.Month__c = (obj.get('publdate') != null) ? Date.valueOf(String.valueOf(obj.get('publdate'))) : null;
                tempAd.Digital_Ad_Type__c = String.valueOf(obj.get('adtype'));
                tempAd.Print_Size__c = String.valueOf(obj.get('adsize'));
                tempAd.PositionSection__c = String.valueOf(obj.get('section'));
                tempAd.PositionSection_Id__c = Integer.valueOf(obj.get('sp_place_id'));
                tempAd.Digital_Size__c = String.valueOf(obj.get('adsize'));
                tempAd.Digital_Size_Id__c = Integer.valueOf(obj.get('ad_size_id'));
            } 
            
            if(!setExistAdpointAdId.contains(tempAd.AdPoint_Id__c) ) {
                
                if(tempAd.Adpoint_External_Product_ID__c == '0' ) { 
                    if(!errorWithProductid) {
                        result.adminErrorMessage = 'Errors: '; // need inicialize variable
                    }
                    errorWithProductid = true;
                    result.adminErrorMessage += 'Product with External Id '+ tempAd.Adpoint_External_Product_ID__c + '(Platform '+ tempAd.Ad_Type__c +') does not exist in Salesforce or it does not have price for pricebook '+ AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c + '.';
                    //tempAd.PricebookEntryId = '01uD000000Aq3PY';
                } else {
                    mapProductSFDCIds.put(tempAd.Adpoint_External_Product_ID__c, '');
                }
            } else {
                // for existing OLI
                // When user changed external product in adpoint (sales package group), we need delete exist OLI and create new one, because salesforce does not allow change PricebookEntryId
                if(mapExistOLIbyAdpointId.get(tempAd.AdPoint_Id__c).Adpoint_External_Product_ID__c != tempAd.Adpoint_External_Product_ID__c) {
                    lstOLIforDel.add(mapExistOLIbyAdpointId.get(tempAd.AdPoint_Id__c));
                    mapProductSFDCIds.put(tempAd.Adpoint_External_Product_ID__c, '');
                }
            }
            
            lstAds.add(tempAd);
        }
        
        system.debug(LoggingLevel.Error, lstAds);
        if(apOrderId == null){
            Opportunity opp = new Opportunity(Id = oppid, Adpoint_Default_Order_Id__c = neworderid);
            update opp; // todo: add exception
            apOrderId = neworderid;
            result.newOrderId = neworderid;
        }
        if(errorWithProductid) {
            result.customPageMessage = Label.Product_Not_Exist;
            result.showErrorButtons = true;
            return result;
        }
        system.debug(LoggingLevel.Error, mapProductSFDCIds);
        if(!mapProductSFDCIds.keySet().isEmpty()) {
            map<Id, Product2> mapProds = new map<Id, Product2>([SELECT Id, Adpoint_External_ID__c FROM Product2 WHERE Adpoint_External_ID__c IN :mapProductSFDCIds.keySet()]);
            map<String, map<String, Id>> mapPBEsByPlatform = new map<String, map<String, Id>>();
            map<String, Id> mapPBEs = new map<String, Id>();
            for(PricebookEntry objPBE : [SELECT Id, Product2.Adpoint_External_ID__c, Product2.Platform__c FROM PricebookEntry WHERE Product2Id IN :mapProds.keySet() AND Pricebook2Id = :AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c AND IsActive = true AND CurrencyIsocode = :usedCurrency]) {
                //todo: remove if
                if(objPBE.Product2.Platform__c == 'Print') {
                    objPBE.Product2.Platform__c = 'Display';
                }
                if(mapPBEsByPlatform.get(objPBE.Product2.Platform__c) == null) {
                    mapPBEsByPlatform.put(objPBE.Product2.Platform__c, new map<String, Id>());
                }
                mapPBEs = mapPBEsByPlatform.get(objPBE.Product2.Platform__c);
                mapPBEs.put(objPBE.Product2.Adpoint_External_ID__c, objPBE.Id);
            }
            system.debug(LoggingLevel.Error, mapProds);
            system.debug(LoggingLevel.Error, mapPBEs);
            for(OpportunityLineItem objOLI : lstAds){
                // Adpoint_External_Product_ID__c has only for newly created Ads
                //if(objOLI.Adpoint_External_Product_ID__c != null ) {
                if(objOLI.Adpoint_External_Product_ID__c == '0'){ // todo: remove it - maybe
                    result.customPageMessage = Label.Product_Not_Exist;
                    result.showErrorButtons = true;
                    result.adminErrorMessage = 'Product with External Id '+ objOLI.Adpoint_External_Product_ID__c + '(Platform '+ objOLI.Ad_Type__c +') does not exist in Salesforce or it does not have price for pricebook '+ AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c;
                    return result;
                }
                system.debug(LoggingLevel.Error, objOLI.Adpoint_External_Product_ID__c);
                if(mapExistOLIbyAdpointId.get(objOLI.AdPoint_Id__c) == null || (mapExistOLIbyAdpointId.get(objOLI.AdPoint_Id__c).PricebookEntryId != null && mapExistOLIbyAdpointId.get(objOLI.AdPoint_Id__c).Adpoint_External_Product_ID__c != objOLI.Adpoint_External_Product_ID__c)) { // todo : not finished, there should not be condition to compare '0' // && objOLI.Adpoint_External_Product_ID__c != '0'
                    if(mapPBEsByPlatform.get(objOLI.Ad_Type__c) != null && mapPBEsByPlatform.get(objOLI.Ad_Type__c).get(objOLI.Adpoint_External_Product_ID__c) != null) {
                        objOLI.PricebookEntryId = mapPBEsByPlatform.get(objOLI.Ad_Type__c).get(objOLI.Adpoint_External_Product_ID__c);
                    } else {
                        result.customPageMessage = Label.Product_Not_Exist;
                        result.showErrorButtons = true;
                        result.adminErrorMessage = 'Product with External Id '+ objOLI.Adpoint_External_Product_ID__c + '(Platform '+ objOLI.Ad_Type__c +') does not exist in Salesforce or it does not have price for pricebook '+ AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c;
                        return result;
                    }
                }
            }
        
        } 
        
        //---------------------========================================== Testing workflow for sending email =========================================---------------------//
                    
        system.debug(LoggingLevel.Error, lstAds);
        
        list<Database.UpsertResult> DBresults;
        list<Database.DeleteResult> DBDelresults;
        try {
            if(!lstOLIforDel.isEmpty()) {
                DBDelresults = Database.Delete(lstOLIforDel, true);
            }
        } catch (Exception ex){
            result.customPageMessage = 'Issue with deleting old OLI after changed Sales Package: '+ ex.getMessage();
            result.showErrorButtons = true;
            result.adminErrorMessage = 'User changed sales package. Salesforce need to delete old OLIs, but this was not successful. Because: '+ ex.getMessage() + '\n\nList of OLIs: '+String.valueOf(lstOLIforDel);
            return result;
        }
        try {
            DBresults = Database.upsert(lstAds, OpportunityLineItem.Fields.AdPoint_Id__c);
        } catch (Exception ex){
            result.customPageMessage = Label.Problem_With_Err+' '+ex.getMessage();
            result.showErrorButtons = true;
            result.adminErrorMessage = 'Ad was not upserted. '+ ex.getMessage() + '\n\nSFDC Ads: '+String.valueOf(lstAds);
            return result;
        }
        Integer newCreated = 0;
        for(Database.UpsertResult DBresult : DBresults){
            if(DBresult.isCreated()) {
                newCreated++;
            }
        }
        
        result.success = true;
        if(newCreated == 0 &&  lstAds.size() == 1) {
            result.customPageMessage = 'Ad was updated.';
        } else if(newCreated == 0 &&  lstAds.size() > 1) {
            result.customPageMessage = 'Ads were updated.';
        } else if(newCreated == 1) {
            result.customPageMessage = 'Ad was created.';
        } else if(newCreated > 1) {
            result.customPageMessage ='Ads were created.';
        }
        
        return result;
    } // CreateOpportunityLines() END
    */
}