/**
 * This class is wrapper for Adpoint Custom Settings.
 * @autor Craig Steen
 * Created: Jun 24, 2013
 */
public with sharing class AdPoint_Settings {

    private static AdPoint_Configuration__c config;
    private static User currentUser;
    	
    // predefined values - can be changed for every SF Org
    private static final String AccRecordTypeName				= 'AP synced CAP';
	private static final String AgencyAccRecordTypeName			= 'AP synced CAP';
	private static final String OtherAccRecordTypeName			= 'AP synced CAP';
	private static final String OppRecordTypeName				= 'Opportunity CAP - AP';
	private static final String QuickBookingOppRecordTypeName	= 'Opportunity Rossel Quick Booking';
	//public static final Id AccRecordTypeId				= AdPoint_Util.getRecordTypID(Schema.Account.sObjectType, AccRecordTypeName);
	//public static final Id AgencyAccRecordTypeId		= AdPoint_Util.getRecordTypID(Schema.Account.sObjectType, AgencyAccRecordTypeName); 
	//public static final Id OtherAccRecordTypeId			= AdPoint_Util.getRecordTypID(Schema.Account.sObjectType, OtherAccRecordTypeName); 
	//public static final Id OppRecordTypeId				= AdPoint_Util.getRecordTypID(Schema.Opportunity.sObjectType, OppRecordTypeName); 
	//public static final Id QuickBookingOppRecordTypeId	= AdPoint_Util.getRecordTypID(Schema.Opportunity.sObjectType, QuickBookingOppRecordTypeName); 

	public static Id AccRecordTypeId {
	      get {
	    	  // do lazy initialization - property value will be initialized by first call
	    	  if (AccRecordTypeId == null) {
	    		  AccRecordTypeId = AdPoint_Util.getRecordTypID(Schema.Account.sObjectType, AccRecordTypeName);
	    	  } // if
	    	  return AccRecordTypeId;
	      } // get
	}

	public static Id AgencyAccRecordTypeId {
	      get {
	    	  // do lazy initialization - property value will be initialized by first call
	    	  if (AgencyAccRecordTypeId == null) {
	    		  AgencyAccRecordTypeId = AdPoint_Util.getRecordTypID(Schema.Account.sObjectType, AgencyAccRecordTypeName);
	    	  } // if
	    	  return AgencyAccRecordTypeId;
	      } // get
	}

	public static Id OtherAccRecordTypeId {
	      get {
	    	  // do lazy initialization - property value will be initialized by first call
	    	  if (OtherAccRecordTypeId == null) {
	    		  OtherAccRecordTypeId = AdPoint_Util.getRecordTypID(Schema.Account.sObjectType, OtherAccRecordTypeName);
	    	  } // if
	    	  return OtherAccRecordTypeId;
	      } // get
	}

	public static Id OppRecordTypeId {
	      get {
	    	  // do lazy initialization - property value will be initialized by first call
	    	  if (OppRecordTypeId == null) {
	    		  OppRecordTypeId = AdPoint_Util.getRecordTypID(Schema.Opportunity.sObjectType, OppRecordTypeName);
	    	  } // if
	    	  return OppRecordTypeId;
	      } // get
	}

	public static Id QuickBookingOppRecordTypeId {
	      get {
	    	  // do lazy initialization - property value will be initialized by first call
	    	  if (QuickBookingOppRecordTypeId == null) {
	    		  QuickBookingOppRecordTypeId = AdPoint_Util.getRecordTypID(Schema.Opportunity.sObjectType, QuickBookingOppRecordTypeName);
	    	  } // if
	    	  return QuickBookingOppRecordTypeId;
	      } // get
	}

    /**
        Public static method to get Account Sync Limit.
        @see                    AdPoint_Settings.cls, AdPoint_Navigator.cls         
        @param      null
        @return     integer     Account Sync Limit
    */
    public static integer getAccountSyncLimit(){
        
        integer  retVal = 50;
        
        decimal Valtst = getSettings().Accounts_Per_Batch__c;
        //getSettings();
        //if (config.Accounts_Per_Batch__c != null || config.Accounts_Per_Batch__c > 0)
        system.debug('Valtst is ' + Valtst);
        if (Valtst != null || Valtst > 0)
            retVal = Valtst.intValue();
            
        return  retVal;
                
    } 
    /**
        Public static method to get Service_Base_URL__c value.
        @see                    AdPoint_Settings.cls, Adpoint_VF_Controller.cls         
        @param      null
        @return     string      Service Base URL 
    */
    public static string getServiceBaseUrl(){
        return getsettings().Service_Base_URL__c;   
    }
    
    /**
        Public static method to get UI_Integration_Base_URL__c value.
        @see                    AdPoint_Settings.cls, AdPoint_OrderHelper.cls       
        @param      null
        @return     string      Integration Base URL
    */
    public static string getUIBaseUrl(){
        return getsettings().UI_Integration_Base_URL__c;
    }
    
    /**
        Public static method to get Sync_Acc_Service_URL__c value.
        @see                    AdPoint_Settings.cls, Adpoint_Canvas_Helper.cls         
        @param      null
        @return     string      Sync Account Service URL
    */
    public static string getSyncAccServiceURL(){
        return getsettings().Sync_Acc_Service_URL__c;
    }
    /**
        Public static method to get Booking Service URL value.
        @see                    AdPoint_Settings.cls, AdPoint_OrderHelper.cls, Adpoint_RecompileCode_Schedule.cls       
        @param      null
        @return     string      Booging Service URL
    */
    public static string getBookingServiceUrl(){
        return getsettings().Booking_Service_URL__c;
    }
    /**
        Public static method to get Email_Diagnostic_Address__c value.
        @see                    AdPoint_Settings.cls, AdPoint_OrderHelper.cls
        @param      null
        @return     string      Diagnostic Email Address
    */
    public static string getEmailDiagEmail(){
        return getsettings().Email_Diagnostic_Address__c;
    }
    /**
        Public static method to get Email_Diagnostic__c value.
        @see                    AdPoint_Settings.cls, AdPoint_OrderHelper.cls
        @param      null
        @return     boolean     Diagnostic Email
    */
    public static boolean getEmailDiagStatus(){
        return getsettings().Email_Diagnostic__c;
    }
    /**
        Public static method to get Default_New_Ad_Status__c value.
        @see                    AdPoint_Settings.cls, AdPoint_OrderHelper.cls       
        @param      null
        @return     integer     Default Booking Ad Status
    */
    public static integer getDefaultBookingAdStatus(){
        return getsettings().Default_New_Ad_Status__c.intValue();
    }
    /**
        Public static method to get Self_Service_Account_RecordType_Id__c value.
        @see                    AdPoint_Settings.cls        
        @param      null
        @return     string      Record Type Self Service Account
    */
    public static string getSelfServiceAccountRecordType(){
        return getsettings().Self_Service_Account_RecordType_Id__c;
    }
    /**
        Public static method to get getSelfServiceContactRecordType value.
        @see                    AdPoint_Settings.cls        
        @param      null
        @return     string      Record Type Self Sevice Contact 
    */
    public static string getSelfServiceContactRecordType(){
        return getsettings().Self_Service_Contact_RecordType_Id__c;
    } 
    /**
        Public static method to get Inbound_Sync_Enabled__c value.
        @see                    AdPoint_Settings.cls, AdpointINtegrationServices.cls        
        @param      null
        @return     boolean     Enable Sync Enabled
    */
    public static boolean getInboundSyncEnabled(){
        return getSettings().Inbound_Sync_Enabled__c;
    }
    /**
        Public static method to get SFBookingSvcProxy_AdpointID__c value.
        @see                    AdPoint_Settings.cls, Adpoint_Canvas_Helper.cls         
        @param      null
        @return     string      Salesforce Booking Service Proxy Adpoint Id
    */
    public static String getSFBookingSvcProxy_AdpointID(){
        return getSettings().SFBookingSvcProxy_AdpointID__c;
    }
    
    /**
        Public static method to get Booking_Service_User__c value.

        @return     string      Salesforce Booking Service user id
    */
    public static String getSFBookingUser(){
        return getSettings().Booking_Service_User__c;
    }
    
    /**
        Public static method to get Booking_Service_Password__c value.

        @return     string      Salesforce Booking Service User Password 
    */
    public static String getSFBookingPassword(){
        return getSettings().Booking_Service_Password__c;
    }
    
    /**
    Public static method to get SF_org_name_sync_field__c value.

    @return     string      Field name of stage object field to be filled with Salesforce Org name
    */
    public static String getSForgNameSyncField(){
        return getSettings().SF_org_name_sync_field__c;
    }

    /**
        Return adpoint Id of owner for defualt order. If user is not specified, method will return
        Adpoint Id for current user, or '0' if user do not have Adpoint id - this case should not happen, becuase user is not able
        to log into adpoint.
    */
    /*public static String getDefaultOrderOwner(){
        if(getSettings().Default_Order_Owner__c != null) {
            return String.valueOf(getSettings().Default_Order_Owner__c);
        } else {
            User loggedUser = getCurrentUser();
            if(loggedUser.AdPoint_Id__c != null) {
                return loggedUser.AdPoint_Id__c;
            } else {
                return '0';
            }
        }
    }*/
    
    /**
        Public static method to get current user value.
        @see                        AdPoint_Settings.cls, Adpoint_Ads.cls, Adpoint_Book_Ads.cls         
        @param      null
        @return     currentUser     Current user
    */
    public static User getCurrentUser(){
        if(currentUser == null){
            currentUser = [SELECT Id, Adpoint_Id__c FROM User WHERE Id = :UserInfo.getUserId() limit 1];
        }
        return currentUser;
    }

    public enum getFlagField_Enforce1OrderPerInvoice_param {
            Opportunity,
            Contact
    }

    /**
    Public static method to get name of field on Opportunity/Contact object which value (text) is used for flag
     Enforce1OrderPerInvoice in booking process during new AdPoint order creation.

    @return     Boolean    true if notification is enabled
    */
    public static String getFlagField_Enforce1OrderPerInvoice(getFlagField_Enforce1OrderPerInvoice_param objectFrom){
        if (objectFrom == getFlagField_Enforce1OrderPerInvoice_param.Opportunity) {
            return getsettings().FlagField_Opp_Enforce1OrderPerInvoice__c;
        } else if (objectFrom == getFlagField_Enforce1OrderPerInvoice_param.Contact) {
            return getsettings().FlagField_Con_Enforce1OrderPerInvoice__c;
        }
        return null;
    }
    /**
        Public static method to get Booking_Service_User__c value.
        @see                        AdPoint_Settings.cls, Adpoint_Canvas_Helper.cls, AdPoint_OrderHelper.cls, Adpoint_RecompileCode_Schedule.cls        
        @param      null
        @return     string          Autorization Header for Booking Service User (Password Hash)
    */
    public static string getBookingServiceUserPasswordHash(){
        
        string user = getSettings().Booking_Service_User__c;
        string password = getSettings().Booking_Service_Password__c;
        
        String authorizationHeader;     
        if (!string.isBlank(user) &&  !string.isBlank(password)){   
            Blob headerValue = Blob.valueOf(user + ':' + password);
            authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        }
        else
            throw new AdPoint_ApplicationException(Label.Service_account_not_specified); 
        
        return authorizationHeader;
    }
    /**
        Public static method to get Service_Account_Name__c value.
        @see                            AdPoint_Settings.cls
        @param      null
        @return     currentUserName     string from Service_Account_Name__c     
    */
    public static boolean IsServiceAccountUser(){
        string serviceAccount = getsettings().Service_Account_Name__c;
        string currentUserName = Userinfo.getUserName();
        
        system.debug (LoggingLevel.Error, 'Current User is ' + currentUserName);        
        system.debug (LoggingLevel.Error, 'serviceAccount User is ' + serviceAccount);  
        
        currentUserName = (currentUserName == null) ? '' : currentUserName.toLowercase();
        serviceAccount = (serviceAccount == null) ? '' : serviceAccount.toLowercase();
                
        return currentUserName  == serviceAccount; 
    }
    /**
        Private static method to get AdPoint_Configuration__c value.
        @see                            AdPoint_Settings.cls
        @param      null
        @return     config              value from AdPoint_Configuration__c 
    */
    private static AdPoint_Configuration__c getSettings(){
     if (config == null){
        config = AdPoint_Configuration__c.getOrgDefaults();
        if (config == null) config = new AdPoint_Configuration__c(); 
     }  
     return config;
    }
    /**
        Public static method to get Full_UI_URL__c value.
        @see                    AdPoint_Settings.cls, Adpoint_VF_Controller.cls         
        @param      null
        @return     string      Full UI URL
    */
    public static string getFullUiUrl(){
        String url = getsettings().Full_UI_URL__c;
        if (url != null && url.right(1) != '/') {
            url = url + '/';
        }
        return url; 
    }
    
}