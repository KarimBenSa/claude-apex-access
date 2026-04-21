/**
 * Controller for AdPoint_ContractPricingRulesEdit.page.
 * 
 * Class to handle AdPoint WebService call and fill up list 
 * <lstContractPricingRules> which can be displayed on page.
 * 
 */
public with sharing class AdPoint_ContractPricingRulesEdit {
    /**
     * Nested class to hold AdPoint Contract Pricing Rule record data
     */
    public class AdPointContractPricingRule {
    	public String	Active { get; set; }
    	public String	Description { get; set; }
    	public Date 	EntryDateFrom { get; set; }
    	public Date		EntryDateTo { get; set; }
    	public String	Name { get; set; }
    	public String	Priority { get; set; }
    	public Date		PublDateFrom { get; set; }
    	public Date		PublDateTo { get; set; }
    	public String	RuleSetID { get; set; }
    	public String	SubcontractNumber { get; set; }
    } // AdPointContractPricingRule

    // constants
    public static final Integer responseStatusCodeSuccess = 200;
    // Page params
    public String accid {get; set;}
    public String ContractID {get; set;}

    public List<AdPointContractPricingRule> lstContractPricingRules { get; set; }
    
    /**
     * Constructor which get values from URL and load data according to params
     */
    public AdPoint_ContractPricingRulesEdit() {
        // populate 'accid'
        if(ApexPages.currentPage().getParameters().get('accid') != null && ApexPages.currentPage().getParameters().get('accid') != ''){
            accid = ApexPages.currentPage().getParameters().get('accid');
        } else {
            // accid is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Account ID parameter is missing.')); // TODO Label.Account_Id_Missing));
            return;
        } // else

    	// populate 'ContractID'
        if (ApexPages.currentPage().getParameters().get('ContractID') != null) {
            // Obtain Contract record, which we're going to use
            ContractID = ApexPages.currentPage().getParameters().get('ContractID');
        } else {
            // ContractID is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Contract ID is missing.')); // TODO Label.Account_Id_Missing));
            return;
        } // else
        
        lstContractPricingRules = new List<AdPointContractPricingRule>();

    	loadData(ContractID);
    }
    
    /**
     * Method to call AdPoint REST webService and handle response  
     */
    public void loadData(String aContractID) {
        try {
        	// prepare request
            HttpRequest request = new HttpRequest();
            request.setMethod('GET');
            request.setEndPoint(Adpoint_Settings.getFullUiUrl() + 'WebAPI/v1/Contract/' + aContractID + '/PricingRules');
            Blob headerValue = Blob.valueOf(Adpoint_Settings.getSFBookingUser() + ':' + Adpoint_Settings.getSFBookingPassword());
            request.setHeader('Authorization', 'BASIC ' + EncodingUtil.base64Encode(headerValue)); //accessToken
            HttpResponse response;
            
            // send request and get response
    		//if (Test.isRunningTest() == false) { // for code coverage purposes
    			Http httpProtocol = new Http();
    			response = httpProtocol.send(request);
    		//} // if
    		
    		system.debug(response);
    		
    		// handle response
    		if ((response != null) && 
    			(response.getStatusCode() == responseStatusCodeSuccess)
    		   ) {
    			try {
					list<map<String, Object>>	jsonListOfContractPricingRules = Adpoint_Canvas_Helper.deserializeJSON(response.getBody()); // map contains lower case keys!!!!

	    			if (jsonListOfContractPricingRules != null) {
				        // Loop thru JSON list with records from AdPoint
				        for (map<String, Object> obj : jsonListOfContractPricingRules) {
							AdPointContractPricingRule	tmpContractPricingRule = new AdPointContractPricingRule();
				        	tmpContractPricingRule.Active			= String.valueOf(obj.get('Active'.toLowerCase()));
				        	tmpContractPricingRule.Description		= String.valueOf(obj.get('Description'.toLowerCase()));
				        	tmpContractPricingRule.EntryDateFrom	= (obj.get('EntryDateFrom'.toLowerCase()) != null) ? Date.valueOf(String.valueOf(obj.get('EntryDateFrom'.toLowerCase()))) : null;
				        	tmpContractPricingRule.EntryDateTo		= (obj.get('EntryDateTo'.toLowerCase()) != null) ? Date.valueOf(String.valueOf(obj.get('EntryDateTo'.toLowerCase()))) : null;
				        	tmpContractPricingRule.Name				= String.valueOf(obj.get('Name'.toLowerCase()));
				        	tmpContractPricingRule.Priority			= String.valueOf(obj.get('Priority'.toLowerCase()));
				        	tmpContractPricingRule.PublDateFrom		= (obj.get('PublDateFrom'.toLowerCase()) != null) ? Date.valueOf(String.valueOf(obj.get('PublDateFrom'.toLowerCase()))) : null;
				        	tmpContractPricingRule.PublDateTo		= (obj.get('PublDateTo'.toLowerCase()) != null) ? Date.valueOf(String.valueOf(obj.get('PublDateTo'.toLowerCase()))) : null;
				        	tmpContractPricingRule.RuleSetID		= String.valueOf(obj.get('RuleSetID'.toLowerCase()));
				        	tmpContractPricingRule.SubcontractNumber= String.valueOf(obj.get('SubcontractNumber'.toLowerCase()));
				            // add to list to show on page
				            lstContractPricingRules.add(tmpContractPricingRule);
				        } // for
	    			} // if
				} catch (Exception ex) {
					ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Problem with deserialize JSON response. Please contact your SalesForce administrator.'));
					ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Error message: ' + ex.getMessage()));
					return;
				} // catch
    		} // if
    	} catch (Exception ex) {
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Problem with JSON request. Please contact your SalesForce administrator.'));
			ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Error message: ' + ex.getMessage()));
		} // catch
    }
    
} // class