/**
* Controller for page AdPoint_Ads.page. It's for comunicate with Adpoint throw canvas technology.
* @autor Maros Sitko (maros.sitko@lineup.com)
* @autor Pavol Pilc
* Created: 2015
*/
public with sharing class Adpoint_Ads {
    public Id accid {get; set;}
    public Id oppid {get; set;}
    public Id conid {get; set;}
    public String Adoppid {get; set;}
    public String Adtype {get; set;}
    public String apOrderId {get; set;}
    public String adForEdit {get; set;}
    public String PoRefNum {get; set;}
    public String newAds {get; set;}
    public String displayCanvas {get; set;}
    public String canvasOperation {get; set;}
    public String returnURL {get; set;}
    private Adpoint_Order_Header__c adOrder {get; set;}
    public String newOrderJSON {get; set;}
    public String title {get; set;}
    @TestVisible
    private OrderRecord newOrder {get; set;}
    public Boolean showErrorButtons {get; set;}
    public Boolean showTryAgainButton {get; set;}
    public String adminErrorMessage {get; set;}
    public Id QuickBookOppId {get; set;}
    public String WhatIsEdited {get; set;}
    public String runSync {get; set;}
    public String FormMode {get; set;}
    public String usedCurrency {get; set;}
    public String clientProdId {get; set;}
    public String newOrderName {get; set;}
    public Client_Product__c clientProd {get; set;}
    public String AdResult {get; set;}
    public String syncMessage {get; set;}
    public String adminfix {get; set;}
    public Boolean disableSync {get; set;}
    public Integer contractAdpointId {get; set;}
    public String UrlParam_PortfolioName {get; set;}

    public Boolean multiCurrencyEnabled = Schema.getGlobalDescribe().containsKey('CurrencyType');
    public String currencyiFEnabled = (Schema.getGlobalDescribe().containsKey('CurrencyType')) ? ' ,currencyIsoCode' : ' ';
    public String defaultCurrencyIso = UserInfo.getDefaultCurrency();
    /**
        Constructor which get values from URL and find if opportnity is already synchronised or not.
    */
    public Adpoint_Ads(){
        // set default values
        showErrorButtons = false;
        showTryAgainButton = false;
        disableSync = false;
        displayCanvas = 'addAd';
        FormMode = 'SFDC - Add Pipeline';
        syncMessage = Label.Opp_not_synchronized_yet;
        contractAdpointId = 0;
        UrlParam_PortfolioName = '';

        // get paramaters from ApexPages
        if(String.isNotBlank(ApexPages.currentPage().getParameters().get('adminfix'))){
            adminfix = ApexPages.currentPage().getParameters().get('adminfix');
        }

        // get paramaters from ApexPages
        if(String.isNotBlank(ApexPages.currentPage().getParameters().get('adtype'))){
            Adtype = ApexPages.currentPage().getParameters().get('adtype');
            if(Adtype == 'kmgpackage') {
                Adtype = 'Package Booker';
            }
            System.debug('Adtype id :' + Adtype);
        } else {
            system.debug(loggingLevel.ERROR, 'padlo na 64' + ApexPages.currentPage().getParameters().get('adtype')); //AS-added-debug
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Type_is_missing));
            displayCanvas = null;
            return;
        }
        title = 'Add '+Adtype+Label.Adpoint_Booking_Title;
        runSync = 'canvas';
        // if accid is populated, we will add Ad for Account, if oppid is populated we add Ad for Opportunity
        if(String.isNotBlank(ApexPages.currentPage().getParameters().get('accid'))) {
            accid = ApexPages.currentPage().getParameters().get('accid');
            //003 is idetificator for contact object
            if(ApexPages.currentPage().getParameters().get('newid') != null && ApexPages.currentPage().getParameters().get('newid') != '' && ApexPages.currentPage().getParameters().get('newid').left(3) == Schema.getGlobalDescribe().get('Contact').getDescribe().getKeyPrefix()){
                conid = ApexPages.currentPage().getParameters().get('newid');
            } else {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.ContactId_is_missing));
                displayCanvas = null;
                return;
            }
            returnURL = '/'+accid;
            //zmazat ak bude dobre
            //list<Contact> lstCont = new list<Contact>([SELECT Id, AccountId, Adpoint_Id__c, Account.Adpoint_Id__c, Account.CurrencyIsoCode FROM Contact WHERE Id = :conid]);
            // Find values of contact based on contact from page
            list<sObject> lstCont = new list<sObject>();
            if(multiCurrencyEnabled){
                lstCont = Database.query('SELECT Id, AccountId, Adpoint_Id__c, Account.Adpoint_Id__c, Account.CurrencyIsoCode FROM Contact WHERE Id = :conid');
            }
            else{
                lstCont = Database.query('SELECT Id, AccountId, Adpoint_Id__c, Account.Adpoint_Id__c FROM Contact WHERE Id = :conid');
            }
            //If there isn't contact, return
            if(lstCont.isEmpty()) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Con_or_Acc_do_not_exist));
                displayCanvas = null;
                return;
            }
            // If Contact and Account doesn't have relationsheep, return
            if(lstCont[0].get('AccountId') != accid){
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Con_not_belong_Acc));
                displayCanvas = null;
                return;
            }
            // Synchronize Contact
            if(lstCont[0].get('Adpoint_Id__c') == null && (lstCont[0].getSObject('Account').get('Adpoint_id__c')) != null && runSync != 'immediateContact'){
                displayCanvas = 'showSync';
                runSync = 'immediateContact';
                lstCont[0].put('Adpoint_Sync_Due__c',false);
                syncMessage = Label.Con_need_to_be_synchronised;
                return;
            }
            // Synchronize Account
            if(lstCont[0].get('Adpoint_Id__c') == null || (lstCont[0].getSobject('account').get('Adpoint_id__c')) == null) {
                displayCanvas = 'showSync';
                accid = (Id)lstCont[0].get('AccountId');
                syncMessage = Label.Acc_need_to_be_synchronised;
                return;
            }
            // Added currency from page
            if(String.isBlank(ApexPages.currentPage().getParameters().get('orderadid'))) {
                if(ApexPages.currentPage().getParameters().get('currency') != null && ApexPages.currentPage().getParameters().get('currency') != ''){
                    usedCurrency = ApexPages.currentPage().getParameters().get('currency');
                } else {
                    // If page doesn't currency, error statement and return
                    ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Cur_not_specified));
                    displayCanvas = null;
                    return;
                }
            }

            // contractId - optional URL param
            if (String.isNotBlank(ApexPages.currentPage().getParameters().get('contractId'))) {
                contractAdpointId = Integer.valueOf((String)ApexPages.currentPage().getParameters().get('contractId'));
            } // if

            // portfolioName - optional URL param
            if (ApexPages.currentPage().getParameters().get('portfolioName') != null && ApexPages.currentPage().getParameters().get('portfolioName') != ''){
                UrlParam_PortfolioName = (String)ApexPages.currentPage().getParameters().get('portfolioName');
            } // if

            //usedCurrency = lstCont[0].Account.CurrencyIsoCode;
            FormMode = 'SFDC - Add Quick Booking';

            //add Ad for Opportunity
        } else if(String.isNotBlank(ApexPages.currentPage().getParameters().get('oppid'))){
            // Get Opportunity id from page
            oppid = ApexPages.currentPage().getParameters().get('oppid');
            returnURL = '/'+oppid;
            //zmazat ked bude ok
            //list<Opportunity> lstOpp2 = new list<Opportunity>([SELECT Id, AccountId, Adpoint_Ad_Requires__c, Adpoint_Id__c, AdPoint_Opportunity_Contact__c, CurrencyIsoCode, Buyer_Contact__c, Buyer_Contact__r.Adpoint_Sync_due__c, Account_Contact__c, Account_Contact__r.Adpoint_Sync_due__c, Account.Adpoint_Sync_due__c FROM Opportunity WHERE Id = :oppid]);
            // Find values of opportunity based on opportunity id from page
            list<sObject> lstOpp = Database.query('SELECT Id, AccountId, Adpoint_Ad_Requires__c, Adpoint_Id__c, AdPoint_Opportunity_Contact__c' + currencyiFEnabled + ', Account_Contact__c, Account_Contact__r.Adpoint_Sync_due__c, Account.Adpoint_Sync_due__c, Contract.AdPoint_Id__c FROM Opportunity WHERE Id = :oppid');
            // If there isn't opportunity, return
            if(lstOpp.isEmpty()) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Opp_Not_Exist_Or_Id_wrong));
                displayCanvas = null;
                return;
            }
            system.debug(logginglevel.error, oppid);
            system.debug(logginglevel.error, lstOpp[0]);
            system.debug(logginglevel.error, lstOpp[0].get('AdPoint_Opportunity_Contact__c'));

            // Condition for synchronize
            if((lstOpp[0].get('Adpoint_Id__c')) == null ||
                    (lstOpp[0].get('AdPoint_Opportunity_Contact__c') == null &&
                        //MS                (lstOpp[0].get('Buyer_Contact__r.Adpoint_Sync_due__c') == true || lstOpp[0].get('Account_Contact__r.Adpoint_Sync_due__c') == true) &&
                                    lstOpp[0].getSobject('Account').get('Adpoint_Sync_due__c') == true)
            ){

                displayCanvas = 'showSync';
                accid = (Id)lstOpp[0].get('AccountId');
                // Message about synchronize Opportunity for Contact
                if(lstOpp[0].get('Adpoint_Id__c') == null) {
                    syncMessage = Label.Opp_not_synchronized_yet;
                } else {
                    syncMessage = Label.Con_of_opp_not_synchronized_yet;
                }
                return;
                // There are requirements, which should be eliminated before adding Ad.
            } else if(lstOpp[0].get('Adpoint_Ad_Requires__c') != 'OK' && lstOpp[0].get('Adpoint_Id__c') != null){
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Eliminated_Before_Adding_Ad + '<br><br>' + lstOpp[0].get('Adpoint_Ad_Requires__c')));
                displayCanvas = null;
                return;
            }
            Adoppid = (String)lstOpp[0].get('Adpoint_Id__c');
            if(lstOpp[0].getSobject('Contract') != null) {
                contractAdpointId = Integer.valueOf(lstOpp[0].getSobject('Contract').get('AdPoint_Id__c'));
            }
            //usedCurrency = lstOpp[0].CurrencyIsoCode;
            if(multiCurrencyEnabled){
                usedCurrency = (String)lstOpp[0].get('CurrencyIsoCode');
            }
            else{
                usedCurrency = defaultCurrencyIso;
            }
        } else {
            // Account or Opportunity Id is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Id_Acc_Or_Opp_Missing));
            displayCanvas = null;
            return;
        }
        if(String.isNotBlank(ApexPages.currentPage().getParameters().get('po'))) {
            PoRefNum = ApexPages.currentPage().getParameters().get('po');
        }
        // if 'adid' is populated, user want to edit Ad
        WhatIsEdited = null;
        // Edit Pipeline
        if(String.isNotBlank(ApexPages.currentPage().getParameters().get('adid'))) {
            // Obtain Adpoint id record, which we're going to edit
            adForEdit = ApexPages.currentPage().getParameters().get('adid');
            // Obtain current OLI based on Adpoint Id
            list<OpportunityLineItem> lstOLI = new list<OpportunityLineItem>([SELECT Id, Status__c FROM OpportunityLineItem WHERE Adpoint_Id__c = :adForEdit]);
            WhatIsEdited = 'OLI';
            FormMode = 'SFDC - Editing Pipeline';
            if(!lstOLI.isEmpty()) {
                if(lstOLI[0].Status__c == 'Confirmed' && adminfix != 'missingoli'){
                    WhatIsEdited = 'OrderLine';
                    FormMode = 'SFDC - Editing Booked Ad';
                }
            }
            displayCanvas = 'addAd';
            title = 'Edit '+Adtype+Label.Adpoint_Booking_Title;
        }
        // Edit OderLine
        if(String.isNotBlank(ApexPages.currentPage().getParameters().get('orderadid'))) {
            adForEdit = ApexPages.currentPage().getParameters().get('orderadid');
            WhatIsEdited = 'OrderLine';
            FormMode = 'SFDC - Editing Booked Ad';
            displayCanvas = 'addAd';
            title = 'Edit '+Adtype+' Ad';
        }
        // Check whether product is correct
        if(accid != null && adForEdit == null) {
            /* client product will be not used
            if(ApexPages.currentPage().getParameters().get('clientproduct') != null && ApexPages.currentPage().getParameters().get('clientproduct') != ''){
                clientProdId = ApexPages.currentPage().getParameters().get('clientproduct');
            } else {
                // Error message when Client Product is missing
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Client_Product_Missing));
                displayCanvas = null;
                return;
            }
            // Obtain current Client Product based on Adpoint Client Prudct Id
            list<Client_Product__c> lstClientProd = new list<Client_Product__c>([Select Id, Name, Account__c, NMR_Major_Category__c FROM Client_Product__c WHERE Id = :clientProdId]);
            if(lstClientProd.size() == 1 && Id.valueOf(accid) == Id.valueOf(lstClientProd[0].Account__c)){
                clientProd = lstClientProd[0];
            } else {
                // Error message when Product Id is missing
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Product_Id_Wrong));
                displayCanvas = null;
                return;
            }*/
            if(String.isNotBlank(ApexPages.currentPage().getParameters().get('newordername'))) {
                newOrderName = ApexPages.currentPage().getParameters().get('newordername');
            } else if(String.isBlank(ApexPages.currentPage().getParameters().get('orderid'))) {
                // Error message when Client Product is missing
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.AdPoint_Order_Name_Missing));
                displayCanvas = null;
                return;
            }
        } else if(accid != null && WhatIsEdited != null) {
            FormMode = 'SFDC - Edit Quick Booking';
        }
        // we already have default order on opportunity use it, otherwise prepare Order, which will be created in adpoint
        if(String.isNotBlank(ApexPages.currentPage().getParameters().get('orderid'))) {
            apOrderId = ApexPages.currentPage().getParameters().get('orderid');
            if(String.isNotBlank(ApexPages.currentPage().getParameters().get('ret')) && ApexPages.currentPage().getParameters().get('ret') == 'order') {
                list<Adpoint_Order_Header__c> lstOrders = new list<Adpoint_Order_Header__c>([SELECT Id FROM Adpoint_Order_Header__c WHERE Adpoint_Id__c = :apOrderId]);
                if(lstOrders.size() == 1) {
                    returnURL = '/'+lstOrders[0].Id;
                }
            }
        } else {
            prepareOrder(accid, oppid, conid);
        }

        if(Adtype == 'Digital') {
            canvasOperation = 'EditAdOnline';
        }
        if(Adtype == 'Display') {
            canvasOperation = 'EditAdDisplay';
        }
        if(Adtype == 'Insert') {
            canvasOperation = 'EditAdInsert';
        }
        if(Adtype == 'Classified') {
            canvasOperation = 'EditAdClassified';
        }
        if(Adtype == 'Radio') {
            canvasOperation = 'EditAdRadio';
        }
        if(Adtype == 'Package Booker') {
            canvasOperation = 'EditAdSelectPackageBooker';
        }
        if(canvasOperation == null) {
            system.debug(logginglevel.error, canvasOperation);
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Ad_type +'"' + Adtype+'"' + Label.Is_Not_Allowed));
            displayCanvas = null;
            return;
        }
        disableSync = true;
        system.debug(LoggingLevel.Error,FormMode);
    } // Adpoint_Ads() END


    /**
        Getter method for find out if Opportunity or Account is already synchronised
    */
    public Boolean getisSync(){
        Boolean synced = false;
        disableSync = false;
        // If opportunity id isn't null
        if(oppid != null) {
            // Obtain current Opportunity
            list<Opportunity> lstOpp = new list<Opportunity>([SELECT Id, AccountId, Adpoint_Ad_Requires__c, Adpoint_Id__c, AdPoint_Opportunity_Contact__c, Adpoint_Sync_Due__c FROM Opportunity WHERE Id = :oppid]);
            // If Adpoint Id and AdPoint Opportunity Contact are filled set value synced on true
            if(lstOpp[0].Adpoint_Id__c != null && lstOpp[0].AdPoint_Opportunity_Contact__c != null){
                synced = true;
            }
            // If Adpoint Sync Due is false
            else if (lstOpp[0].Adpoint_Sync_Due__c == false){
                // Obtain current AdPoint Stage Opportunity
                list<AdPoint_Stage_Opportunity__c> ASO = new list<AdPoint_Stage_Opportunity__c>([SELECT Id, Contains_Errors__c, Error_Info__c, SF_Opportunity_ID__c FROM AdPoint_Stage_Opportunity__c WHERE SF_Opportunity_ID__c = :oppid ORDER BY CreatedDate desc LIMIT 1]);
                // If AdPoint Stage Opportunity contains record
                if(ASO.size() == 1) {
                    system.debug(logginglevel.error, 'tu' + ASO[0]);
                    // If AdPoint Stage Opportunity contains record when Contains_Errors__c == TRUE display error message other set value synced on true
                    if(ASO[0].Contains_Errors__c == true) {
                        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Opp_Not_Synch + ASO[0].Error_Info__c));
                        disableSync = true;
                        synced = true;
                    } else {
                        synced = true;
                    }
                }
                // If synced == false display error message
                else if(synced == false) {
                    ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Acc_Or_Con_Not_Synch));
                    disableSync = true;
                    synced = true;
                }
            }
        }// If opportnutiy id is null and contact id isn't null
        else if(conid != null) {
            // Obtain current Contact
            list<Contact> lstCon = new list<Contact>([SELECT Id, Adpoint_Id__c, Adpoint_Sync_Due__c FROM Contact WHERE Id = :conid]);
            // If Contact contains record set value synced on true
            if(lstCon[0].Adpoint_Id__c != null){
                synced = true;
            }
        }// If opportnutiy id is null and account id isn't null
        else if(accid != null) {
            // Obtain current Account
            list<Account> lstAcc = new list<Account>([SELECT Id, Adpoint_Id__c, Adpoint_Sync_Due__c FROM Account WHERE Id = :accid]);
            // If Account contains record set value synced on true
            if(lstAcc[0].Adpoint_Id__c != null){
                synced = true;
            }
        }
        system.debug(synced);
        // return synced (TRUE/FALSE)
        return synced;
    } // getisSync() END


    /**
        Method for parsed jason to simple form and called method for the processing of these data
    */
    public void upsertAd(){
        // Condition whether result from AdPoint is correct. If result is not correct display error message.
        if(AdResult != 'OK') {
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Err_From_Adpoint + '<b>'+AdResult+'</b>' + Label.Try_Again_Or_Contact_Admin));
            showErrorButtons = true;
            adminErrorMessage = Label.Err_From_Adpoint + AdResult;
            contactAdmin();
            return;
        }
        //list<AdPoint_Order_Line__c> lstAds = new list<AdPoint_Order_Line__c>();
        system.debug(LoggingLevel.Error, newAds);
        list<map<String, Object>> jsonListOfAds;
        system.debug(logginglevel.error,'NewAds ' + newAds);
        if(newAds == null || newAds == '') {
            return;
        }
        // Parse json from AdPoint
        try {
            newAds = AdPoint_LegacyCompatibilityUtils.ConvertJsonDataToLegacyFormat(newAds);
            // List jsonListOfAds filled with parse JSON.
            jsonListOfAds = Adpoint_Canvas_Helper.deserializeJSON(newAds); // map contains lower case keys!!!! //
        }
        // Problem with getting information from AdPoint.
        catch (Exception ex){
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Problem_With_Adpoint));
            showErrorButtons = true;
            adminErrorMessage = Label.Problem_With_Response + ex.getMessage();
            contactAdmin();
            return;
        }
        // if user click on back and there were not ads
        if(jsonListOfAds == null && apOrderId == null && AdResult == 'OK') {
            return;
        }
        // No response from AdPoint or not correct response from AdPoint
        else if(jsonListOfAds == null) {
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.No_Response_From_Adpoint));
            showErrorButtons = true;
            adminErrorMessage = Label.Not_Correct_Response + newAds;
            contactAdmin();
            return;
        }
        // If opportunity id is null, probably it is a quick booking
        if(oppid == null) {
            // Obtain data from current Account
            list<Account> lstAcc = new list<Account>([SELECT Id, Name, QuickBookOppId__c FROM Account WHERE Id = :accid]);
            // If isn't already created the opportunity for this Account, create a new opportunity
            if(lstAcc[0].QuickBookOppId__c == null) {
                // Obtain the ID for the newly created opportunity
                QuickBookOppId = Adpoint_Canvas_Helper.createQuickBookOpp(lstAcc[0], conid);
                // If was wrong created Opportunity, show error
                if(QuickBookOppId == null) {
                    ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Err_Create_Opp_For_Acc));
                    showErrorButtons = true;
                    adminErrorMessage = Label.Err_Create_Opp_For_Booking_For_Acc+ accid;
                    contactAdmin();
                    return;
                }
                // Assignment opportunity id to account
                lstAcc[0].QuickBookOppId__c = QuickBookOppId;
                //
                try {
                    // Update Account
                    update lstAcc;
                }
                // Error during updating Account with default quick booking opportunity
                catch (Exception ex){
                    ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Err_Udate_Acc_For_Booking_Opp));
                    showErrorButtons = true;
                    adminErrorMessage = Label.Err_Udate_Acc_With_Def_Booking_Opp + ex.getMessage() + '.' + Label.Update_QuickBookOppId +accid+ Label.With_Value + QuickBookOppId;
                    contactAdmin();
                    return;
                }
            }
            // Add currently opportunity
            else {
                QuickBookOppId = lstAcc[0].QuickBookOppId__c;
            }
            // Call a method for writing data from AdPoint
            CreateAdpointOrderLines(jsonListOfAds, QuickBookOppId);
        } else {
            if(WhatIsEdited == null || WhatIsEdited == 'OLI') {
                // Call a method for writing data from AdPoint
                CreateAdpointOrderLines(jsonListOfAds,null);
            } else {
                // Call a method for writing data from AdPoint
                CreateAdpointOrderLines(jsonListOfAds, null);
            }
        }
    } // upsertAd() END


    /**
        Method to fill an object with data from the AdPoint
        @param      jsonListOfAds           List which contains parsing data from AdPoint
        @param      newOppId                Opportunity Id (only for quick booking is filled)
        @return

    */
    private void CreateAdpointOrderLines(list<map<String, Object>> jsonListOfAds, Id newOppId){
        // New list for AdPoint_Stage_Ad__c
        list<AdPoint_Stage_Ad__c> lstAds = new list<AdPoint_Stage_Ad__c>();
        // If missing Opoortunity set default Order Id
        if(adminfix == 'missingoli') {
            list<Opportunity> lstOpp = new list<Opportunity>([SELECT Id, Adpoint_Default_Order_Id__c FROM Opportunity WHERE Id = :oppId]);
            if(lstOpp[0].Adpoint_Default_Order_Id__c != null) {
                apOrderId = lstOpp[0].Adpoint_Default_Order_Id__c;
            }
        }
        // Declare variables
        String adPointOrderId;
        String adTypeTemp;
        Long neworderid;
        // Loop for filled new object with data from AdPoint
        for(map<String, Object> obj : jsonListOfAds)
            {
                adPointOrderId = String.valueOf(obj.get('orderid'));

                if(apOrderId == null) {
                    if (neworderid == null)
                    {
                        // From test 'orderid' is comming as String
                        if (obj.get('orderid') instanceof String) {
                            neworderid = Long.valueOf(adPointOrderId);
                        }
                        // From JSON parser 'orderid' is comming as Integer
                        else if (obj.get('orderid') instanceof Integer) {
                            neworderid = (Integer)obj.get('orderid');
                        } // if
                    }
                    if (newOppId == null && neworderid != null)
                    {
                        Opportunity opp = new Opportunity(Id = oppid, Adpoint_Default_Order_Id__c = String.valueOf(neworderid));
                        update opp; // todo: add exception
                        apOrderId = String.valueOf(neworderid);
                    }
                } // if
                
                if ((obj.get('nationalad')) != 'LOC') {
                 AdPoint_Stage_Ad__c tempAd = AdPoint_LegacyCompatibilityUtils.GenerateStageAdFromJson(obj,
                        null, apOrderId, neworderid, null, null, oppid, accid, usedCurrency
                );
                   if(newOppId != null) {
                    tempAd.OrderName__c = newOrderName; // SchM 11.7.2017 - Name__c populated from adname
                }  
                // DEPRECATED for new Managed package format
                lstAds.add(tempAd);
              
                }

                //            if(apOrderId == null && neworderid == null) {
                //                Object OrderIdObject = obj.get('orderid');
                //
                //                // From test 'orderid' is comming as String
                //                if (OrderIdObject instanceof String) {
                //                    neworderid = Long.valueOf((String)OrderIdObject);
                //                }
                //                // From JSON parser 'orderid' is comming as Integer
                //                else if (OrderIdObject instanceof Integer) {
                //                    neworderid = (Integer)OrderIdObject;
                //                } // if
                //            } // if
                //
                //            // Call external method for obtain type (0 - 'Display' 1 - 'Classified', 2 - 'Digital', 3 - 'Radio', 4 - 'TV', 5 - 'Insert')
                //            adTypeTemp = Adpoint_Canvas_Helper.getPatterName(Integer.valueOf(obj.get('adpattern')));
                //            system.debug(loggingLevel.ERROR,obj.get('adtype')); //AS-added-debug
                //            system.debug(loggingLevel.ERROR,obj); //AS-added-debug
                //            // Created new record
                //            tempAd = new AdPoint_Stage_Ad__c(
                //                AdPattern__c = adTypeTemp,
                //                AdSize__c = String.valueOf(obj.get('adsize')),
                //                AdStatus__c = (adminfix == 'missingoli' && String.valueOf(obj.get('adstatus')) != 'In Draft') ? 'Confirmed' : String.valueOf(obj.get('adstatus')),
                //                AdType__c = adTypeTemp, //(obj.get('adtype') != null) ? String.valueOf(obj.get('adtype')) : '3rd Party Display Advtg (Int)', //ToDo Default settings
                //                Edition__c = (obj.get('edition')!= null) ? String.valueOf(obj.get('edition')) : 'IPC Media',  //ToDo Default settings
                //                EditionID__c = (obj.get('editionid') != null) ? String.valueOf(obj.get('editionid')) : '2', //ToDo Default settings
                //                EndDate__c = (obj.get('enddate') != null) ? Date.valueOf(String.valueOf(obj.get('enddate'))) : null,
                //                GrossPrice__c = ((Decimal)Double.valueOf(obj.get('grossprice'))).setScale(2, RoundingMode.HALF_UP),
                //                IssueName__c = String.valueOf(obj.get('issuename')),
                //                MaterialName__c = (obj.get('materialname') != null) ? String.valueOf(obj.get('materialname')): null,
                //                MaterialID__c = (obj.get('materialid') != null) ? String.valueOf(obj.get('materialid')): null,
                //                NetPrice__c = ((Decimal)Double.valueOf(obj.get('netprice'))).setScale(2, RoundingMode.HALF_UP),
                //                OrderID__c = (apOrderId == null) ? neworderid : Long.valueOf(apOrderId), //apOrderId
                //                OrderItemID__c = String.valueOf(obj.get('orderitemid')),
                //                PublDate__c = (obj.get('publdate') != null) ? DateTime.valueOfGmt(String.valueOf(obj.get('publdate')) + ' 00:00:00') : null,
                //                QuantityOrdered__c = (obj.get('quantityordered') != null) ? Integer.valueOf(obj.get('quantityordered')) : null, //ToDo Default settings
                //                Section__c = String.valueOf(obj.get('section')),
                //                InvoiceableNetPrice__c  = (obj.get('invoiceablenetprice') != null) ? Integer.valueOf(obj.get('invoiceablenetprice')) : null,
                //                OppId__c = (oppid != null) ? oppid: newOppId,
                //                Opportunity__c = oppid,
                //                AccId__c = accid,
                //                Currency__c = usedCurrency,//'AUD',
                //                Name__c = String.valueOf(obj.get('adname')) // SchM 15.3.2017 - Why this was not populated?
                //            );
                //

                //            if(adTypeTemp == 'Digital') {
                //                tempAd.StartDate__c = (obj.get('startdate') != null) ? Date.valueOf(String.valueOf(obj.get('startdate'))) : null;
                //            } else if(adTypeTemp == 'Display' || adTypeTemp == 'Classified'){
                //                tempAd.StartDate__c = (obj.get('publdate') != null) ? Date.valueOf(String.valueOf(obj.get('publdate'))) : null;
                //            } else if(adTypeTemp == 'Insert'){
                //                tempAd.StartDate__c = (obj.get('publdate') != null) ? Date.valueOf(String.valueOf(obj.get('publdate'))) : null;
                //            }
                //            adPointOrderId = String.valueOf(obj.get('orderid'));
                //            lstAds.add(tempAd);
                //            if(newOppId == null) {
                //                if(apOrderId == null){
                //                    Opportunity opp = new Opportunity(Id = oppid, Adpoint_Default_Order_Id__c = String.valueOf(neworderid));
                //                    update opp; // todo: add exception
                //                    apOrderId = String.valueOf(neworderid);
                //                }
                //            }
            }
        // Part for quickbooking
        if(newOppId != null) {
            Adpoint_Order_Header__c tempOrder;
            // If order id is empty
            if(apOrderId == null) {
                Account acc = [SELECT Id, Name FROM Account WHERE Id = :accid];
                // Created new record
                tempOrder = new Adpoint_Order_Header__c();
                tempOrder.Account__c = accid;
                tempOrder.Opportunity__c = newOppId;
                tempOrder.AdPoint_Id__c = adPointOrderId;
                //tempOrder.Name = Adpoint_Canvas_Helper.cutString(acc.Name + '/' + clientProd.Name,80,'.');//, // Account/Client Product
                tempOrder.Name = newOrderName;//, // Account/Client Product
                tempOrder.Contact__c = conid;
                //);
                apOrderId = adPointOrderId;
                if(usedCurrency != null && multiCurrencyEnabled) {
                    //tempOrder.put('CurrencyIsoCode','EUR');
                    tempOrder.put('CurrencyIsoCode',usedCurrency);

                }
                /*if(clientProd.Id != null) {
                    tempOrder.Client_Product__c = clientProd.Id;
                }*/
                // Insert new roecord to Adpoint Order Header
                try {
                    Database.upsert(tempOrder, Adpoint_Order_Header__c.Fields.AdPoint_Id__c);
                }
                // Problem with creating order
                catch (Exception ex){
                    ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Problem_Create_Order + ex.getMessage()));
                    showErrorButtons = true;
                    adminErrorMessage = Label.Order_not_upserted + ex.getMessage() + '<br><br>' + Label.Record + String.valueOf(tempOrder);
                    contactAdmin();
                    return;
                }
            }
            // If order id isn't empty
            else {
                tempOrder = [SELECT Id FROM Adpoint_Order_Header__c WHERE Adpoint_Id__c = :apOrderId LIMIT 1]; // todo: improve it
            }
        }
        // Insert new record to AdPoint Stage Ad
        try {
            system.debug(LoggingLevel.ERROR, lstAds);
            Database.insert(lstAds);
        }
        // Issue with insert record to DB
        catch (Exception ex){
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Problem_With_Err + ex.getMessage()));
            showErrorButtons = true;
            adminErrorMessage = Label.Order_Lines_Not_Upserted + ex.getMessage() + '<br><br>' + Label.Json + newAds;
            contactAdmin();
            return;
        }
        // Display message when insert record to DB was successful.
        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, Label.Your_Changes_Were_Saved));

    } // CreateAdpointOrderLines() END


    public String getCanvasParams(){
        if(displayCanvas == null) {
            return null;
        }
        JSONGenerator gen = JSON.createGenerator(true);

        gen.writeStartObject();
        if(displayCanvas == 'showSync'){
            // setup params for QuickSync process - set AdPoint event subscriber - QuickSync of selected Account
            gen.writeStringField('Operation', 'SyncCustomer');
            // set Account SF ID to event - this Account ID will be prioritized by QuickSync process in AdPoint
            gen.writeStringField('SFCustomerID', accid);
            // set Subscriber string to current SF Org name - so event will be processed by right SyncAgent instance (SER-1009)
            gen.writeStringField('SubscriberID', AdPoint_Util.getOrgName());
        } else {
            // setup params for standard booking process
            gen.writeStringField('Operation', canvasOperation);
            gen.writeStringField('FormMode', FormMode);
            if(apOrderId == null){
                gen.writeObjectField('NewOrder', newOrder);
            } else {
                gen.writeStringField('OrderID', apOrderId);
            }
            if(adForEdit != null){
                gen.writeStringField('OrderItemID', adForEdit);
            } else {
                gen.writeNumberField('PresetCurrencyID', Adpoint_Canvas_Helper.getAdpointCurrency(usedCurrency));
            }
            if(accid != null){
                gen.writeStringField('PresetCustomAdStatusID', Adpoint_Canvas_Helper.getConfirmedStatusId()); // confirmed
            }
        }
        gen.writeEndObject();

        String pretty = gen.getAsString();
        return pretty;
    } // getCanvasParams() END

    /**
        Method on prepare url adress
    */
    public String getRetryURL(){
        system.debug(logginglevel.error,'NewAdsP ' + newAds);
        showTryAgainButton = true;
        String retURL = '/apex/Adpoint_Ads?';
        system.debug(loggingLevel.Error,'getRetryURL');
        if(adtype != null) {
            retURL += 'adtype='+adtype;                 system.debug(loggingLevel.Error,'getRetryURL: adtype != null');
        }
        if(accid != null) {
            retURL += '&accid='+accid;                  system.debug(loggingLevel.Error,'getRetryURL: accid != null');
            retURL += '&newid='+conid;
        } else if(oppid != null) {
            retURL += '&oppid='+oppid;                  system.debug(loggingLevel.Error,'getRetryURL: oppid != null');
        }
        if(apOrderId != null) {
            retURL += '&orderid='+apOrderId;            system.debug(loggingLevel.Error,'getRetryURL: apOrderId != null');
        }
        if(adForEdit != null) {
            retURL += '&adid='+adForEdit;               system.debug(loggingLevel.Error,'getRetryURL: adForEdit != null');
        } else if(newAds != null) {
            if(newAds.countMatches('"OrderItemID":') == 0){
                retURL += '';                           system.debug(loggingLevel.Error,'getRetryURL: newAds != null');
            } else if(newAds.countMatches('"OrderItemID":') == 1){
                retURL += '&adid='+newAds.substringBetween('"OrderItemID":', ',');  system.debug(loggingLevel.Error,'getRetryURL: newAds.countMatches(OrderItemID) == 1');
            } else {
                set<String> adAdIds = new set<String>();                            system.debug(loggingLevel.Error,'getRetryURL:else');
                for(String oneAd : newAds.split('\\},\\{')){ // \\ is for escape { in regular expression
                    adAdIds.add(oneAd.substringBetween('"OrderItemID":', ',').replace('"', ''));
                }
                system.debug(loggingLevel.Error,'getRetryURL: adAdIds: ' + adAdIds);
                for(OpportunityLineItem objOli : [SELECT Id, AdPoint_Id__c FROM OpportunityLineItem WHERE AdPoint_Id__c IN :adAdIds]){
                    if(adAdIds.contains(objOli.AdPoint_Id__c)) {
                        adAdIds.remove(objOli.AdPoint_Id__c);
                    }
                }
                list<String> lstAdId = new list<String>(adAdIds);
                if(adAdIds.size() == 1) {
                    retURL += '&adid='+String.valueOf(lstAdId[0]);                  system.debug(loggingLevel.Error,'getRetryURL: adAdIds.size() == 1');
                } else if(adAdIds.size() >= 1) {
                    retURL = '';
                    adForEdit = lstAdId[0];
                    adminErrorMessage = (adminErrorMessage != null) ? adminErrorMessage : '' + Label.More_NotExist_Ids + String.valueOf(adAdIds); system.debug(loggingLevel.Error,'getRetryURL: adAdIds.size() >= 1');
                    return retURL;
                } else {
                    retURL = '';
                    adForEdit = null;
                    adminErrorMessage  = (adminErrorMessage != null) ? adminErrorMessage : '' +  Label.Id_Not_Found_In_Json + String.valueOf(adAdIds);    system.debug(loggingLevel.Error,'getRetryURL: ELSE');
                    return retURL;
                }
            }
        }
        return retURL;
    } // getRetryURL() END

    /**
     *  Method to convert value to String value of an expected AdPoint payload format
     *
     *   @param  fieldValue
     *   @return String value of an expected
    */
    private String ConvertFieldValueToString(Object fieldValue){
        if (fieldValue instanceof String) {
            return (String)fieldValue;
        } else if (fieldValue instanceof Boolean) {
            return ((fieldValue == true) ? '1' : '0');
        } else if (fieldValue instanceof Integer) {
            return fieldValue.toString();
        }
        return '';
    }

    /**
     *  Method checking Custom Setting parameter holding field name <fieldName> of SObject with type <objectType>:
     *  - if field populated in Custom Setting
     *  - if field is actually existing on SObject
     *
     *   @param  fieldName
     *   @param  objectType
     *   @return if <fieldName> is valid for use as SObject Field name
    */
    private boolean isSettingFieldValid(String fieldName, SObjectType objectType){
        return fieldName != null &&
                        fieldName != '' &&
                        objectType.getDescribe().fields.getMap().get(fieldName) != null;
    }

    @TestVisible
        /**
        *  Method on prepare Order
        *  @param  accid
        *  @param  oppid
        *  @param  contact id
        */
    private void prepareOrder(Id accid, Id oppid, Id contactid){
        // Declare variables
        newOrder = new OrderRecord();

        // If opportunity id isn't null
        if(oppid != null) {
            Opportunity opp;
            // check custom settings if there is any FlagFields to use
            String FlagField_Opp_Enforce1OrderPerInvoice = AdPoint_Settings.getFlagField_Enforce1OrderPerInvoice(AdPoint_Settings.getFlagField_Enforce1OrderPerInvoice_param.Opportunity);
            Boolean addField_Enforce1OrderPerInvoice = isSettingFieldValid(FlagField_Opp_Enforce1OrderPerInvoice, Opportunity.getSObjectType());

            // Obtain values from Opportunity
            String query =
                    'SELECT Id, ' +
                    'AdPoint_Customer_Id__c, ' +
                    'AdPoint_Media_Agency_Id__c, ' +
                    'AdPoint_Opportunity_Contact__c, ' +
                    'Adpoint_Order_Name__c, ' +
                    'AdPoint_OrderType_Isconsolidated__c, ' +
                    'AdPoint_Id__c, ' +
                    'Adpoint_Currency__c, ' +
                    'PO_Reference__c, ' +
                    'Client_Product_and_id__c, ' +
                    'NMR_Major_Cat__c, ' +
                    'Is_Consolidated_Order__c, ' +
                    'Advertising_Agency__c, ' +
                    'Advertising_Agency__r.Payment_Type__c, ' +
                    'Account.Payment_Type__c, ' +
                    'Account.Credit_Status__c, ' +
                    'Account.AdPointPaymentConditions__c, ' +
                    'Advertising_Agency__r.AdPointPaymentConditions__c, ' +
                    'AdPoint_Invoicing_Address_ID__c,' +
                    'Portfolio__c '
            ;

            // add dynamc fields form Custom Setting setup
            if (addField_Enforce1OrderPerInvoice) {
                query += ', ' + FlagField_Opp_Enforce1OrderPerInvoice;
            }

            query +=
                    ' FROM Opportunity ' +
                    'WHERE Id = :oppid '
            ;

            list<Opportunity> lstOpps = Database.query(query);

            opp = lstOpps[0];
            String APcontactid;
            if(contactid == null) {
                APcontactid = opp.AdPoint_Opportunity_Contact__c;
            } else {// todo, I do not know when it will not be contactid null
                list<Contact> lstCont = new list<Contact>([SELECT Id, AccountId, Adpoint_Id__c, Account.Adpoint_Id__c FROM Contact WHERE Id = :conid]);
                APcontactid = lstCont[0].Adpoint_Id__c;
            }
            // Created new Order record
            newOrder.CustomerID = Integer.valueOf(opp.AdPoint_Customer_Id__c); // Integer
            newOrder.MediaAgencyID = (string.isBlank(opp.AdPoint_Media_Agency_Id__c) || opp.AdPoint_Media_Agency_Id__c == '0') ? -1 : Integer.valueOf(opp.AdPoint_Media_Agency_Id__c); // Integer
            newOrder.ContactID = string.isBlank(APcontactid) ? 0 : Integer.valueOf(APcontactid); // Integer
            newOrder.OrderName = Adpoint_Canvas_Helper.cutString(opp.Adpoint_Order_Name__c,80,'.'); // String
            newOrder.CurrencyID = Integer.valueOf(opp.Adpoint_Currency__c); // Integer
            newOrder.RefNo1 = opp.PO_Reference__c; // String
            newOrder.RefNo2 = null; // String
            newOrder.BrandName = null; //opp.Client_Product_and_id__c; // String
            newOrder.MarketLocalName = null; //opp.NMR_Major_Cat__c; // String
            newOrder.MarketID = 0; // Integer
            newOrder.PipelineID = (opp.AdPoint_Id__c == null) ? 0 : Integer.valueOf(opp.AdPoint_Id__c); // Integer
            if(Integer.valueOf(opp.AdPoint_OrderType_Isconsolidated__c) == 3) { // it's prepay
                newOrder.AutoCalculatePrepayment = 1; // Boolean
            } else {
                newOrder.AutoCalculatePrepayment = 0; // Boolean
            }
            String paymentType;
            if(opp.Advertising_Agency__c == null || opp.AdPoint_Media_Agency_Id__c == '0'){
                paymentType = opp.Account.Payment_Type__c;
                newOrder.InvoiceTo = 'customer';
                newOrder.PaymentConditions = opp.Account.AdPointPaymentConditions__c; // String
            } else {
                paymentType = opp.Advertising_Agency__r.Payment_Type__c;
                newOrder.InvoiceTo = 'agency'; // String
                newOrder.PaymentConditions = opp.Advertising_Agency__r.AdPointPaymentConditions__c; // String
            }
            if(paymentType == 'Pre-pay order') {
                newOrder.PrepaymentRequiredCode = 1;
            } else if(paymentType == 'Pre-pay Ad') {
                newOrder.PrepaymentRequiredCode = 2;
            } else {
                newOrder.PrepaymentRequiredCode = 0;
            }

            newOrder.InvoicingOfficeID = -1;
            if((opp.Account.Credit_Status__c != null) &&
                    (opp.Account.Credit_Status__c.toUpperCase() == 'HOLD' || opp.Account.Credit_Status__c.toUpperCase() == 'STOP')) {
                newOrder.CreditCheck = 1; // Integer 0/1
            } else {
                newOrder.CreditCheck = 0; // Integer 0/1
            }

            //if(opp.Is_Consolidated_Order__c) {
            //newOrder.InvoicingMethod = 'ByOrder';
            newOrder.InvoicingOption = 'MultiChannel';
            newOrder.InvoiceType = 0; //2;MAN20200907
            //} else {
            newOrder.InvoicingMethod = 'ByAd';
            //newOrder.InvoicingOption = 'SingleChannel';
            //newOrder.InvoiceType = 1;
            //}*/

            newOrder.ContractID = contractAdpointId;
            newOrder.InvoicingAddressID = (opp.AdPoint_Invoicing_Address_ID__c == null) ? -1 /* Use default AdPoint Invoicing address */ : Integer.valueof(opp.AdPoint_Invoicing_Address_ID__c);
            newOrder.PortfolioName = (opp.Portfolio__c == null) ? '' : opp.Portfolio__c;

            // populate dynamc fields form Custom Setting setup
            if (addField_Enforce1OrderPerInvoice) {
                newOrder.Enforce1OrderPerInvoice = ConvertFieldValueToString(opp.get(FlagField_Opp_Enforce1OrderPerInvoice));
            }
        }
        //If Account id isn't null
        else if (accid != null) {
            // check custom settings if there is any FlagFields to use
            String FlagField_Con_Enforce1OrderPerInvoice = AdPoint_Settings.getFlagField_Enforce1OrderPerInvoice(AdPoint_Settings.getFlagField_Enforce1OrderPerInvoice_param.Contact);
            Boolean addField_Enforce1OrderPerInvoice = isSettingFieldValid(FlagField_Con_Enforce1OrderPerInvoice, Contact.getSObjectType());

            // qenerate Query for Contact
            String query =
                    'SELECT ' +
                    'Id, ' +
                    'AccountId, ' +
                    'Adpoint_Id__c, ' +
                    'Account.Adpoint_Id__c, ' +
                    'Account.Name, ' +
                    'Account.Parent.RecordTypeId, ' +
                    'Account.Parent.Adpoint_Id__c, ' +
                    'Account.Payment_Type__c, ' +
                    'Account.Credit_Status__c, ' +
                    'Account.AdPointPaymentConditions__c '
            ;

            // add dynamc fields form Custom Setting setup
            if (addField_Enforce1OrderPerInvoice) {
                query += ', ' + FlagField_Con_Enforce1OrderPerInvoice;
            }

            query +=
                    ' FROM Contact ' +
                    'WHERE Id = :contactid'
            ;

            list<Contact> lstCont = Database.query(query);
            Contact cont = lstCont[0];

            // Created new Order record
            newOrder.CustomerID = Integer.valueOf(cont.Account.AdPoint_Id__c); // Integer
            if(cont.Account.Parent.RecordTypeId == AdPoint_Settings.AgencyAccRecordTypeId && cont.Account.Parent.Adpoint_Id__c != null) {
                newOrder.MediaAgencyID = string.isBlank(cont.Account.Parent.Adpoint_Id__c) ? -1 : Integer.valueOf(cont.Account.Parent.Adpoint_Id__c); // Integer
            } else {
                newOrder.MediaAgencyID = -1;
            }
            newOrder.ContactID = string.isBlank(cont.Adpoint_Id__c) ? 0 : Integer.valueOf(cont.Adpoint_Id__c); // Integer
            //newOrder.OrderName    = Adpoint_Canvas_Helper.cutString(cont.Account.Name + '/' + clientProd.Name,80,'.');
            newOrder.OrderName  = newOrderName;
            newOrder.InvoicingOfficeID = -1; // Integer
            newOrder.PipelineID = 0;
            newOrder.CurrencyID = Adpoint_Canvas_Helper.getAdpointCurrency(usedCurrency);//20;
            if(PoRefNum != null) {
                newOrder.RefNo1 = PoRefNum;
            } else {
                newOrder.RefNo1 = null; // String
            }
            newOrder.RefNo2 = null; // String
            newOrder.BrandName = null; //clientProd.Name + ' - ' + clientProd.Id;
            newOrder.MarketLocalName = null; //clientProd.NMR_Major_Category__c;
            newOrder.MarketID = 0; // Integer
            String paymentType = cont.Account.Payment_Type__c;
            if(paymentType == 'Pre-pay Ad' || paymentType == 'Pre-pay order') {
                newOrder.AutoCalculatePrepayment = 1; // Boolean
            } else {
                newOrder.AutoCalculatePrepayment = 0; // Boolean
            }

            if(paymentType == 'Pre-pay order') {
                newOrder.PrepaymentRequiredCode = 1;
            } else if(paymentType == 'Pre-pay Ad') {
                newOrder.PrepaymentRequiredCode = 2;
            } else {
                newOrder.PrepaymentRequiredCode = 0;
            }

            if(cont.Account.Credit_Status__c != null && (cont.Account.Credit_Status__c.toUpperCase() == 'HOLD' || cont.Account.Credit_Status__c.toUpperCase() == 'STOP')) {
                newOrder.CreditCheck = 1; // Integer 0/1
            } else {
                newOrder.CreditCheck = 0; // Integer 0/1
            }
            newOrder.InvoiceTo = 'customer'; // String
            newOrder.InvoicingMethod = 'ByAd';
            //newOrder.InvoicingOption = 'SingleChannel';
            //newOrder.InvoiceType = 1;
            //newOrder.InvoicingMethod = 'ByOrder';
            newOrder.InvoicingOption = 'MultiChannel';
            newOrder.InvoiceType = 0; // 2; MAN20200907

            newOrder.ContractID = contractAdpointId;
            newOrder.InvoicingAddressID = -1;
            newOrder.PortfolioName = (UrlParam_PortfolioName == null) ? '' : UrlParam_PortfolioName;

            //newOrder.PaymentConditions = cont.Account.AdPointPaymentConditions__c; // String

            // populate dynamc fields form Custom Setting setup
            if (addField_Enforce1OrderPerInvoice) {
                newOrder.Enforce1OrderPerInvoice = ConvertFieldValueToString(cont.get(FlagField_Con_Enforce1OrderPerInvoice));
            }
        } // else if

        System.debug(LoggingLevel.ERROR, newOrder);
    } // prepareOrder()

    /**
        Method is called from the page for created new Contact
    */
    public void runSyncForContact() {
        Adpoint_Canvas_Helper.ImmediateCreateContact(conid);
    } // runSyncForContact

    /**
        Method is called from the page when the user clicks on an error in the "Contact Administrator"
    */
    public void messageAboutcontactAdmin(){
        // View message about it that,admin was informed of the error
        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM,  Label.Admin_Informed_About_Err + '<a href="' +returnURL+'">'+Label.Close+'</a>'));
        showErrorButtons = false;
    } // contactAdmin()

    /**
        Method to fill error object with missing data and contact administrator
    */
    public void contactAdmin(){
        // Obtain values for filling error message.
        String retURL = 'apex/Adpoint_Ads?';
        String objType = 'Opportunity';
        String objID = '';
        if(adtype != null) {
            retURL += 'adtype='+adtype;
        }
        if(oppid != null) {
            retURL += '&oppid='+oppid;
            objID = oppid;
        }
        if(accid != null) {
            retURL += '&accid='+accid;
            retURL += '&newid='+conid;
            objType = 'Account';
            objID = accid;
        }
        if(apOrderId != null) {
            retURL += '&orderid='+apOrderId;
        }
        if(WhatIsEdited == 'OrderLine') {
            retURL += '&orderadid='+adForEdit;
        } else {
            retURL += '&adid='+adForEdit;
        }
        Adpoint_Canvas_Helper.addErrorLog(objType, objID, title, adForEdit,  adminErrorMessage, newAds, retURL);
        // Created new record
        if(adminErrorMessage != null){
            AdPoint_Error__c adpError = new AdPoint_Error__c(
                    AdPoint_Id__c = adForEdit,
                    Error_Message__c = adminErrorMessage,
                    External_link_to_object__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + objID,
                    Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + retURL,
                    Object_Type__c = objType,
                    Status__c = 'Reported',
                    Stack_Trace__c = 'Adpoint_Ads',
                    Received_data__c = newAds

            );
            // Insert error messages to DB
            insert adpError;
        }
    }
    /**
        Method is called from the page when the user clicks on an error in the "try it again"
    */
    public void doNothing(){}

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
        public Integer ContractID {get; set;}
        public Integer InvoicingAddressID {get; set;}
        public String PortfolioName {get; set;}
        public String Enforce1OrderPerInvoice {get; set;}

        public OrderRecord() {
            this.ContractID = 0;
            this.InvoicingAddressID = -1;
            this.PortfolioName = '';
            this.Enforce1OrderPerInvoice = '0';
        }
    } // OrderRecord()
}