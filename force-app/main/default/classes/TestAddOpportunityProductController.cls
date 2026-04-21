@isTest(seealldata=true)
private class TestAddOpportunityProductController {
    static testMethod void test() {
        Account acc = new Account(Name='Oreo', BillingStreet='Rue grande, 143', BillingPostalCode='59800', BillingCity='Lille', BillingCountry='France', SIRET__c='45167897300293',NAF_code2__c='541');
        insert acc;  
        
        Opportunity o = new Opportunity(Name='OREO 33-2015', StageName='Closed Won',CloseDate=Date.valueOf('2015-08-11'), AccountId=acc.Id);
        insert o;
        
        Test.startTest();
        PageReference addOpportunityProduct = Page.AddOpportunityProduct;
        
        Test.setCurrentPage(addOpportunityProduct);
        ApexPages.currentPage().getParameters().put('addTo', o.Id);
        ApexPages.currentPage().getParameters().put('retURL', o.Id);   

        ApexPages.StandardController stdController = new ApexPages.standardController(o);
        AddOpportunityProductController controller = new AddOpportunityProductController(stdController); 
        
        List<AddOpportunityProductController.SelectProduct> products = controller.getProducts();
        
        List<String> mediaTypes = controller.getMediaTypes();
        controller.selectedMediaType = mediaTypes.get(0);
        
        List<AddOpportunityProductController.SelectProduct> mediaTypesProducts = controller.getproductsMediaType();
        
        controller.selectProducts();
        controller.getSelectedProducts();        
            
        controller.save();
        Test.stoptest();        
    }
}