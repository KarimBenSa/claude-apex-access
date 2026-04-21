@isTest
private class AdPoint_Ordertrigger_tests {

    private static Account acc;
    private static Contact con;
    private static Opportunity  opp; 
    private static Id batchid;
    private static boolean setupRun = false;
 
 
    static testMethod void OrderTriggerTests()    
    {
        System.runAs(AdPoint_Test_Helper.buildAdminUser())
        {
             setup();
            test.startTest();
        
           
            
            Adpoint_Order_Header__c hdr = new Adpoint_Order_Header__c();
            //hdr.Account__c = acc.id; // TRIGGER IDENTIFIES THIS FROM ADPOINT IT
            //hdr.Opportunity__c = opp.Id; // TRIGGER IDENTIFIES THIS 
            hdr.AdPoint_Id__c = '999999';
            hdr.AdPoint_Customer_Id__c = acc.AdPoint_Id__c;
            hdr.AdPoint_Opportunity_Id__c = opp.AdPoint_Id__c;
            hdr.AdPoint_Order_Ref__c = '19819';
            
            insert hdr;
            
            AdPoint_Order_Line__c line = new AdPoint_Order_Line__c();
            line.AdPoint_Id__c = '1234';
            line.Ad_Status__c = 'Prebooked';
            line.AdPoint_Parent_Order_Id__c = hdr.AdPoint_Id__c;
            line.Basic_Price__c = 1021.11;
            line.Total_Price__c = 1021.11;
            
            insert line;
        
            test.stopTest();
        }        
    }
    
    
          private static void setup()
    {
    
        
        acc = AdPoint_Test_Helper.CreateAccount('Test Account');
        acc.AdPoint_Id__c = '1000';
                                                                    
        insert Acc;
        
        
        
        con = AdPoint_Test_Helper.CreateContact('test person', acc);
        
        insert con;
    
        
       opp =  AdPoint_Test_Helper.CreateOpportunity('test opp', acc, con);
        
       insert opp;
     
        
        
        if (! setupRun)
        {
            AdPoint_Field_Mapping__c fm = new  AdPoint_Field_Mapping__c(
                                                AdPoint_Stage_Object__c = 'AdPoint_Stage_Account__c',
                                                AdPoint_Stage_Object_field__c = 'apaccountname__c',
                                                Direction__c = 'Outbound',
                                                SalesForce_Object__c = 'Account',
                                                SalesForce_Object_Field__c = 'Name');
    
            AdPoint_Field_Mapping__c fm2 = new  AdPoint_Field_Mapping__c(
                                                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                                                AdPoint_Stage_Object_field__c = 'apFirstName__c',
                                                Direction__c = 'Outbound',
                                                SalesForce_Object__c = 'Contact',
                                                SalesForce_Object_Field__c = 'Firstname');
    

            sObject[] fms = new sobject[]{fm,fm2};                                                      
            insert fms;
            
                
        }
        setupRun = true;    
            
    }
 
    
}