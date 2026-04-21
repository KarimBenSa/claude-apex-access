/*
 * Class to hold methods for back compatibility between Lagacy Sync and ManagedPackage Sync versions
 * */
public class AdPoint_LegacyCompatibilityUtils {

    public class ApplicationException extends Exception{}

    /**
     * Method to convert new ManagedPackage Booking payload format to Lagacy Booking format
     * @param      JsonData
     * @return     converted JsonData
    */
    public static String ConvertJsonDataToLegacyFormat(String JsonData) {
        JsonData = JsonData.replaceAll('AdPointLpSync__', '');
        JsonData = JsonData.replaceAll('__c', '');
        return JsonData;
    }

    /**
     * Method to convert .NET DataContractJsonSerializer string formatted as "/Date(1601589600000+0200)/"
     * @param      UnixDateTime    String with specified Date format
     * @return     DateTime value for param string
    */
    public static DateTime ConvertJsonDateTime(String UnixDateTime) {
        Long sign;
        String signChar;

        system.debug('Converting this string to DateTime: ' + UnixDateTime);

        if (UnixDateTime.contains('+')) {
            sign = 1;
            signChar = '+';
        } else if (UnixDateTime.contains('-')) {
            sign = -1;
            signChar = '-';
        } else {
            throw new ApplicationException('JSON parsing error: Unexpected DateTime format in "' + UnixDateTime + '"!');
        }

        // 1. parse Unix timestamp - miliseconds count from epoch

        Long unixTimestamp = Long.valueOf(UnixDateTime.substringBetween('/Date(', signChar));
        system.debug(unixTimestamp);
        // 2. parse timezone posfix
        system.debug(signChar);
        String timezonePosfix = UnixDateTime.substringBetween(signChar, ')/');
        system.debug(timezonePosfix);
        Long timezoneHours = Long.valueOf(timezonePosfix.substring(0, 2)) * 3600000L * sign;
        Long timezoneMinutes = Long.valueOf(timezonePosfix.substring(2, 4)) * 60000L * sign;

        return Datetime.newInstance(unixTimestamp + timezoneHours + timezoneMinutes);
    }

    /**
     * Method to generate StageAd object from given parsed JSON map giving FieldName-FieldValue data
     * @param      jsonMap
     * @return     Generated StageAd record
    */
    public static AdPoint_Stage_Ad__c GenerateStageAdFromJson(map<String, Object> jsonMap,
                                                              String adminfix,
                                                              String apOrderId,
                                                              Long neworderid,
                                                              String NameOrder,
                                                              String RefNumOrder,
                                                              String oppid,
                                                              String accid,
                                                              String usedCurrency
                                                              ) {
        AdPoint_Stage_Ad__c tmpStageAd;
        String adTypeTemp;

        //adTypeTemp = Adpoint_Canvas_Helper.getPatterName(Integer.valueOf(jsonMap.get('adpattern')));
        adTypeTemp = String.valueOf(jsonMap.get('adpattern'));
        system.debug(loggingLevel.ERROR,jsonMap.get('adtype')); //AS-added-debug
        system.debug(loggingLevel.ERROR,jsonMap); //AS-added-debug
        // Created new record
        
        tmpStageAd = new AdPoint_Stage_Ad__c(
                AdPattern__c = adTypeTemp,
                AdSize__c = String.valueOf(jsonMap.get('adsize')),
                AdStatus__c = (adminfix == 'missingoli' && String.valueOf(jsonMap.get('adstatus')) != 'In Draft') ? 'Confirmed' : String.valueOf(jsonMap.get('adstatus')),
                AdType__c = adTypeTemp,//(jsonMap.get('adtype') != null) ? String.valueOf(jsonMap.get('adtype')) : '3rd Party Display Advtg (Int)', //ToDo Default settings
                Edition__c = (jsonMap.get('edition')!= null) ? String.valueOf(jsonMap.get('edition')) : 'Media',  //ToDo Default settings
                EditionID__c = (jsonMap.get('editionid') != null) ? String.valueOf(jsonMap.get('editionid')) : '2', //ToDo Default settings
                EndDate__c = (jsonMap.get('enddate') != null) ? Date.valueOf(ConvertJsonDateTime(String.valueOf(jsonMap.get('enddate')))) : null,
                GrossPrice__c = ((Decimal)Double.valueOf(jsonMap.get('grossprice'))).setScale(2, RoundingMode.HALF_UP),
                IssueName__c = String.valueOf(jsonMap.get('issuename')),
                MaterialName__c = (jsonMap.get('materialname') != null) ? String.valueOf(jsonMap.get('materialname')): null,
                MaterialID__c = (jsonMap.get('materialid') != null) ? String.valueOf(jsonMap.get('materialid')): null,
                NetPrice__c = ((Decimal)Double.valueOf(jsonMap.get('netprice'))).setScale(2, RoundingMode.HALF_UP),
                OrderID__c = (apOrderId == null) ? neworderid : Long.valueOf(apOrderId), //apOrderId
                OrderItemID__c = String.valueOf(jsonMap.get('orderitemid')),
                PublDate__c = (jsonMap.get('publdate') != null) ? ConvertJsonDateTime(String.valueOf(jsonMap.get('publdate'))) : null,
                QuantityOrdered__c = (jsonMap.get('quantityordered') != null) ? Integer.valueOf(jsonMap.get('quantityordered')) : null, //ToDo Default settings
                Section__c = String.valueOf(jsonMap.get('section')),
                InvoiceableNetPrice__c  = (jsonMap.get('invoiceablenetprice') != null) ? Integer.valueOf(jsonMap.get('invoiceablenetprice')) : null,
                Name__c = (NameOrder == null) ? String.valueOf(jsonMap.get('adname')) : NameOrder ,
                RefNum__c = RefNumOrder,
                OppId__c = oppid,
                Opportunity__c = oppid,
                AccId__c = accid,
                OrderIdHeader__c = apOrderId,
                currency__c = usedCurrency
        );
        if(adTypeTemp == 'Digital') {
            tmpStageAd.StartDate__c = (jsonMap.get('startdate') != null) ? Date.valueOf(ConvertJsonDateTime(String.valueOf(jsonMap.get('startdate')))) : null;
        } else if(adTypeTemp == 'Display' || adTypeTemp == 'Classified'){
            tmpStageAd.StartDate__c = (jsonMap.get('publdate') != null) ? Date.valueOf(ConvertJsonDateTime(String.valueOf(jsonMap.get('publdate')))) : null;
        } else if(adTypeTemp == 'Insert'){
            tmpStageAd.StartDate__c = (jsonMap.get('publdate') != null) ? Date.valueOf(ConvertJsonDateTime(String.valueOf(jsonMap.get('publdate')))) : null;
        }

        return tmpStageAd;
    }

}