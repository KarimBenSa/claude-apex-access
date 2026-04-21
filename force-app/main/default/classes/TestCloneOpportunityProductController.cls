@isTest(seealldata=true)
private class TestCloneOpportunityProductController {
    static testMethod void test() {
        Account acc = new Account(Name='Oreo', BillingStreet='Rue grande, 143', BillingPostalCode='59800', BillingCity='Lille', BillingCountry='France', SIRET__c='45167897300293',NAF_code2__c='541');
        insert acc;  
        
        Opportunity o = new Opportunity(Name='OREO 33-2015', StageName='Closed Won',CloseDate=Date.valueOf('2015-08-11'), AccountId=acc.Id);
        insert o;
        
                
        Product2 prod = new Product2(Name = 'Laptop X200', Family = 'Hardware');
        insert prod;
        Id pricebookId = Test.getStandardPricebookId();
        PricebookEntry standardPrice = new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = prod.Id, UnitPrice = 10000, IsActive = true);
        insert standardPrice;
        OpportunityLineItem oli = new OpportunityLineItem(OpportunityId=o.id, PricebookEntryId=standardPrice.Id, Quantity = 1, UnitPrice = 750);
        insert oli;        
        

        
        Test.startTest();
        PageReference cloneOpportunityProduct = Page.CloneOpportunityProduct;
        
        Test.setCurrentPage(cloneOpportunityProduct);


        ApexPages.StandardController stdController = new ApexPages.standardController(oli);
        CloneOpportunityProductController controller = new CloneOpportunityProductController(stdController); 
      
            
        controller.save();
        Test.stoptest();        
    }
}