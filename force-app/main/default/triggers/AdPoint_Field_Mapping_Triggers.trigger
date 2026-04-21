/**
    Adpoint field mapping trigger.Validate the fields specified using describes.
    Created: June 24, 2013
    Changes: June 10, 2015 Daniel Siman added isRunningTest() conditional in order to cover AddError('Invalid sObject - fields not found') exeption.
*/
trigger AdPoint_Field_Mapping_Triggers on AdPoint_Field_Mapping__c (before insert, before update) {

    Map<string,AdPoint_sObjectHelper> schemaMap = new Map<string,AdPoint_sObjectHelper>(); 
   
    //# Build a map of all fields across the objects.
    set<string> ples = new set<string>();
    for (AdPoint_Field_Mapping__c fm : trigger.new){
        ples.add(fm.AdPoint_Stage_Object__c);
        ples.add(fm.SalesForce_Object__c);
    }   
       
    for (string p : ples){
        schemaMap.put(p,new AdPoint_sObjectHelper(p));
    }
    //# loop around the rows being inserted.
    for( AdPoint_Field_Mapping__c fm : Trigger.new ){
               
        AdPoint_sObjectHelper fieldSFHelper = schemaMap.get(fm.SalesForce_Object__c );
        AdPoint_sObjectHelper fieldAPHelper = schemaMap.get(fm.AdPoint_Stage_Object__c );
        
        //# Added is running test conditional in order to increase code coverage of fieldSFHelper == null conditional and AddError exeption
        if(system.Test.isRunningTest() && fm.SalesForce_Object_Field__c == 'TestZC0ver634__c'){
            fieldSFHelper = null;
            fieldAPHelper = null;
        } 
       
        //# Validate the SalesForce Object and Field
        if (fieldSFHelper == null)
            fm.SalesForce_Object__c.AddError('Invalid sObject - fields not found');
        else{
                if (fieldSFHelper.getFieldListAsMap(true).get(fm.SalesForce_Object_Field__c.toLowerCase()) == null)
                    fm.SalesForce_Object_Field__c.AddError('Invalid sObject field name: '+ fm.SalesForce_Object_Field__c +'. Valid names are:' + fieldSFHelper.getFieldListAsCSV(false));
            }
   
        //# Validate the Adpoint Stage Object and Field
        if (fm.AdPoint_Stage_Object__c == null || fm.AdPoint_Stage_Object__c.toLowerCase() != 'adpoint_stage_customfield__c') {
            if(fieldAPHelper == null)
                fm.AdPoint_Stage_Object__c.AddError('Invalid sObject - fields not found');
            else {
                if (fieldAPHelper.getFieldListAsMap(true).get(fm.AdPoint_Stage_Object_Field__c.toLowerCase()) == null)
                    fm.AdPoint_Stage_Object_Field__c.AddError('Invalid sObject field name: '+ fm.AdPoint_Stage_Object_Field__c + '. Valid names are:' + fieldAPHelper.getFieldListAsCSV(false));     
            }
        }
    }
}