/**
 * Controller for Adpoint_ContractPricingRules.page.
 * 
 * Class handle editing AdPoint Contract Pricing Rule thru canvas, with  
 * no data saved on SalesForce side. Just show Adpoint in canvas and  
 * after Save handle Adpoint result. 
 * 
 */
public class Adpoint_ContractPricingRules {
    public String PageTitle {get; set;}
    public String canvasOperation {get; set;}
    public String displayMode {get; set;}
    public Boolean disableSync {get; set;}
    // url to use after sucessful AdPoint Save action
    public String returnURL {get; set;}
    
    // Page params
    private String accid {get; set;}
    private String ContractID {get; set;}
    private String RuleSetID {get; set;}

    // params of processAdPointResult
    public String ResultOperation {get; set;}
    public String AdPointResult {get; set;}
    
    // Error variables
    public Boolean showErrorButtons {get; set;}
    public Boolean showTryAgainButton {get; set;}
    public String adminErrorMessage {get; set;}
    
    /**
        Constructor which get values from URL and find if account is already
        synchronised or not.
    */
    public Adpoint_ContractPricingRules(){
        // set default values
        PageTitle           = 'Add Contract Pricing Rule';
        displayMode         = 'ShowCanvas';
        showErrorButtons    = false;
        showTryAgainButton  = false;
        disableSync         = false;

        // populate 'accid'
        if(ApexPages.currentPage().getParameters().get('accid') != null && ApexPages.currentPage().getParameters().get('accid') != ''){
            accid = ApexPages.currentPage().getParameters().get('accid');
        } else {
            // accid is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Account ID parameter is missing.')); // TODO Label.Account_Id_Missing));
            displayMode = null;
            return;
        } // else

        // after Save return back to Account 
        returnURL = '/'+accid;
        
        // populate 'ContractID'
        if (ApexPages.currentPage().getParameters().get('ContractID') != null) {
            // Obtain Contract record, which we're going to use
            ContractID = ApexPages.currentPage().getParameters().get('ContractID');
        } else {
            // ContractID is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Contract ID parameter is missing.')); // TODO Label.Account_Id_Missing));
            displayMode = null;
            return;
        } // else
        
        // Obtain Contract record, which we're going to edit
        RuleSetID = ApexPages.currentPage().getParameters().get('RuleSetID');

        // if 'RuleSetID' is -1, user want to create new "Contract Price Item"
        if (RuleSetID == '-1') {
            // setup page properties
            displayMode = 'ShowCanvas';
            PageTitle = 'New Contract Pricing Rule';
        // if 'RuleSetID' is populated, user want to edit "Contract Price Item"
        } else if (RuleSetID != null) {
            // setup page properties
            displayMode = 'ShowCanvas';
            PageTitle = 'Edit Contract Pricing Rule';
        } else {
            // ContractID is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Contract Price Item ID parameter is missing.')); // TODO Label.Account_Id_Missing));
            displayMode = null;
            return;
        } // else

        canvasOperation = 'EditContractPricingRules';
        disableSync = true;
    }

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
            // ContractID : ‘124’
            if (ContractID != null) {
                gen.writeNumberField('ContractID', Long.valueof(ContractID));
            } // else
            // RuleSetID : ‘124’
            if (RuleSetID != null) {
                gen.writeNumberField('RuleSetID', Long.valueof(RuleSetID));
            } // else
            gen.writeEndObject();
            return gen.getAsString();
        } // if
        return null;
    }
    
    /**
        Method for parsed jason to simple form and called method for the processing of these data
    */
    private void ShowError(String parPageErrorMessage, String parAdminErrorMessage){
        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, parPageErrorMessage));
        showErrorButtons = true;
        adminErrorMessage = parAdminErrorMessage;
        contactAdmin();
    }
    
    /**
        Method for parsed jason to simple form and called method for the processing of these data
    */
    public void processAdPointResult() {
        // Condition whether result from AdPoint is correct. If result is not correct display error message.
        if (AdPointResult != 'OK') {
            ShowError(Label.Err_From_Adpoint + ' <b>' + AdPointResult + '</b> ' + Label.Try_Again_Or_Contact_Admin, Label.Err_From_Adpoint + AdPointResult);
            return;
        } // if
    }

    /**
        Method is called from the page when the user clicks on an error in the "Contact Administrator"
    */
    public void messageAboutcontactAdmin() {
        // View message about it that,admin was informed of the error
        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.CONFIRM,  Label.Admin_Informed_About_Err + '<a href="' +returnURL+'">'+Label.Close+'</a>'));
        showErrorButtons = false;
    }

    /**
        Method to fill error object with missing data and contact administrator
    */
    public void contactAdmin() {
        // Obtain values for filling error message.
        String retURL = 'apex/Adpoint_ContractPricingRules?';
        String objType = 'AdPoint_Stage_Contract__c';
        String objID = '';
        
        if (ContractID != null) {
            retURL += '&accid='+accid;
            retURL += '&ContractID='+ContractID;
            retURL += '&RuleSetID='+RuleSetID;
            objType = 'ContractPricingRule';
            objID = ContractID;
        } // if
        
        Adpoint_Canvas_Helper.addErrorLog(objType, objID, PageTitle, ContractID,  adminErrorMessage, '', retURL);
        
        // Created new record
        if (adminErrorMessage != null) {
            AdPoint_Error__c adpError	= new AdPoint_Error__c(
            AdPoint_Id__c				= ContractID,
            Error_Message__c			= adminErrorMessage,
            External_link_to_object__c	= URL.getSalesforceBaseUrl().toExternalForm() + '/' + objID,
            Fix_Url__c					= URL.getSalesforceBaseUrl().toExternalForm() + '/' + retURL,
            Object_Type__c				= objType,
            Status__c					= 'Reported',
            Stack_Trace__c				= 'Adpoint_ContractPricingRules',
            Received_data__c			= ''
            );
        
            // Insert error messages to DB
            insert adpError;
        } // if
    }
    
    /**
        Method on prepare url adress
    */
    public String getRetryURL() {
        String retURL = '/apex/Adpoint_ContractPricingRules?';

        showTryAgainButton = true;

        if (ContractID != null) {
            retURL += '&accid='+accid;
            retURL += '&ContractID='+ContractID;
            retURL += '&RuleSetID='+RuleSetID;
        } // if
        return retURL;
    }

    /**
        Method is called from the page when the user clicks on an error in the "try it again"
    */
    public void doNothing() {
    }
} // class