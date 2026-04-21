/**
 * Class Adpoint_Contracts
 */
public class Adpoint_Contracts {
	public String PageTitle {get; set;}
	public String syncMessage {get; set;}
	public String canvasOperation {get; set;}
	public String returnURL {get; set;}
	public String displayMode {get; set;}
	public Boolean disableSync {get; set;}
	
	// Page params
    public Id accid {get; set;}

    private Account MyAccount;
    private String ContractID {get; set;}

    // params of upsertContract
    public String upsertContractNewContracts {get; set;}
    public String upsertContractResult {get; set;}
    
    // Error variables
    public Boolean showErrorButtons {get; set;}
    public Boolean showTryAgainButton {get; set;}
    public String adminErrorMessage {get; set;}
    
    /**
        Constructor which get values from URL and find if account is already
        synchronised or not.
    */
    public Adpoint_Contracts(){
        // set default values
    	PageTitle			= 'Add Contract';
    	displayMode			= 'ShowCanvas';
    	syncMessage			= 'Not synchronized yet';
        showErrorButtons	= false;
        showTryAgainButton	= false;
        disableSync			= false;

        // if accid is populated, we will add Contract for Account
        if(ApexPages.currentPage().getParameters().get('accid') != null && 
           ApexPages.currentPage().getParameters().get('accid') != '') {
        	List<Account> ListOfAccounts;
            accid = ApexPages.currentPage().getParameters().get('accid');
            returnURL = '/'+accid;

            try {            	
	            // Find values of contact based on contact from page
	            ListOfAccounts = [SELECT Id, Adpoint_Id__c FROM Account WHERE Id = :accid];
            } // try
            catch (Exception e) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, e.getMessage()));
                displayMode = null;
                return;
            } // catch

            if (ListOfAccounts.size() == 0) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.AdPoint_Account_do_not_exist));
                displayMode = null;
                return;
            } // if

        	MyAccount = ListOfAccounts[0];
        	
            // Synchronize Account
            if(MyAccount.Adpoint_Id__c == null) {
                displayMode = 'ShowSync';
                syncMessage = Label.Acc_need_to_be_synchronised;
                return;
            }

        } else {
        	// Account Id is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Account_Id_Missing));
            displayMode = null;
            return;
        } // else
        

        // if 'ContractID' is populated, user want to edit Contract
        if (ApexPages.currentPage().getParameters().get('ContractID') != null) {
        	// setup page properties
        	displayMode = 'ShowCanvas';
            PageTitle = 'Edit Contract';
        	// Obtain Contract record, which we're going to edit
        	ContractID = ApexPages.currentPage().getParameters().get('ContractID');
        } // if

        canvasOperation = 'EditContract';
        disableSync = true;
    } // Adpoint_Contracts() END

    /**
	Method to prepare and return parameters (generate payload) for calling CanvasApp
	*/
	public String getCanvasParams() {
	    if(displayMode != null) {
	    	// Canvas load page /Booking/SalesForceBooking.aspx page. 
	    	JSONGenerator gen = JSON.createGenerator(true);
	    	gen.writeStartObject();
	    	// In payload will be parameters: 
	    	// Operation: ‘EditContract’; 
	    	gen.writeStringField('Operation', canvasOperation);
	    	// CustomerID : ‘1234(adpoint id)’; 
	    	gen.writeNumberField('CustomerID', Long.valueof(MyAccount.Adpoint_id__c));
	    	// ContractID : ‘124’
	    	if (ContractID != null) {
	    		gen.writeNumberField('ContractID', Long.valueof(ContractID));
	    	} else {
	    		gen.writeNumberField('ContractID', -1);
	    	} // else
	    	
	    	gen.writeEndObject();
	    	return gen.getAsString();
	    } // if
	    return null;
	} // getCanvasParams() END
	
    /**
        Getter method for find out if Opportunity or Account is already synchronised
    */
    public Boolean getisSync(){
        Boolean synced = false;
        disableSync = false;
        // If opportnutiy id is null and account id isn't null
        if(accid != null) {
         	// Obtain current Account
            list<Account> lstAcc = new list<Account>([SELECT Id, Adpoint_Id__c, Adpoint_Sync_Due__c FROM Account WHERE Id = :accid]);
            // If Account contains record set value synced on true
            if(lstAcc[0].Adpoint_Id__c != null){
                synced = true;
            }
        }
        system.debug(synced);
        // return synced (TRUE/FALSE)
        return synced;
    } // getisSync() END


    /**
    	Method for parsed jason to simple form and called method for the processing of these data
	*/
	private void ShowError(String parPageErrorMessage, String parAdminErrorMessage){
		system.debug(LoggingLevel.ERROR, 'Contract ShowError: ' + parPageErrorMessage);
		system.debug(LoggingLevel.ERROR, 'Contract ShowError: ' + parAdminErrorMessage);
        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, parPageErrorMessage));
        showErrorButtons = true;
        adminErrorMessage = parAdminErrorMessage;
        contactAdmin();
	}
	
    /**
        Method for parsed jason to simple form and called method for the processing of these data
    */
    public void upsertContract(){
    	// Condition whether result from AdPoint is correct. If result is not correct display error message.
        if(upsertContractResult != 'OK') {
        	ShowError(Label.Err_From_Adpoint + '<b>' + upsertContractResult + '</b>' + Label.Try_Again_Or_Contact_Admin, Label.Err_From_Adpoint + upsertContractResult);
            return;
        }
        
        system.debug(logginglevel.error,'upsertContractNewContracts ' + upsertContractNewContracts);
        list<map<String, Object>> jsonListOfContracts = new list<map<String, Object>>();
        map<String, Object> tmpMap;
        
        // Parse json from AdPoint
        try {
        	// List jsonListOfContracts filled with parse JSON.
        	tmpMap = (map<String, Object>)JSON.deserializeuntyped(upsertContractNewContracts); // map contains lower case keys!!!! //
        }
        // Problem with getting information from AdPoint.
        catch (Exception ex){
        	ShowError(Label.Problem_With_Adpoint, Label.Problem_With_Response + ex.getMessage());
            return;
        }

        // fill parsed JSON object to list of jsonListOfContracts 
        jsonListOfContracts.add(tmpMap);
        
        // if user click on back and there were not ads
        if(jsonListOfContracts == null && upsertContractResult == 'OK') {
            return;
        // No response from AdPoint or not correct response from AdPoint
        } else if(jsonListOfContracts == null) {
        	ShowError(Label.No_Response_From_Adpoint, Label.Not_Correct_Response + upsertContractNewContracts);
            return;
        } // else if
        
    	// Call a method for writing data from AdPoint
    	system.debug(loggingLevel.ERROR,jsonListOfContracts); //TMP AS
        ProcessStageObject(jsonListOfContracts);
    } // upsertContract() END

    /**
        Method to fill an object with data from the AdPoint
        @param		jsonListOfContracts		List which contains parsing data from AdPoint
        @param 		newOppId				Opportunity Id (only for quick booking is filled)
    	@return
    */
    private void ProcessStageObject(list<map<String, Object>> jsonListOfContracts){
        system.debug(loggingLevel.ERROR,jsonListOfContracts); //TMP AS
    	// New list for AdPoint_Stage_Contract__c
        list<AdPoint_Stage_Contract__c> listStageContracts = new list<AdPoint_Stage_Contract__c>();
        // Declare variables
        AdPoint_Stage_Contract__c tmpStageContract;

        // Loop for filled new object with data from AdPoint
        for(map<String, Object> obj : jsonListOfContracts) {
            // Created new record
            tmpStageContract = new AdPoint_Stage_Contract__c(
            	Ref_No__c = String.valueOf(obj.get('RefNo')),
                Contract_Name__c = String.valueOf(obj.get('ContactName')),
        		Adpoint_Id__c = String.valueOf(obj.get('ContractID')),
        		Agency__c = String.valueOf(obj.get('MediaAgencyID')),
        		Invoice_to__c = String.valueOf(obj.get('InvoiceTo')),
        		Contact__c = String.valueOf(obj.get('ContactID')),
        		Start_Date__c = (obj.get('PeriodFrom') != null) ? Date.valueOf(String.valueOf(obj.get('PeriodFrom'))) : null,
        		End_date__c = (obj.get('PeriodTo') != null) ? Date.valueOf(String.valueOf(obj.get('PeriodTo'))) : null,
        		Status__c = String.valueOf(obj.get('StatusName')),
                AccId__c = accid,
                SF_Account_Id__c = accid
            ); // new
            
            listStageContracts.add(tmpStageContract);
        } // for
        
        list<Database.SaveResult> DBresults;

        // Insert new record to AdPoint Stage Ad
        try {
            system.debug(loggingLevel.ERROR, listStageContracts); //TMP AS
            DBresults = Database.insert(listStageContracts);
        } // try
        // Issue with insert record to DB
        catch (Exception ex){
        	ShowError(Label.Problem_With_Err + ex.getMessage(), Label.Order_Lines_Not_Upserted + ex.getMessage() + '<br><br>' + Label.Json + upsertContractNewContracts);
            return;
        } // catch
        
        // Display message when insert record to DB was successful.
       	ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, Label.Your_Changes_Were_Saved));
    } // ProcessStageObject() END

    /**
        Method is called from the page when the user clicks on an error in the "Contact Administrator"
    */
    public void messageAboutcontactAdmin(){
		// View message about it that,admin was informed of the error
    	ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM,  Label.Admin_Informed_About_Err + '<a href="' +returnURL+'">'+Label.Close+'</a>'));
    	showErrorButtons = false;
    } // contactAdmin()

    /**
        Method to fill error object with missing data and contact administrator
    */
    public void contactAdmin(){
		// Obtain values for filling error message.
        String retURL = 'apex/Adpoint_Contracts?';
        String objType = 'AdPoint_Stage_Contract__c';
        String objID = '';
        
        if(accid != null) {
            retURL += '&accid='+accid;
            objType = 'Account';
            objID = accid;
        } // if
        
        Adpoint_Canvas_Helper.addErrorLog(objType, objID, PageTitle, ContractID,  adminErrorMessage, upsertContractNewContracts, retURL);
        
        // Created new record
		if(adminErrorMessage != null){
			AdPoint_Error__c adpError = new AdPoint_Error__c(
	        AdPoint_Id__c = ContractID,
	        Error_Message__c = adminErrorMessage,
	        External_link_to_object__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + objID,
	        Fix_Url__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + retURL,
	        Object_Type__c = objType,
	        Status__c = 'Reported',
	        Stack_Trace__c = 'Adpoint_Contracts',
			Received_data__c = upsertContractNewContracts
	        );
	    
			// Insert error messages to DB
		    insert adpError;
        } // if
    }
    
    /**
    	Method on prepare url adress
	*/
	public String getRetryURL(){
	    String retURL = '/apex/Adpoint_Contracts?';

	    showTryAgainButton = true;

	    if (accid != null) {
	        retURL += '&accid='+accid;
	    } // if
	    if(ContractID != null) {
	        retURL += '&ContractID='+ContractID;
	    } // if
	    return retURL;
	} // getRetryURL() END

    /**
        Method is called from the page when the user clicks on an error in the "try it again"
    */
    public void doNothing(){
    }
} // class