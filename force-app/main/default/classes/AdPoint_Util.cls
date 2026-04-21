public with sharing class AdPoint_Util {
		
		static String corporateCurrency;
		static String resultValueSupportedISOcode;
		static list <sObject> valuesSupportedISOCode;
		private static Boolean multiCurrencyOrganization;
		private static Boolean multiOrganization;

  /**
    * Inner exception to use for internal purposes
    */
  public class AdPointException extends Exception {}
    
    /**
    * Method returns true if the org is setup for Multicurrency.
    */
    public static Boolean isMultiCurrencyOrganization(){
        return multiCurrencyOrganization;
    }
    
    /**
    * Method returns true if the org is setup for Multicurrency.
    */ 
    public static Boolean isMultiCurrencyOrganizationSetToTrue(){   
     
      multiOrganization = UserInfo.isMultiCurrencyOrganization();
        
      return multiOrganization;  
    }
    /**
    * Method returns the current default corporate currency. 
    */ 
    public static String getCorporateCurrency(){   
        if(multiCurrencyOrganization == null ) {
            multiCurrencyOrganization = UserInfo.isMultiCurrencyOrganization();
                if (isMultiCurrencyOrganization()) {
                    corporateCurrency = UserInfo.getDefaultCurrency(); // Method UserInfo.getDefaultCurrency() returns current Corporate Currency from org
                
                    System.System.debug('Default Corporate Currency: ' + corporateCurrency);
                }
        } 
      return corporateCurrency;  
    }
    /**
    * Method returns first ISO code of currency which is not ISO code for default corporate currency.
    */ 
    public static String getValueFromISOCodes(){
    	
    	String defaultCorpCurrency = getCorporateCurrency(); // Returns default corporate currency
    	System.System.debug('Default Corporate Currency:' + defaultCorpCurrency); 
    	
    	 if(Schema.getGlobalDescribe().get('CurrencyType')!=null){             
          
          // Select all ISO Codes except ISO Code of default corporate currency
          String supportedISOCodesToSelect = 'SELECT ISOCode FROM CurrencyType WHERE IsActive = TRUE AND IsCorporate = false '; 
          valuesSupportedISOCode = Database.query(supportedISOCodesToSelect);
          
          resultValueSupportedISOcode = string.valueOf(valuesSupportedISOCode[0].get('ISOCode')); 
          
          System.System.debug('resultValueSupportedISOcode :' + resultValueSupportedISOcode); 
          
        }
       return resultValueSupportedISOcode;  
    }

  /**
    * Create map to translate salesforce object names to adpoint object names.
    */ 
  public static final Map<String, String> MAP_ADP_OBJ_BY_SFDC_OBJ = new Map<String,  String>{
      'Account'  => 'Customer',
      'Contact'  => 'Contact',
      'Opportunity'  => 'Forecast',
      AdPoint_ServiceHelper.AddressObjectName  => 'Address'
  };

  /**
    * Create map to translate adpoint object names to salesforce object names.
    */ 
  public static final Map<String, String> MAP_SFDC_OBJ_BY_ADP_OBJ = getMapSFDCByStageObject();
  static Map<String, String> getMapSFDCByStageObject() {
    Map<String, String> retMap = new Map<String, String>();
    for (String key : MAP_ADP_OBJ_BY_SFDC_OBJ.keySet()) {
      retMap.put(MAP_ADP_OBJ_BY_SFDC_OBJ.get(key), key);
    }
    return retMap;
  }
  
  /**
  * Method to get Recordtype ID by name - if recordtype does not exist it will throw exception.
  */
  public static Id getRecordTypID(SObjectType aObjectType, String aRecordTypeName) {
    RecordTypeInfo myRecordTypeInfo = aObjectType.getDescribe().getRecordTypeInfosByName().get(aRecordTypeName);
    
    if (myRecordTypeInfo == null) {
      throw new AdPointException('RecordType with name "' + aRecordTypeName +'" does not exists in current Salesforce envinroment!');
    }
    
    return myRecordTypeInfo.getRecordTypeId();
  }
  
  /**
   * Method returns organisation name.
   */ 
  public static String getOrgName(){
     return UserInfo.getOrganizationName();  
  }   
}