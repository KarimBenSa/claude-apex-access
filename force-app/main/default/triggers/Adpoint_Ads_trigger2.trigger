trigger Adpoint_Ads_trigger2 on AdPoint_Stage_Ad__c (after insert) {

    // Define variables
    String adminErrorMessage;
    Boolean errorWithProductid = false;
    Boolean confirmed = true;
    Boolean multiCurrencyEnabled = Schema.getGlobalDescribe().containsKey('CurrencyType');
    String currencyiFEnabled = (Schema.getGlobalDescribe().containsKey('CurrencyType')) ? ' ,currencyIsoCode' : ' ';
    String defaultCurrencyIso = UserInfo.getDefaultCurrency();
    Id idRecord;
    Datetime currentDate;

    //map<String,String> mapErrors = new Map<String,String>();
    map<String,AdPoint_Error__c> mapErrors = new map<String,AdPoint_Error__c>();
    // List Oli which will be inserted to database
    list<OpportunityLineItem> lstOli = new list<OpportunityLineItem>();
    // List Oli which will be deleted from database
    list<OpportunityLineItem> lstOLIforDel = new list<OpportunityLineItem>();
    //Maps Oli which existed in database
    map<String, OpportunityLineItem> mapExistOLIbyAdpointId = new map<String, OpportunityLineItem>();
    // Maps Products in database
    map<String, String> mapProductSFDCIds = new map<String, String>();
    Adpoint_Order_Header__c tempOrder;
    // Map AdPoint_Order_Line which will be inserted to database
    map<String,AdPoint_Order_Line__c> mapAds = new map<String,AdPoint_Order_Line__c>();
    AdPoint_Order_Line__c tempAd;
    // Map currency products
    map<String,AdPoint_Stage_Ad__c> mapEdition_c = new map<String,AdPoint_Stage_Ad__c>();
    map<String,Id> mapIdByOrderItem = new map<String,Id>();
    map<String,Id> mapErrorbyAdpointId = new map<String,Id>();
    map<String,Id> mapAdpointStageIdbyOrderItem = new map <String,Id>();
    // map is used to bound Upserted List with subsequent UpsertResult thru List position (index)
    map<Integer, AdPoint_Stage_Ad__c> mapAdpointAdByListIndex = new map <Integer, AdPoint_Stage_Ad__c>();
    // map is used to bound AdPoint Order with its AdPoint Lines
    map<String, AdPoint_Order_Header__c> mapOrderHeaderByOrderLineAPId = new map <String, AdPoint_Order_Header__c>();
    // map of all related Order Headers - existing and also newly created - this will be upserted into DB
    map<String, Adpoint_Order_Header__c> mapOrderHeaderByAdPointId = new Map<String, Adpoint_Order_Header__c>();

    set<String> setOrderItem = new set<String>();
    set<String> setErrorOrderItem = new set<String>();
    set<String> setErrorMappingOrderItem = new set<String>();

    // List which will be insert to database
    list<Database.UpsertResult> DBresults;
    list<Database.DeleteResult> DBDelresults;
    list<Database.UpsertResult> DBresults_Order;
    list<Database.UpsertResult> DBresults_Book;


    // Map used fields on Oli
    map<String, AdPoint_Field_Mapping__c> fieldMapOli = AdPoint_Navigator.getSalesforceTableFieldMappings('AdPoint_Stage_Ad__c', 'OpportunityLineItem',true);
    // Map used fields on Adpoint Ad Line
    map<String, AdPoint_Field_Mapping__c> fieldMapAdpointOrderLine = AdPoint_Navigator.getSalesforceTableFieldMappings('AdPoint_Stage_Ad__c', 'AdPoint_Order_Line__c',true);

    system.debug(logginglevel.error,'Stage fieldMapAdpointOrderLine :' + fieldMapAdpointOrderLine);

    // Existed set AdpointId in Opp
    set<String> setExistAdpointAdId = new set<String>();
    // Id opps
    set<Id> opp_Id = new set<Id>();
    // IDs of orders related to Ads
    set<String> ListOfOrderIDs = new set<String>();

    Integer TriggerNewListIndex = 0;

    // Obtained the ID of incoming opp
    for (AdPoint_Stage_Ad__c Adp_stage : Trigger.new) {
        opp_Id.add(Adp_stage.Opportunity__c);
        mapEdition_c.put(Adp_stage.OrderItemID__c, Adp_stage);
        mapAdpointStageIdbyOrderItem.put(Adp_stage.OrderItemID__c,Adp_stage.Id);
        // gather all OrderHeader IDs
        ListOfOrderIDs.add(String.valueOf(Adp_stage.OrderID__c));
        // asign number to every record - for bind to UpsertResult later
        mapAdpointAdByListIndex.put(TriggerNewListIndex++, Adp_stage);
    }

    // query all Adpoint_Order_Headers
    // move query result to map
    for (Adpoint_Order_Header__c OrderHeader : [SELECT Id,
    AdPoint_Id__c,
    AdPoint_Customer_Id__c,
    AdPoint_Opportunity_Id__c,
    Opportunity__c,
    Name,
    AdPoint_Order_Ref__c
    FROM Adpoint_Order_Header__c
    WHERE AdPoint_Id__c IN :ListOfOrderIDs]) {
        mapOrderHeaderByAdPointId.put(OrderHeader.AdPoint_Id__c, OrderHeader);
    }

    // Map opp
    //map<Id, Opportunity> mapOpportunityById = new map<Id, Opportunity>([SELECT id, CurrencyIsoCode,AdPoint_Customer_Id__c,AdPoint_Id__c,Adpoint_Order_Name__c FROM Opportunity WHERE id IN :opp_Id]);
    map<Id, sObject> mapOpportunityById = new Map<Id, sObject>(Database.query(
            'SELECT id'+ currencyiFEnabled + ', AdPoint_Customer_Id__c, AdPoint_Id__c, Adpoint_Order_Name__c ' +
            '  FROM Opportunity ' +
            ' WHERE id IN :opp_Id'));

    system.debug(logginglevel.error,'Currency' + mapOpportunityById);

    // Obtained set Adpoint Id and exist Oli from database OLI
    for(OpportunityLineItem objOLI : [SELECT Id, AdPoint_Id__c, Adpoint_External_Product_ID__c, PricebookEntryId FROM OpportunityLineItem WHERE OpportunityId IN :opp_Id]){
        setExistAdpointAdId.add(objOLI.AdPoint_Id__c);
        mapExistOLIbyAdpointId.put(objOLI.AdPoint_Id__c, objOLI);
    }

    // Loop for created Oli, Orders and AdPoint_Order_Line__c
    for (AdPoint_Stage_Ad__c Stage_Ad : Trigger.new ) {
        system.debug(logginglevel.error,'Stage_Ad ' + Stage_Ad);
        // Part for created Olis
        // Each new pipeline have status "In Draft"
        /*if(Stage_Ad.Process_type__c == 'Oli'){
            OpportunityLineItem tempOli;
            // Created new Oli
            tempOli = new OpportunityLineItem(
                AdPoint_Id__c = Stage_Ad.OrderItemID__c,
                AdPoint_Order_Id__c = String.valueOf(Stage_Ad.OrderID__c),
                OpportunityId = Stage_Ad.Opportunity__c,
                Quantity = 1,
                Status__c = Stage_Ad.AdStatus__c,
                Ad_Type__c = Stage_Ad.AdPattern__c,
                Gross_Amount__c = Stage_Ad.GrossPrice__c,
                UnitPrice = Stage_Ad.GrossPrice__c
            );
            // Set Discount on the basis of GrossPrice__c
            if(Stage_Ad.GrossPrice__c != 0) {
                tempOli.Discount = 100 - ( (Stage_Ad.NetPrice__c /Stage_Ad.GrossPrice__c )*100);
            }
            else{
                tempOli.Discount = 0;
            }
            // Set fields on the basis of value in AdPattern__c
            if(Stage_Ad.AdPattern__c == 'Digital') {
                for (string key : fieldMapOli.keySet()){
                    try{
                        tempOli.put(key,Stage_Ad.get(fieldMapOli.get(key).AdPoint_Stage_Object_Field__c));
                    }
                    // When an error occurs during mapping
                    catch (Exception e){
                        if (adminErrorMessage == null) {
                            adminErrorMessage = '';
                        }
                        adminErrorMessage += Label.Err_During_Mapping_Oli + ' ' + key + ': ' +e.getMessage() + '\n' + 'Not entered value: ' + Stage_Ad.get(fieldMapOli.get(key).AdPoint_Stage_Object_Field__c) + '\n' + ' Fix mapping: ' + URL.getSalesforceBaseUrl().toExternalForm() + '/' + fieldMapOli.get(key).Id  + '\n\n';
                        setErrorMappingOrderItem.add(Stage_Ad.OrderItemID__c);
                    }
                }
            }
            // Set fields on the basis of value in AdPattern__c
            else if(Stage_Ad.AdPattern__c == 'Display' || Stage_Ad.AdPattern__c == 'Classified'){
               for (string key : fieldMapOli.keySet()){
                    try{
                        tempOli.put(key,Stage_Ad.get(fieldMapOli.get(key).AdPoint_Stage_Object_Field__c));
                    }
                    // When an error occurs during mapping
                    catch (Exception e){
                        if (adminErrorMessage == null) {
                            adminErrorMessage = '';
                        }
                        adminErrorMessage += Label.Err_During_Mapping_Oli + ' ' + key + ': ' +e.getMessage() + '\n' + 'Not entered value: ' + Stage_Ad.get(fieldMapOli.get(key).AdPoint_Stage_Object_Field__c) + '\n' +  'Fix mapping: ' + URL.getSalesforceBaseUrl().toExternalForm() + '/' + fieldMapOli.get(key).Id  + '\n\n';
                    }
                }
            }
            // Set fields on the basis of value in AdPattern__c
            else if(Stage_Ad.AdPattern__c == 'Insert'){
                for (string key : fieldMapOli.keySet()){
                    try{
                        tempOli.put(key,Stage_Ad.get(fieldMapOli.get(key).AdPoint_Stage_Object_Field__c));
                    }
                    // When an error occurs during mapping
                    catch (Exception e){
                        if (adminErrorMessage == null) {
                            adminErrorMessage = '';
                        }
                        adminErrorMessage += Label.Err_During_Mapping_Oli + ' ' + key + ': ' +e.getMessage() + '\n' + 'Not entered value: ' + Stage_Ad.get(fieldMapOli.get(key).AdPoint_Stage_Object_Field__c) + '\n' +  'Fix mapping: ' + URL.getSalesforceBaseUrl().toExternalForm() + '/' + fieldMapOli.get(key).Id  + '\n\n';
                        setErrorMappingOrderItem.add(Stage_Ad.OrderItemID__c);
                    }
                }
            }
            // Add Oli to List
            lstOli.add(tempOli);
        }*/
        // Part for created Orders and AdPoint_Order_Line__c
        // Pipelines which dont have status "In Draft"
        //else {
        // for existing Adpoint_Order_Header - use it
        tempOrder = mapOrderHeaderByAdPointId.get(String.valueOf(Stage_Ad.OrderID__c));

        // NOT existing Adpoint_Order_Header
        if (tempOrder == null) {
            // Created Orders
            tempOrder = new Adpoint_Order_Header__c();
            if(Stage_Ad.AccId__c == null){
                tempOrder.AdPoint_Customer_Id__c = String.valueOf(mapOpportunityById.get(Stage_Ad.Opportunity__c).get('AdPoint_Customer_Id__c'));
                tempOrder.AdPoint_Opportunity_Id__c = String.valueOf(mapOpportunityById.get(Stage_Ad.Opportunity__c).get('AdPoint_Id__c'));
                tempOrder.Opportunity__c = Stage_Ad.Opportunity__c;
            }
            tempOrder.AdPoint_Id__c = (Stage_Ad.OrderIdHeader__c != null) ? Stage_Ad.OrderIdHeader__c : String.valueof(Stage_Ad.OrderID__c) ;
            // SchM 11.7.2017
            //tempOrder.Name = (Stage_Ad.Name__c != null) ? Stage_Ad.Name__c : String.valueOf(mapOpportunityById.get(Stage_Ad.Opportunity__c).get('Adpoint_Order_Name__c'));
            // ROS - custom code change
            tempOrder.Name = (Stage_Ad.OrderName__c != null) ? Stage_Ad.OrderName__c : String.valueOf(mapOpportunityById.get(Stage_Ad.Opportunity__c).get('Adpoint_Order_Name__c'));
            tempOrder.AdPoint_Order_Ref__c = Stage_Ad.RefNum__c;
            system.debug(LoggingLevel.Error, fieldMapAdpointOrderLine.get('CurrencyIsoCode'));
            if(fieldMapAdpointOrderLine.get('CurrencyIsoCode') != null) {
                tempOrder.put('CurrencyIsoCode', Stage_Ad.get('currency__c'));
            }
            mapOrderHeaderByAdPointId.put(tempOrder.AdPoint_Id__c,tempOrder);
            system.debug(LoggingLevel.Error, tempOrder);
        } // else

        // Created new AdPoint_Order_Line__c
        tempAd = new AdPoint_Order_Line__c();
        // populate mandatory fields
        tempAd.AdPoint_Id__c = Stage_Ad.OrderItemID__c;

        // populate other fields according to FieldMapping
        for (string key : fieldMapAdpointOrderLine.keySet()){
            try{
                tempAd.put(key,Stage_Ad.get(fieldMapAdpointOrderLine.get(key).AdPoint_Stage_Object_Field__c));
            }
            // When an error occurs during mapping
            catch (Exception e){
                if (adminErrorMessage == null) {
                    adminErrorMessage = '';
                }
                adminErrorMessage += Label.Err_During_Mapping_AdPoint_Order_Line + '' + key + ': ' +e.getMessage() + '\n' + 'Not entered value: ' + Stage_Ad.get(fieldMapAdpointOrderLine.get(key).AdPoint_Stage_Object_Field__c) + '\n' +  'Fix mapping: ' + URL.getSalesforceBaseUrl().toExternalForm() + '/' + fieldMapAdpointOrderLine.get(key).Id  + '\n\n';
            }
        }

        // remember which Order Header is related to this Line AdPoint_Id (to bind it thru lookup later)
        if (tempOrder.AdPoint_Id__c != null ){
            mapOrderHeaderByOrderLineAPId.put(tempAd.AdPoint_Id__c, tempOrder);
        }

        system.debug(logginglevel.error,'Stage ' + Stage_Ad );
        system.debug(logginglevel.error,'Stage accid ' + Stage_Ad.AccId__c );
        system.debug(logginglevel.error,'Stage fieldMapAdpointOrderLine :' + fieldMapAdpointOrderLine);
        system.debug(logginglevel.error,'Stage AdPoint_Id__c ' + fieldMapAdpointOrderLine.get('AdPoint_Id__c'));
        //system.debug(logginglevel.error,'Stage AdPoint_Id__c.AdPoint_Stage_Object_Field__c ' + fieldMapAdpointOrderLine.get('AdPoint_Id__c').AdPoint_Stage_Object_Field__c);
        //system.debug(logginglevel.error,'Stage booked ' + Stage_Ad.get(fieldMapAdpointOrderLine.get('AdPoint_Id__c').AdPoint_Stage_Object_Field__c) );

        // Set booked pipelines Status "Confirmed"
        if(Stage_Ad.AccId__c == null){
            OpportunityLineItem tempOli;
            tempOli = new OpportunityLineItem();
            tempOli.Status__c = 'Confirmed';
            tempOli.Ad_Type__c = Stage_Ad.AdPattern__c;
            tempOli.OpportunityId = Stage_Ad.Opportunity__c;
            tempOli.AdPoint_Order_Id__c = String.valueOf(Stage_Ad.OrderID__c);
            tempOli.Adpoint_Id__c = Stage_Ad.OrderItemID__c;
            tempOli.Quantity = 1;

            tempOli.put('AdPoint_Id__c',Stage_Ad.get(fieldMapAdpointOrderLine.get('AdPoint_Id__c').AdPoint_Stage_Object_Field__c));
            lstOli.add(tempOli);
        }

        // Aded AdPoint_Order_Line__c to Maps
        mapAds.put(tempAd.AdPoint_Id__c,tempAd);
        //}
        // Add error message to map for current opp
        if(adminErrorMessage != null){
            mapErrors.put(Stage_Ad.OrderItemID__c,new AdPoint_Error__c(AdPoint_Id__c = Stage_Ad.OrderItemID__c,
                    Error_Message__c = Label.Err_During_Mapping_Or_Order_Not_Upserted + '\n' + adminErrorMessage,
                    External_link_to_object__c = '', Fix_Url__c = '', Object_Type__c = 'AdPoint_Stage_Ad__c',Status__c = 'Reported',Stack_Trace__c = 'Adpoint_Ads_trigger'
            ));
            adminErrorMessage = '';
            setErrorOrderItem.add(Stage_Ad.OrderItemID__c);
        }
        setOrderItem.add(Stage_Ad.OrderItemID__c);
    } // End loop

    // Insert or update new/existed Orders
    try {
        DBresults_Order = Database.upsert(mapOrderHeaderByAdPointId.values(), Adpoint_Order_Header__c.Fields.AdPoint_Id__c);
    } catch (Exception ex) { // If insert or update ended with issue
        if (adminErrorMessage == null) {
            adminErrorMessage = '';
        } // if

        adminErrorMessage += Label.Order_Was_Not_Uppserted + ' '+ ex.getMessage() + '<br><br>'+ Label.Record + '' + String.valueOf(mapOrderHeaderByAdPointId) + '\n';

        // UpsertResult is bound to Upserted records thru Trigger.new List index mapped in <mapAdpointAdByListIndex>
        // We rely on same order of lists
        if (DBresults_Order != null) {
            TriggerNewListIndex = 0;
            for (Database.UpsertResult ur : DBresults_Order) {
                if (ur.isSuccess() == false) {
                    setErrorMappingOrderItem.add(mapAdpointAdByListIndex.get(TriggerNewListIndex).OrderItemID__c);
                } // if
                TriggerNewListIndex++;
            } // for
        }
    } // catch

    system.debug(logginglevel.error,'mapOrderHeaderByOrderLineAPId ' + mapOrderHeaderByOrderLineAPId );

    // after DB operation we have OrderHeaders IDs - we can bind them to OrderLines
    for (AdPoint_Order_Line__c tmpOrderLine : mapAds.values()) {
        // bind OrderLine with its OrderHeader
        if (mapOrderHeaderByOrderLineAPId.get(tmpOrderLine.AdPoint_Id__c) != null) {
            tmpOrderLine.AdPoint_Order__c = mapOrderHeaderByOrderLineAPId.get(tmpOrderLine.AdPoint_Id__c).Id;
        } // if
    } // for

    // Called method for allocating Pricebook ID
    //addPricebookEntryId();

    for(AdPoint_Stage_Ad__c ids : ([Select Id,OrderItemID__c FROM AdPoint_Stage_Ad__c WHERE OrderItemID__c IN: setOrderItem])){
        mapIdByOrderItem.put(ids.OrderItemID__c,ids.Id);
    }
    // --------------------------========== Insert to Database ==========------------------------------------------------------
    String fixUrl;
    // Upsert OpportunityLineItem to database
    DBresults = Database.upsert(lstOli, OpportunityLineItem.Fields.AdPoint_Id__c,false);
    // Loop which writes error to Canvas error
    for(integer i=0; i< DBresults.size();i++){
        Database.UpsertResult ir = DBresults[i];
        // Part for unsuccessful inserted record
        if(!ir.isSuccess()){
            for(Database.Error err : ir.getErrors()){
                if (mapErrors.get(lstOLi[i].AdPoint_Id__c) != null){
                    adminErrorMessage = mapErrors.get(lstOLi[i].AdPoint_Id__c).Error_Message__c + Label.Oli_Was_Not_Upserted + ' ' + err.getMessage() + ' ->' + String.valueOf(lstOLi[i]);
                }
                else{
                    adminErrorMessage = Label.Oli_Was_Not_Upserted + ' ' + err.getMessage() + ' ->' + String.valueOf(lstOLi[i]);
                }

                system.debug(logginglevel.error,'adminErrorMessage' + adminErrorMessage);
                // Add error message to errrors map
                if(adminErrorMessage != null){
                    mapErrors.put(lstOLi[i].AdPoint_Id__c,new AdPoint_Error__c(
                            AdPoint_Id__c = lstOLi[i].AdPoint_Id__c,
                            Error_Message__c = adminErrorMessage + '\n' ,
                            External_link_to_object__c = '',
                        // Fix_Url__c = (err.getMessage().contains('Required fields are missing: [Quantity]')) ? URL.getSalesforceBaseUrl().toExternalForm() + '/' +'apex/Adpoint_Ads?adtype='+String.valueOf(lstOLi[i].Ad_Type__c)+'&oppid='+String.valueOf(lstOLi[i].OpportunityId)+'&orderid='+String.valueOf(lstOLi[i].AdPoint_Order_Id__c)+'&adid='+String.valueOf(lstOLi[i].Adpoint_Id__c)+'&adminfix=missingoli' : URL.getSalesforceBaseUrl().toExternalForm() + '/' + mapIdByOrderItem.get(lstOLi[i].AdPoint_Id__c),
                            Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' +'apex/Adpoint_Ads_2?adtype='+String.valueOf(lstOLi[i].Ad_Type__c)+'&oppid='+String.valueOf(lstOLi[i].OpportunityId)+'&orderid='+String.valueOf(lstOLi[i].AdPoint_Order_Id__c)+'&adid='+String.valueOf(lstOLi[i].Adpoint_Id__c)+'&adminfix=missingoli',
                            Object_Type__c = 'OpportunityLineItems',
                            Status__c = 'Reported',
                            Stack_Trace__c = 'Adpoint_Ads_trigger'
                    ));
                    adminErrorMessage = '';
                    setErrorOrderItem.add(lstOLi[i].AdPoint_Id__c);
                }
            }
        }
    }

    // List for new Adpoint order lines
    list<AdPoint_Order_Line__c> listAdpointOrderLine = new list<AdPoint_Order_Line__c>();
    listAdpointOrderLine.addAll(mapAds.values());
    // Upsert AdPoint_Order_Line__c (Books Oli) to database
    DBresults_Book = Database.upsert(listAdpointOrderLine, AdPoint_Order_Line__c.Fields.AdPoint_Id__c, false);

    // Loop which writes error to Canvas error
    for(integer i=0; i< DBresults_Book.size();i++){
        Database.UpsertResult ir = DBresults_Book[i];
        // Part for unsuccessful inserted record
        if(!ir.isSuccess()){
            for(Database.Error err : ir.getErrors()){
                if (mapErrors.get(listAdpointOrderLine[i].AdPoint_Id__c) != null){
                    adminErrorMessage = mapErrors.get(listAdpointOrderLine[i].AdPoint_Id__c).Error_Message__c + Label.AdPoint_Order_Line_Not_Upserted + ' ' + err.getMessage() + ' ->' +String.valueOf(listAdpointOrderLine[i]) ;
                }
                else{
                    adminErrorMessage = Label.AdPoint_Order_Line_Not_Upserted + ' ' + err.getMessage() + ' ->' +String.valueOf(listAdpointOrderLine[i]) ;
                }
            }
            // Add error message to errrors map
            if(adminErrorMessage != null){
                mapErrors.put(listAdpointOrderLine[i].AdPoint_Id__c,new AdPoint_Error__c(
                        AdPoint_Id__c = listAdpointOrderLine[i].AdPoint_Id__c,
                        Error_Message__c = adminErrorMessage + '\n',
                        External_link_to_object__c = '',
                    //Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + mapIdByOrderItem.get(listAdpointOrderLine[i].AdPoint_Id__c),
                        Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' +'apex/Adpoint_Ads_2?adtype='+String.valueOf(listAdpointOrderLine[i].Ad_Type__c)+'&oppid='+String.valueOf(listAdpointOrderLine[i].Opportunity__c)+'&orderid='+String.valueOf(listAdpointOrderLine[i].AdPoint_Order_Id__c)+'&adid='+String.valueOf(listAdpointOrderLine[i].Adpoint_Id__c)+'&adminfix=missingoli',
                        Object_Type__c = 'Adpoint Order Line',
                        Status__c = 'Reported',
                        Stack_Trace__c = 'Adpoint_Ads_trigger'
                ));
                adminErrorMessage = '';
                setErrorOrderItem.add(listAdpointOrderLine[i].AdPoint_Id__c);

            }
        }
    }
    if(!setErrorOrderItem.isEmpty()){
        // Add fix url link to error message
        for(OpportunityLineItem oppLineItem : [Select id,Adpoint_Id__c FROM OpportunityLineItem WHERE Adpoint_Id__c IN :setErrorMappingOrderItem ]){
            mapErrors.get(oppLineItem.AdPoint_Id__c).External_link_to_object__c = 'https://eu5.salesforce.com/'+ oppLineItem.id;
            mapErrors.get(oppLineItem.AdPoint_Id__c).Fix_Url__c = 'https://eu5.salesforce.com/'+ oppLineItem.id;
        }
        // Add fix url link to error message
        for(AdPoint_Order_Line__c adpOrderLine : [Select id,Adpoint_Id__c FROM AdPoint_Order_Line__c WHERE Adpoint_Id__c IN :setErrorMappingOrderItem ]){
            mapErrors.get(adpOrderLine.AdPoint_Id__c).External_link_to_object__c = 'https://eu5.salesforce.com/'+ adpOrderLine.id;
            mapErrors.get(adpOrderLine.AdPoint_Id__c).Fix_Url__c = 'https://eu5.salesforce.com/'+ adpOrderLine.id;
        }
        // Insert error message to DB
        insert mapErrors.values();

        // Obtain Id all error message, which incurred in booking
        for(AdPoint_Error__c adpError : [Select id,Adpoint_Id__c FROM AdPoint_Error__c WHERE (Adpoint_Id__c IN :setErrorMappingOrderItem) OR (Adpoint_Id__c IN :setErrorOrderItem) ]){
            mapErrorbyAdpointId.put(adpError.Adpoint_Id__c,adpError.id);
        }

        currentDate = System.now().addSeconds(-10);
        //Created relationsheep between Adpoist Stage Ad and Adpoint Error, and success booking.
        list<AdPoint_Stage_Ad__c> listAdPointStageAd = new list<AdPoint_Stage_Ad__c>();
        for(String objAdpoint :setErrorOrderItem){
            listAdPointStageAd.add(new AdPoint_Stage_Ad__c(id = mapAdpointStageIdbyOrderItem.get(objAdpoint),
                    Unsuccessfully_copied_data__c = TRUE,
                    Error_from_Adpoint__c = mapErrorbyAdpointId.get(objAdpoint)));
        }
        // Update Adpoint Stage Ad
        update listAdPointStageAd;

    }

    /* system.debug(logginglevel.error,'Errror messsage' + mapErrors );
     // Insert error message to database
     if (!mapErrors.isEmpty()){
         insert mapErrors.values();
     }*/

    /*
    //-----------------------------------------------------------------------------------------------------------//
        // Method for allocating Pricebook ID
        private void addPricebookEntryId(){
            // Map products with currency which were created/updated
            map<String,String> mapProductWithCurrency = new map<String,String>();
            // Id olis which were updates
            set<String> setUpdateOli = new Set<String>();
            // Map products which were created
            map<String,Product2> mapNewProducts = new map<String,Product2>();
            // Map price books which were checked for activate
            map<Id,PricebookEntry> mapPricebookEntry = new map<Id,PricebookEntry>();
            // Set product
            Set<String> SetProduct = new Set<String>();
            // Map for obtain objects
            map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
            // Map for save objects prefix and his name
            map<String,String>  apiNameObjectByPrefix = new map <String,String>();
            // Loop for obtain objects prefix and his name
            for(Schema.SObjectType objectInstance : gd.values()){
                if((objectInstance.getDescribe().getName() == 'OpportunityLineItem') ||
                    (objectInstance.getDescribe().getName() == 'Opportunity') ||
                    (objectInstance.getDescribe().getName() == 'Product2') ||
                    (objectInstance.getDescribe().getName() == 'PricebookEntry')){
                        // Add objects prefix and his name to map
                        apiNameObjectByPrefix .put(objectInstance.getDescribe().getKeyPrefix(),objectInstance.getDescribe().getName() );
                }
            }

            // Declare variables to ensure corect functionality
            confirmed = true;

            // Loop through Oli
            for (OpportunityLineItem tempOli :lstOli){
                if (tempOli.Status__c != 'Confirmed' ){
                    confirmed = false;
                    // Check if new AdPoint_Id__c contains in existing Opp.
                    if(!setExistAdpointAdId.contains(tempOli.AdPoint_Id__c)){
                        // Aded Id to mapProductSFDCIds
                        mapProductSFDCIds.put(tempOli.Adpoint_External_Product_ID__c, '');
                    }
                    else{
                        // for existing OLI
                        // When user changed external product in adpoint (sales package group), we need delete exist OLI and create new one, because salesforce does not allow change PricebookEntryId
                        if(mapExistOLIbyAdpointId.get(tempOli.AdPoint_Id__c).Adpoint_External_Product_ID__c != tempOli.Adpoint_External_Product_ID__c) {
                            lstOLIforDel.add(mapExistOLIbyAdpointId.get(tempOli.AdPoint_Id__c));
                            mapProductSFDCIds.put(tempOli.Adpoint_External_Product_ID__c, '');
                        }
                    }
                }
            }
            if (!confirmed){
                if(!mapProductSFDCIds.keySet().isEmpty()){
                    // Map products for new record
                    list<Product2> listIdProducts = new list<Product2>([SELECT Id FROM Product2 WHERE Adpoint_External_ID__c IN :mapProductSFDCIds.keySet()]);
                    // Map currency for new record
                    map<String, map<String, list<map<String,Id>>>> mapListMapPBEsByCurrencyByPlatform = new map<String, map<String, list<map<String,Id>>>>();
                    // Map currency by external id
                    map<String, list<map<String,Id>>> mapListPBEsByCurrencyByExternalId = new map<String, list<map<String,Id>>>();
                    // Map of active and inactive currency
                    map<Id,Boolean> mapIsActivePricebokEntry = new map<Id,Boolean>();
                    // Map existed pricebooks
                    map<String,Id> mapExistPricebokEntry = new map<String,Id>();
                    // Map existed currencys
                    map<String,String> mapExistCurrency = new map<String,String>();
                    // Set new products
                    set<String> setNewProduct = new set<string>();
                    // Set new pricebooks
                    set<String> setNewPricebooks = new set<string>();
                    map<String,PricebookEntry> mapNewPricebooks = new map<String,PricebookEntry>();
                    map<String,Boolean> mapActiveProduct = new map<String,Boolean>();
                    map<String,Product2> mapActivateProducts = new map<String,Product2>();
                    map<String,Id> mapActivateProductById = new map<String,Id>();
                    set<String> inactiveProduct = new Set<String>();
                    PricebookEntry listNewPricebookEntry;
                    string PricebookId = AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c;
                    // Loop for all Pricebook and their curency
                    for(PricebookEntry objPBE : Database.query('SELECT Id, Product2.Adpoint_External_ID__c, Product2.Platform__c'+currencyiFEnabled+', IsActive FROM PricebookEntry WHERE Product2Id IN :listIdProducts AND Pricebook2Id = : PricebookId')){
                        // Add active and inactive currency
                        mapIsActivePricebokEntry.put(objPBE.Id,objPBE.IsActive);
                        if(multiCurrencyEnabled){
                            // Add existed pricebooks
                            mapExistPricebokEntry.put(objPBE.Product2.Adpoint_External_ID__c +'-'+ objPBE.get('CurrencyIsoCode'),objPBE.Id);
                        }
                        else{
                            mapExistPricebokEntry.put(objPBE.Product2.Adpoint_External_ID__c +'-'+ defaultCurrencyIso,objPBE.Id);
                        }
                        if(multiCurrencyEnabled){
                            // Add existed currency
                            mapExistCurrency.put(objPBE.Product2.Adpoint_External_ID__c +'-'+ objPBE.get('CurrencyIsoCode'), (String)objPBE.get('CurrencyIsoCode'));
                        }
                        else{
                            // Add existed currency
                            mapExistCurrency.put(objPBE.Product2.Adpoint_External_ID__c +'-'+ defaultCurrencyIso,defaultCurrencyIso);
                        }
                        map<String, list<map<String,Id>>> mapListPBEsByCurrency = new map<String, list<map<String,Id>>>();
                        if(objPBE.Product2.Platform__c == 'Print') {
                            objPBE.Product2.Platform__c = 'Display';
                        }
                        // Map Pricebook by Currency by Platform
                        if(mapListMapPBEsByCurrencyByPlatform.get(objPBE.Product2.Platform__c) == null) {
                            mapListMapPBEsByCurrencyByPlatform.put(objPBE.Product2.Platform__c, new map<String, list<map<String,Id>>>());
                        }
                        // Map Pricebook by Currency by External Id
                        mapListPBEsByCurrencyByExternalId = mapListMapPBEsByCurrencyByPlatform.get(objPBE.Product2.Platform__c);
                        // List Pricebook by Currency
                        list<map<String,Id>> listMapPbeByCurrency = mapListPBEsByCurrencyByExternalId.get(objPBE.Product2.Adpoint_External_ID__c) ;
                        if(listMapPbeByCurrency == null){
                            listMapPbeByCurrency = new list<map<String,Id>>();
                        }
                        // Map currency on Pricebook Entry
                        map<String,Id> mapPbeByCurrency = new map<String,Id>();
                        if(multiCurrencyEnabled){
                            mapPbeByCurrency.put((String)objPBE.get('CurrencyIsoCode'),objPBE.Id);
                        }
                        else{
                            mapPbeByCurrency.put(defaultCurrencyIso,objPBE.Id);
                        }
                        listMapPbeByCurrency.add(mapPbeByCurrency);
                        mapListPBEsByCurrencyByExternalId.put(objPBE.Product2.Adpoint_External_ID__c, listMapPbeByCurrency);

                    }
                    system.debug(logginglevel.error,'lstOli' + lstOli);
                    system.debug(logginglevel.error,'mapOpportunityById' + mapOpportunityById);
                    for(OpportunityLineItem objOLI : lstOli){
                        system.debug(logginglevel.error,'objOLI.OpportunityId1' + objOLI.OpportunityId);
                        // Add ProcebookEntryId to current Oli
                        if(mapExistOLIbyAdpointId.get(objOLI.AdPoint_Id__c) == null || (mapExistOLIbyAdpointId.get(objOLI.AdPoint_Id__c).PricebookEntryId != null && mapExistOLIbyAdpointId.get(objOLI.AdPoint_Id__c).Adpoint_External_Product_ID__c != objOLI.Adpoint_External_Product_ID__c)) {
                            if(mapListMapPBEsByCurrencyByPlatform.get(objOLI.Ad_Type__c) != null && mapListMapPBEsByCurrencyByPlatform.get(objOLI.Ad_Type__c).get(objOLI.Adpoint_External_Product_ID__c) != null) {
                                // List currency on Pricebooks
                                list<map<String,Id>> listMapPbesByCurr = mapListMapPBEsByCurrencyByPlatform.get(objOLI.Ad_Type__c).get(objOLI.Adpoint_External_Product_ID__c);
                                // Loop for adding ProcebookEntryId
                                for(map<String,Id> mapPbesByCurr : listMapPbesByCurr){
                                    for(String curr : mapPbesByCurr.keySet()){ //mapPbesByCurr.keySet() - contains only one member

                                        boolean isSameCurr = false;
                                         if(multiCurrencyEnabled){
                                            isSameCurr = curr == mapOpportunityById.get(objOLI.OpportunityId).get('CurrencyIsoCode') && objOLI.PricebookEntryId == null;
                                         }else{
                                            isSameCurr = curr == defaultCurrencyIso && objOLI.PricebookEntryId == null;
                                         }
                                            if(isSameCurr){
                                                // Add ProcebookEntryId to current Oli
                                                objOLI.PricebookEntryId = mapPbesByCurr.get(curr);
                                                // Condition if current currency is exist but inactive will be activated
                                                if(!mapIsActivePricebokEntry.get(mapPbesByCurr.get(curr))){
                                                    // Add pricebooks which will be activated
                                                    mapPricebookEntry.put (mapPbesByCurr.get(curr),new PricebookEntry(Id = mapPbesByCurr.get(curr),
                                                                                                                      IsActive = true));
                                                    SetProduct.add(objOLI.Adpoint_External_Product_ID__c);

                                                    if(adminErrorMessage == null) {
                                                        adminErrorMessage = '';
                                                    }
                                                    if(adminErrorMessage != null){
                                                        mapErrors.put(objOLI.AdPoint_Id__c,new AdPoint_Error__c(
                                                        AdPoint_Id__c = objOLI.AdPoint_Id__c,
                                                        Error_Message__c = Label.Pricebooks_With_id + ' ' +  mapPbesByCurr.get(curr) + ' ' + Label.Were_Activated + '\n',
                                                        External_link_to_object__c = '',
                                                        Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + mapPbesByCurr.get(curr),
                                                        Object_Type__c =  apiNameObjectByPrefix.get((String.valueOf(mapPbesByCurr.get(curr)).subString(0,3))),
                                                        Status__c = 'Reported',
                                                        Stack_Trace__c = 'Adpoint_Ads_trigger'
                                                        ));
                                                        setErrorOrderItem.add(objOLI.AdPoint_Id__c);
                                                    }
                                                }
                                        }
                                        // If currency on pricebooks and currency on opportunity not same
                                        else{
                                            if(multiCurrencyEnabled){
                                                // Add product with current currency
                                                mapProductWithCurrency.put(objOLI.Adpoint_External_Product_ID__c +'-'+ mapOpportunityById.get(objOLI.OpportunityId).get('CurrencyIsoCode'),String.valueOf(mapOpportunityById.get(objOLI.OpportunityId).get('CurrencyIsoCode')));
                                            }
                                            else{
                                                mapProductWithCurrency.put(objOLI.Adpoint_External_Product_ID__c +'-'+ defaultCurrencyIso,defaultCurrencyIso);
                                            }
                                            // Add oli which will be updated
                                            setUpdateOli.add(objOLI.AdPoint_Id__c);
                                            // Add current products
                                            SetProduct.add(objOLI.Adpoint_External_Product_ID__c);
                                        }
                                    }
                                    // If already exists PricebookEntryId in Oli then  skip
                                    if(objOLI.PricebookEntryId != null){
                                        break;
                                    }
                                }
                            }
                            // If desired product is not in database
                            else{
                                Product2 NewProduct;
                                // Add new product
                                system.debug(logginglevel.error,'mapOpportunityById 2' + mapOpportunityById);
                                system.debug(logginglevel.error,'objOLI.OpportunityId' + objOLI.OpportunityId);
                                NewProduct = new Product2(
                                    Adpoint_External_ID__c = objOLI.Adpoint_External_Product_ID__c,
                                    Name = mapEdition_c.get(objOLI.AdPoint_Id__c).Edition__c,
                                    Platform__c = mapEdition_c.get(objOLI.AdPoint_Id__c).AdPattern__c,
                                    IsActive = True
                                    );
                                    if(multiCurrencyEnabled){
                                        //NewProduct.CurrencyIsoCode = String.valueOf(mapOpportunityById.get(objOLI.OpportunityId).get('CurrencyIsoCode'));
                                        NewProduct.put('CurrencyIsoCode', String.valueOf(mapOpportunityById.get(objOLI.OpportunityId).get('CurrencyIsoCode')));
                                    }
                                    // Map new products
                                    mapNewProducts.put(objOLI.Adpoint_External_Product_ID__c,NewProduct);
                                    // Add new products
                                    SetProduct.add(objOLI.Adpoint_External_Product_ID__c);
                                    if(multiCurrencyEnabled){
                                        // Add products with current currency
                                        mapProductWithCurrency.put(objOLI.Adpoint_External_Product_ID__c +'-'+ mapOpportunityById.get(objOLI.OpportunityId).get('CurrencyIsoCode'),String.valueOf(mapOpportunityById.get(objOLI.OpportunityId).get('CurrencyIsoCode')));
                                    }
                                    else{
                                        mapProductWithCurrency.put(objOLI.Adpoint_External_Product_ID__c +'-'+ defaultCurrencyIso,defaultCurrencyIso);
                                    }
                                    //Add oli which will be updated
                                    setUpdateOli.add(objOLI.AdPoint_Id__c);
                            }
                        }
                    } // END OpportunityLineItem objOLI : lstOli
                    if (!mapProductWithCurrency.isEmpty()){
                        if (!mapNewProducts.isEmpty()){
                            // Set exist products
                            set<String> SetExistProd = new Set <String>();
                            // Loop for obtaining all products
                            for (Product2 allProducts : [Select Adpoint_External_Id__c,IsActive From Product2 ]){
                                setExistProd.add(allProducts.Adpoint_External_Id__c);
                            }
                            // Loop for deletion of existing products
                            for (String keySetNewProduct : mapNewProducts.keySet()){
                                if(SetExistProd.contains(keySetNewProduct)){
                                    mapNewProducts.remove(keySetNewProduct);
                                }
                            }
                            // Insert new Product
                            for (String newProduct : mapNewProducts.keySet()){
                                setNewProduct.add(newProduct);
                            }
                        insert mapNewProducts.values();
                        }

                        if (!mapProductWithCurrency.isEmpty()){
                            // Set existing pricebooks
                            set<String> SetExistPricebook = new Set <String>();
                            // Loop for obtaining all pricebooks
                            for (PricebookEntry allPricebookId : [Select Id From PricebookEntry]){
                                SetExistPricebook.add(allPricebookId.Id);
                            }
                            // Loop for adding new pricebooks
                            for(Product2 prod : [Select Id, Adpoint_External_Id__c From Product2 Where Adpoint_External_Id__c IN : SetProduct]){
                                for (String CurentCurrency : mapProductWithCurrency.keySet()){
                                    // Conidtions for existed pricebooks in database
                                    if(!SetExistPricebook.contains(mapExistPricebokEntry.get(prod.Adpoint_External_ID__c +'-'+mapProductWithCurrency.get(CurentCurrency)))){
                                        listNewPricebookEntry = new PricebookEntry(
                                            Product2Id = prod.Id,
                                            Pricebook2Id = AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c,
                                            IsActive = true,
                                            UnitPrice = 1
                                            );
                                            if(multiCurrencyEnabled){
                                                //listNewPricebookEntry.CurrencyIsoCode = mapProductWithCurrency.get(CurentCurrency);
                                                listNewPricebookEntry.put('CurrencyIsoCode',mapProductWithCurrency.get(CurentCurrency));
                                            }
                                        setNewPricebooks.add(prod.Adpoint_External_Id__c + '-' + mapProductWithCurrency.get(CurentCurrency));
                                        mapNewPricebooks.put(prod.Id + '-' + mapProductWithCurrency.get(CurentCurrency),listNewPricebookEntry);
                                    }
                                    // If existing pricebooks in database but dont have same currency
                                    else{
                                        if ((mapExistCurrency.get(prod.Adpoint_External_ID__c +'-'+ mapProductWithCurrency.get(CurentCurrency)) != mapProductWithCurrency.get(prod.Adpoint_External_ID__c +'-'+ mapProductWithCurrency.get(CurentCurrency))) ){
                                            listNewPricebookEntry = new PricebookEntry(
                                                Product2Id = prod.Id,
                                                Pricebook2Id = AdPoint_Configuration__c.GetOrgDefaults().PricebookId__c,
                                                IsActive = true,
                                                UnitPrice = 1
                                            );
                                            if(multiCurrencyEnabled){
                                                //listNewPricebookEntry.CurrencyIsoCode = mapProductWithCurrency.get(CurentCurrency);
                                                listNewPricebookEntry.put('CurrencyIsoCode',mapProductWithCurrency.get(CurentCurrency));
                                            }
                                            setNewPricebooks.add(prod.Adpoint_External_Id__c + '-' + mapProductWithCurrency.get(CurentCurrency));
                                            mapNewPricebooks.put(prod.Id + '-' + mapProductWithCurrency.get(CurentCurrency),listNewPricebookEntry);
                                        }
                                    }
                                }
                            }
                            system.debug(LoggingLevel.ERROR, mapNewPricebooks);
                            system.debug(LoggingLevel.ERROR, mapExistPricebokEntry);

                            System.debug('Final number of script statements used so far : ' +  Limits.getDmlStatements());
                            System.debug('Final heap size: ' +  Limits.getHeapSize());

                            // Upsert new pricebooks
                            if (mapNewPricebooks != null && !mapNewPricebooks.isEmpty()){
                            System.debug('Final mapNewPricebooks: ' +  mapNewPricebooks);
                                upsert mapNewPricebooks.values();
                            }
                        }
                        // List of all prices by product
                        list<Product2> listProducts = [Select Id From Product2 WHERE (Adpoint_External_Id__c IN :SetProduct)];
                        set<Id> setProductIds = new set<id>();
                        for(Product2 product : listProducts){
                            setProductIds.add(product.id);
                        }
                        list <sObject> listSelect = new list<sObject> (Database.query('Select Id' + currencyiFEnabled +',IsActive,Product2.Adpoint_External_Id__c,Product2.Id from PricebookEntry' +
                                                                                      ' where Product2Id IN :setProductIds '));
                            System.debug('Final ------------- lstOli size : ' +  listSelect.size());
                            for(integer i=0; i< listSelect.size();i++){

                            System.debug('Final number of script statements used so far : ' +  Limits.getDmlStatements());
                            System.debug('Final heap size: ' +  Limits.getHeapSize());

                                Boolean ifCurrencyIsSame = false;
                                if(multiCurrencyEnabled){
                                    ifCurrencyIsSame = listSelect[i].get('CurrencyIsoCode') == mapProductWithCurrency.get(listSelect[i].getSobject('Product2').get('Adpoint_External_Id__c') +'-'+ listSelect[i].get('CurrencyIsoCode') );
                                }
                                else{
                                    ifCurrencyIsSame = defaultCurrencyIso == mapProductWithCurrency.get(listSelect[i].getSobject('Product2').get('Adpoint_External_Id__c') +'-'+ defaultCurrencyIso );
                                }
                                // Add pricebooks id to OLi
                                if(ifCurrencyIsSame){

                            System.debug('Final ------------- lstOli size : ' +  lstOli.size());

                                    for(OpportunityLineItem objOLI : lstOli){
                                        if(setUpdateOli.contains(objOLI.AdPoint_Id__c)){
                                            objOLI.PricebookEntryId = listSelect[i].Id;
                                        }

                            System.debug('Final objOLI.Adpoint_External_Product_ID__c: ' +  objOLI.Adpoint_External_Product_ID__c);
                            System.debug('Final heap size: ' +  Limits.getHeapSize());

                                        // Message about this that was adding product
                                        if(setNewProduct.contains(objOLI.Adpoint_External_Product_ID__c)){
                                            if(adminErrorMessage == null) {
                                                adminErrorMessage = '';
                                            }
                                            if(mapErrors.get(objOLI.AdPoint_Id__c) != null){
                                                adminErrorMessage += mapErrors.get(objOLI.AdPoint_Id__c).Error_Message__c + Label.Product_With_Id + ' ' + listSelect[i].getSobject('Product2').get('Id') + ' ' + Label.Was_Created + ' \n';
                                            }
                                            else{
                                                adminErrorMessage += Label.Product_With_Id + ' ' + listSelect[i].getSobject('Product2').get('Id') + ' ' + Label.Was_Created + ' \n';
                                            }
                                        }

                            System.debug('Final heap size: ' +  Limits.getHeapSize());

                                        // Message about this that was adding pricebok
                                        boolean newPricebook = false;
                                        if(multiCurrencyEnabled){
                                            newPricebook = setNewPricebooks.contains(objOLI.Adpoint_External_Product_ID__c + '-' + listSelect[i].get('CurrencyIsoCode'));
                                        }
                                        else{
                                            newPricebook = setNewPricebooks.contains(objOLI.Adpoint_External_Product_ID__c + '-' + defaultCurrencyIso);
                                        }
                                        if(newPricebook){
                                            if(adminErrorMessage == null) {
                                                adminErrorMessage = '';
                                            }
                            System.debug('Final add objOLI.AdPoint_Id__c: ' +  objOLI.AdPoint_Id__c);
                                            if(mapErrors.get(objOLI.AdPoint_Id__c) != null){
                            System.debug('Final add adminErrorMessage: ' +  mapErrors.get(objOLI.AdPoint_Id__c).Error_Message__c);
                                                //adminErrorMessage += mapErrors.get(objOLI.AdPoint_Id__c).Error_Message__c + Label.Pricebooks_With_id + ' ' + listSelect[i].Id + ' ' + Label.Was_Created + ' \n';
                                            }
                                            else
                                            {
                                                adminErrorMessage += Label.Pricebooks_With_id + ' ' + listSelect[i].Id + ' ' + Label.Was_Created + ' \n';
                                            }
                                        }
                                        // Adding message to map
                                        boolean ifWasSomethinkCreated = false;
                                        if(multiCurrencyEnabled){
                                            ifWasSomethinkCreated = adminErrorMessage != null && (setNewProduct.contains(objOLI.Adpoint_External_Product_ID__c)) || (setNewPricebooks.contains(objOLI.Adpoint_External_Product_ID__c + '-' + listSelect[i].get('CurrencyIsoCode')));
                                        }
                                        else{
                                            ifWasSomethinkCreated = adminErrorMessage != null && (setNewProduct.contains(objOLI.Adpoint_External_Product_ID__c)) || (setNewPricebooks.contains(objOLI.Adpoint_External_Product_ID__c + '-' + defaultCurrencyIso));
                                        }

                            System.debug('Final adminErrorMessage: ' +  adminErrorMessage);
                            System.debug('Final heap size: ' +  Limits.getHeapSize());

                                        if(ifWasSomethinkCreated){
                                            mapErrors.put(objOLI.AdPoint_Id__c,new AdPoint_Error__c(
                                                    AdPoint_Id__c = objOLI.AdPoint_Id__c,
                                                    Error_Message__c = Label.Absence_Pricebook + '\n' + adminErrorMessage,
                                                    External_link_to_object__c = '',
                                                    Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + listSelect[i].Id,
                                                    Object_Type__c = apiNameObjectByPrefix.get((String.valueof(listSelect[i].Id)).subString(0,3)),
                                                    Status__c = 'Reported',
                                                    Stack_Trace__c = 'Adpoint_Ads_trigger'
                                                    ));
                                                    setErrorOrderItem.add(objOLI.AdPoint_Id__c);
                                        }
                                    }
                                }
                            }
                    }
                    // Update existing pricebooks
                    if (!mapPricebookEntry.isEmpty()){
                        update mapPricebookEntry.values();
                    }
                    for(Product2 activeProduct : [Select Id,Adpoint_External_ID__c from Product2 WHERE Adpoint_External_ID__c IN : SetProduct AND IsActive = False]){
                    inactiveProduct.add(activeProduct.Adpoint_External_ID__c);
                    Product2 activateProduct;
                    activateProduct = new Product2(
                        Id = activeProduct.Id,
                        IsActive = True
                        );
                        // Map new products
                        mapActivateProductById.put(activeProduct.Adpoint_External_ID__c,activeProduct.Id);
                        mapActivateProducts.put(activeProduct.Adpoint_External_ID__c,activateProduct);
                    }
                    upsert mapActivateProducts.values();
                    // Loop for user message about activated Products
                    for(OpportunityLineItem objOLI : lstOli){
                        if(adminErrorMessage == null) {
                            adminErrorMessage = '';
                        }
                        // Add message about activated Products
                        if(inactiveProduct.contains(objOli.Adpoint_External_Product_ID__c)){
                            if(mapErrors.get(objOLI.AdPoint_Id__c) != null){
                                adminErrorMessage += mapErrors.get(objOLI.AdPoint_Id__c).Error_Message__c + Label.Product_With_Id +' '+ mapActivateProductById.get(objOli.Adpoint_External_Product_ID__c) +' '+ Label.Was_Activated + '\n';
                            }
                            else{
                                adminErrorMessage += Label.Product_With_Id +' ' + mapActivateProductById.get(objOli.Adpoint_External_Product_ID__c) +' ' + Label.Was_Activated + '\n';
                            }
                            // Add message about activated Products
                            if(adminErrorMessage != null){
                                mapErrors.put(objOLI.AdPoint_Id__c,new AdPoint_Error__c(
                                AdPoint_Id__c = objOLI.AdPoint_Id__c,
                                Error_Message__c = Label.Absence_Product + '\n' + adminErrorMessage,
                                External_link_to_object__c = '',
                                Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + mapActivateProductById.get(objOli.Adpoint_External_Product_ID__c),
                                Object_Type__c = apiNameObjectByPrefix.get((String.valueOf(mapActivateProductById.get(objOli.Adpoint_External_Product_ID__c)).subString(0,3))),
                                Status__c = 'Reported',
                                Stack_Trace__c = 'Adpoint_Ads_trigger'
                                ));
                                adminErrorMessage = '';
                                setErrorOrderItem.add(objOLI.AdPoint_Id__c);
                            }
                        }
                    }
                } //END !mapProductSFDCIds.keySet().isEmpty())
            }

                // Delete existing Oli
                if(!lstOLIforDel.isEmpty()) {
                    DBDelresults = Database.Delete(lstOLIforDel, true);
                    for(integer i=0; i< DBDelresults.size();i++){
                        Database.DeleteResult ir = DBDelresults[i];
                        // Part for unsuccessful inserted record
                        if(!ir.isSuccess()){
                            for(Database.Error err : ir.getErrors()){
                                 if (mapErrors.get(lstOLIforDel[i].AdPoint_Id__c) != null){
                                    adminErrorMessage = mapErrors.get(lstOLIforDel[i].AdPoint_Id__c).Error_Message__c +'->' + Label.Not_Successful_Delete  + ' '+ err.getMessage() + ' ->' +String.valueOf(lstOLIforDel[i]) + '\n';
                                }
                                else{
                                    adminErrorMessage = '->' + Label.Not_Successful_Delete + ' ' + err.getMessage() + ' ->' +String.valueOf(lstOLIforDel[i]) + '\n';
                                }
                            }
                            // Add error message to errrors map
                            if(adminErrorMessage != null){
                                mapErrors.put(lstOLIforDel[i].AdPoint_Id__c,new AdPoint_Error__c(
                                AdPoint_Id__c = lstOLIforDel[i].AdPoint_Id__c,
                                Error_Message__c = Label.Error_Occurred_Of_Product + '' + adminErrorMessage,
                                External_link_to_object__c = '',
                                Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + lstOLIforDel[i].OpportunityId,
                                Object_Type__c = apiNameObjectByPrefix.get((String.valueOf(lstOLIforDel[i].OpportunityId)).subString(0,3)),
                                Status__c = 'Reported',
                                Stack_Trace__c = 'Adpoint_Ads_trigger'
                                ));
                                adminErrorMessage = '';
                                setErrorOrderItem.add(lstOLIforDel[i].AdPoint_Id__c);
                            }

                        }
                    }
                }
        } //addPricebookEntryId
        */
}