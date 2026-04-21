@isTest
private class TEST_DqeSearchEnterpriseController{
	@isTest static void testDqeSearch(){
        Test.setMock(HttpCalloutMock.class, new searchDQEMock());
		PageReference pageRef = Page.DqeSearchEntreprise;
		Test.setCurrentPage(pageRef);
		
		DqeSearchEntrepriseController controller = new DqeSearchEntrepriseController();
		DqeSearchEntrepriseController.name = 'test';
		DqeSearchEntrepriseController.zip = '123';	
        Test.startTest();
        controller.searchRef = '13094387';
		Test.setMock(HttpCalloutMock.class, new searchDQEMock());

		DqeSearchEntrepriseController.searchByName();
        Test.setMock(HttpCalloutMock.class, new searchDQEMock());

		DqeSearchEntrepriseController.searchByNumber();
		DqeSearchEntrepriseController.changeValueCheckbox();
		DqeSearchEntrepriseController.forceCreation();
		
        
		controller.importFromDQE();
        controller.saveSearchRef();
		
		Test.stopTest();
	}
}