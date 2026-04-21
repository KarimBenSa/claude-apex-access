/**
* Helper class for selecting contact before quick booking.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
*/
public with sharing class Adpoint_QuickBook_ContactSelect {
    public Id accid {get; set;}
    public String Adtype {get; set;}
    public String URLNewContact {get; set;}
    public String URLSelectedContact {get; set;}
    public String POref {get; set;}
    public String selectedClientProduct {get; set;}
    public list<SelectOption> pickListForClientProduct {get; set;}
    public String selectedCurrency {get; set;}
    public list<SelectOption> pickListForCurrency {get; set;}
	public String selectedPortfolio {get; set;}
	public list<SelectOption> pickListForPortfolio {get; set;}
    public String newOrderName {get; set;}
    // Contacts
    public String ContactsSearchString {get; set;}
    public list<Contact> lstContacts {get; set;}
    public String ContactsShowMessage {get; set;}
    // Contracts
    public String ContractsSearchString {get; set;}
    public list<Contract> lstContracts {get; set;}
    public String ContractsShowMessage {get; set;}

    static boolean useMultipleCurrencies = AdPoint_Util.isMultiCurrencyOrganizationSetToTrue();

    /**
        Helper class for selecting contact before quick booking.
        @see        Adpoint_QuickBook_ContactSelect.cls
        @param      null
        @return
    */
    public Adpoint_QuickBook_ContactSelect(){

        if(ApexPages.currentPage().getParameters().get('adtype') != null && ApexPages.currentPage().getParameters().get('adtype') != ''){
            Adtype = ApexPages.currentPage().getParameters().get('adtype');
        } else {
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Ad type is missing.'));
            system.debug(loggingLevel.ERROR,'padol na 34'); //AS-added-debug
            return;
        }

        if(ApexPages.currentPage().getParameters().get('accid') != null && ApexPages.currentPage().getParameters().get('accid') != ''){
            accid = ApexPages.currentPage().getParameters().get('accid');
        } else {
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Account Id  is missing.'));
            return;
        }
        preparePickListForClientProduct();
        preparePickListForCurrency();
	preparePickListForPortfolio();
        selectedCurrency = 'EUR'; // EUR
	selectedPortfolio = '';
        prepareURL();
        searchContacts();
        searchContracts();
    }

    /**
        Public method for search Contacts.
        @see        Adpoint_QuickBook_ContactSelect.cls
        @param      null
        @return
    */
    public void searchContacts (){

         String soql = 'SELECT Id, Name FROM Contact WHERE AccountId = \''+accid+'\'';
         if(ContactsSearchString != null) {
            soql += ' AND Name LIKE \'%'+String.escapeSingleQuotes(ContactsSearchString)+'%\' ORDER BY Name LIMIT 51';
         } else {
            soql += ' ORDER BY LastViewedDate DESC NULLS LAST LIMIT 51';
         }

         lstContacts = Database.query(soql);
         ContactsShowMessage = '';
         if(lstContacts.isEmpty()) {
            ContactsShowMessage = 'No Contacts found.<br>';
         } else if(lstContacts.size() == 51){
            ContactsShowMessage = 'There is more than 50 contacts. Please be more specific for search.<br>';
            lstContacts.remove(50);
         }
    }

    /**
    Public method for search Contracts.
    @see        Adpoint_QuickBook_ContactSelect.cls
    @param      null
    @return
    */
    public void searchContracts (){
    
         String soql = 'SELECT Id, ContractNumber, Ref_No__c, AdPoint_Id__c, StartDate, End_Date__c FROM Contract WHERE AccountId = \''+accid+'\'';
         if(ContractsSearchString != null) {
            soql += ' AND ContractNumber LIKE \'%' +
                    String.escapeSingleQuotes(ContractsSearchString) +
                    '%\' ORDER BY ContractNumber LIMIT 11';
         } else {
            soql += ' ORDER BY LastViewedDate DESC NULLS LAST LIMIT 11';
         }
    
         lstContracts = Database.query(soql);
         ContractsShowMessage = '';
         if(lstContracts.isEmpty()) {
             ContractsShowMessage = 'No Contracts found.<br>';
         } else if(lstContracts.size() == 11){
             ContractsShowMessage = 'There is more than 10 contracts. Please be more specific for search.<br>';
            lstContracts.remove(10);
         }
    }

    /**
        Private method for prepare URL address.
        @see        Adpoint_QuickBook_ContactSelect.cls
        @param      null
        @return
    */
    private void prepareURL(){

        URLNewContact = '';
        PageReference pageRef = new PageReference('/003/e');
        pageRef.getParameters().put('nooverride', '1');
        list<Account> lstAcc = new list<Account>([SELECT Id,Name FROM Account WHERE Id = :accid]);
        pageRef.getParameters().put('con4_lkid', accid);
        pageRef.getParameters().put('con4', lstAcc[0].Name);
        //pageRef.getParameters().put('00NL0000003S9EA', '1');
        pageRef.getParameters().put(System.Label.Adpoint_contact_fieldid_temporary_not_sync, '1');
        //pageRef.getParameters().put('saveURL', '/apex/Adpoint_Ads?accid='+String.valueOf(accid)+'&adtype='+Adtype+'&orderid=152');
        pageRef.getParameters().put('retURL', '/'+String.valueOf(accid));
        pageRef.getParameters().put('cancelURL', '/'+String.valueOf(accid));

        URLNewContact = pageRef.getUrl();

        URLSelectedContact = '';
        PageReference pageRef2 = new PageReference('/apex/Adpoint_Ads?accid='+String.valueOf(accid)+'&adtype='+Adtype+'&newordername'+newOrderName);

        URLSelectedContact = pageRef2.getUrl();
    }

    /**
        Private method for prepare Pick list for Client Product.
        @see        Adpoint_QuickBook_ContactSelect.cls
        @param      null
        @return
    */
    private void preparePickListForClientProduct(){
        /*
        pickListForClientProduct = new list<SelectOption>();
        pickListForClientProduct.add(new SelectOption('', '---None---'));

        for(Client_Product__c cp : [SELECT Id, Name FROM Client_Product__c WHERE Account__c = :accid]) {
            pickListForClientProduct.add(new SelectOption(cp.Id, cp.Name));
        }*/
    }

    /**
        Private method for prepare Pick list for Currency.
        @see        Adpoint_QuickBook_ContactSelect.cls
        @param      null
        @return
    */
    private void preparePickListForCurrency(){
        pickListForCurrency = new list<SelectOption>();

        // 17 august, 2015 Jana Cechova: Select all existing currencies in organization and put them in to picklist for currency, if organization is Multi-Currency
        /*if (useMultipleCurrencies == true){
            /* Not Deployed!
                for(CurrencyType currencyTypeToAssert : [SELECT ISOCode FROM CurrencyType WHERE IsActive = TRUE]) {
                    pickListForCurrency.add(new SelectOption(currencyTypeToAssert.ISOCode, currencyTypeToAssert.ISOCode));
                } */
                /*system.debug('PickList For Multi-Currency org: ' + pickListForCurrency);
        }else if(useMultipleCurrencies == false) {  // Select default currency, if organization is Singe-Currency
                pickListForCurrency.add(new SelectOption(AdPoint_Util.getCorporateCurrency(), AdPoint_Util.getCorporateCurrency()));
                system.debug('PickList For Singe-Currency org: ' + pickListForCurrency);
        }*/
    }

	/** 
	 * Private method for prepare Pick list for Portfolio.
	 * 
	 * @param		null
	 * @return
	*/
	private void preparePickListForPortfolio(){
		pickListForPortfolio = new list<SelectOption>();
		Schema.DescribeFieldResult fieldResult = Opportunity.Portfolio__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		
		// first add empty option
		pickListForPortfolio.add(new SelectOption('', ''));
        
		for (Schema.PicklistEntry f : ple) {
			pickListForPortfolio.add(new SelectOption(f.getLabel(), f.getValue()));
		} // for
	}
}