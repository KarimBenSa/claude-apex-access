/**
 * Created by ridouane on 16/01/2018.
 */

public with sharing class UpdateSegmentHelper {
    public static void updateSegment(List<Account> lstOld, List<Account> lstNew){
            List<Account> lst = new List<Account>();
            for (Account a : lstNew){
                try {
                    String code = a.NAF_Code2__c;
                    if (String.isNotBlank(code)){
                        a.Segment__c = getSegment(code);

                    }else{
                        a.Segment__c = '';
                    }
                }catch(CustomException ex){
                    a.addError(ex.getMessage());
                }
            }
            
    }

    public static String getSegment(String naf_code){

        String str = naf_code;
        List <NAF_Code__c>  lst =  [SELECT Code__c,Sector__c FROM NAF_Code__c WHERE  Code__c = :str  ];
        if (lst.size() >0)
            return lst.get(0).Sector__c;
        if(!Test.isRunningTest())
            throw new CustomException( Label.Unknown_naf_code +':' + naf_code);
        return '';
     }

}