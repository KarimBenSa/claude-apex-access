/**
 * This class contains code coverage for Adpoint_Util.cls
 
 */
@isTest
private class Adpoint_Util_Test {

    static testMethod void myUnitTest() {
    	
    	//System.Test.StartTest();
        Adpoint_Util.isMultiCurrencyOrganization();
        Adpoint_Util.getCorporateCurrency();
        Adpoint_Util.isMultiCurrencyOrganizationSetToTrue();
        Adpoint_Util.getValueFromISOCodes();
        
        //JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
        //genNewAdsFromAp.writeStartObject(); 
        //genNewAdsFromAp.writeNullField('ClassifiedCategoryName');
        //genNewAdsFromAp.writeEndObject();        
    }
}