public class DQE_NewContactExtension{
    private ApexPages.StandardController controller;
	private Contact cont;
	private String phoneLabelTitle, phoneCorrectMessage, phoneWrongMessage, phoneLabelInput;
	private String mobileLabelTitle, mobileCorrectMessage, mobileWrongMessage, mobileLabelInput;
	private String emailLabelTitle, emailCorrectMessage, emailWrongMessage, emailLabelInput;
    private String billingCountry;
    private ApexPages.Severity typeMsg = ApexPages.Severity.INFO;
    public boolean emailValidateDQE {get; set;}
    public boolean phoneValidateDQE {get; set;}
    public boolean mobileValidateDQE {get; set;}
    //private String action {get; set;}

    public String email {get; set;}
    public String phone {get; set;}
    public String mobile {get; set;}
    public String accountName {get; set;}
    public String accountId {get; set;}

    private String emailReturnCode;
    private String phoneReturnCode;
    private String mobileReturnCode;
    public  boolean isCheckedPreferredContact {get; set;}

	//Variables for Operation - VC 26-DEC-2017
	public String strMailingStreet {get; set;}
    public String strMailingPostalCode {get; set;}
    public String strMailingCity {get; set;}
    public String strMailingCountry {get; set;}
	//Variables for Operation - VC 26-DEC-2017

	/**
    *Constructor of extension.
    *@param  stdController contact standard controller
 	*/
	public DQE_NewContactExtension(ApexPages.StandardController stdController){
		//Loading the Mailing Address to Standard Controller - VC 26-DEC-2017
		if(!Test.isRunningTest())
			stdController.addFields(new List<String>{'MailingStreet', 'MailingPostalCode', 'MailingCity', 'MailingCountry'});
		//Loading the Mailing Address to Standard Controller - VC 26-DEC-2017

        controller = stdController;
		cont = (Contact) stdController.getRecord();
		init();
        isCheckedPreferredContact=false;
		emailValidateDQE = true;
		phoneValidateDQE = true;
        mobileValidateDQE = true;
	}

    private void init() {
        phoneLabelTitle =  label.Dqe_Validate_Phone;
        phoneCorrectMessage = label.Dqe_correct_phone;
        phoneWrongMessage = label.Dqe_wrong_phone;
        phoneLabelInput = label.Dqe_Phone;

        mobileLabelTitle = label.Dqe_Validate_Mobile;
        mobileCorrectMessage = label.Dqe_Correct_Mobile_Number;
        mobileWrongMessage = label.Dqe_Wrong_Mobile_Number ;
        mobileLabelInput = label.Dqe_Mobile;

        emailLabelTitle = label.Dqe_Validate_Email;
        emailCorrectMessage = label.Dqe_Correct_Email_Address;
        emailWrongMessage = label.Dqe_Wrong_Email_Address ;
        emailLabelInput = label.Dqe_Email;
        isCheckedPreferredContact=false;
		
		//Setting Values for Operation - VC 27-DEC-2017
		this.strMailingStreet = this.cont.MailingStreet;
		this.strMailingPostalCode = this.cont.MailingPostalCode;
		this.strMailingCity = this.cont.MailingCity;
		this.strMailingCountry = this.cont.MailingCountry;
		//Setting Values for Operation - VC 27-DEC-2017
    }
	
	/************************
	@Description		: Set the account Address of Billing: 03-FEB-2017 
						: Virath C. Liyanage
	@Parameters			: accountId: Id of the Account Id of the choosen Contact
	@Return				: NONE
	@Remarks			: Values will be assinged only when adding a new Contact
	************************/
	public void accountBillingAddress(){
		//Check for New or Edit and Call the Setting of Account Address of Billing - VC 26-DEC-2017

		If (ApexPages.currentPage().getParameters().get('id') == null)
			for(Account acc: [ SELECT BillingStreet, BillingPostalCode, BillingCity, BillingCountry FROM Account WHERE ID =:accountId ]){
				this.strMailingStreet = acc.BillingStreet;
				this.strMailingPostalCode = acc.BillingPostalCode;
				this.strMailingCity = acc.BillingCity;
				this.strMailingCountry = acc.BillingCountry;
			}
		//Check for New or Edit and Call the Setting of Account Address of Billing - VC 26-DEC-2017
	}

    /**
	*Check the value of the email field
	*@return pagereference always null.
    */
    public PageReference checkEmail(){
        if(email != null && !''.equals(email)){
            DqeCallout.isTrigger = false;
            String status = '', text, color;

            try{
                DqeCallout.DqeResponseMail drm = DqeCallout.getStatusValidateEmail(email);
                if ( (String.isNotBlank(drm.IdError)) && ((drm.IdError.equals('00')) || (drm.IdError.equals('01'))  || (drm.IdError.equals('02'))) ){
                    // CHANGE 16/10/2017: ADDING: id error 02 temporary
                    status = emailCorrectMessage;
                    color = '008000';
                    emailValidateDQE = true;
                    //cont.Email = (String) drm.eMail;
                    typeMsg = ApexPages.Severity.CONFIRM;
                }
                else{
                    emailValidateDQE = false;
                    status = emailWrongMessage;
                    color = 'ff0000';
                    typeMsg = ApexPages.Severity.ERROR;
                }

                cont.DQE_Email_return_code__c = String.valueOf(drm.IdError);
                text = '<strong><font color="#' + color + '">'  + status + '</font></strong>';
                ApexPages.Message msg = new ApexPages.Message(typeMsg, text);
                ApexPages.addMessage(msg);
            }
            catch(EmailException e){
                System.debug('#ABSI email invalid');
            }
        }
        else{
            emailValidateDQE = true;
            cont.DQE_Email_return_code__c = '';
        }
        return null;
    }

    /**
	*Check the value of the phone field (only if the account is populate)
	*@return pagereference always null.
    */
    public PageReference checkPhone(){
        if(accountName != null && phone != null && !''.equals(phone)){
            List<Account> accounts = [SELECT BillingCountry FROM Account WHERE Name = :accountName];
            billingCountry = accounts.size() > 0 ? accounts[0].BillingCountry : null;

            if(billingCountry != null && !String.isBlank(phone)){
                DqeCallout.isTrigger = false;
                String status = '', text, color;

                DqeCallout.DqeResponsePhone drp = DqeCallout.getStatusValidatePhone(phone, billingCountry);
                if (drp.IdError == 1 || drp.IdError == 2) {
                    status = phoneCorrectMessage;
                    color = '008000';
                    phoneValidateDQE = true;
                    typeMsg = ApexPages.Severity.CONFIRM;
                }
                else if (drp.IdError == 0) {
                    phoneValidateDQE = false;
                    status = phoneWrongMessage;
                    color = 'ff0000';
                    typeMsg = ApexPages.Severity.ERROR;
                }

                cont.DQE_Phone_return_code__c = String.valueOf(drp.IdError);
                text = '<strong><font color="#' + color + '">'  + status + '</font></strong>';
                ApexPages.Message msg = new ApexPages.Message(typeMsg, text);
                ApexPages.addMessage(msg);
            }
        }
        else{
            phoneValidateDQE = true;
            cont.DQE_Phone_return_code__c = '';
        }

        return null;
    }

    /**
    *Check the value of the mobile field (only if the account is populate)
    *@return pagereference always null.
    */
    public PageReference checkMobile(){
        if(accountName != null && mobile != null && !''.equals(mobile)){
            List<Account> accounts = [SELECT BillingCountry FROM Account WHERE Name = :accountName];
            billingCountry = accounts.size() > 0 ? accounts[0].BillingCountry : null;
            if(billingCountry != null && !String.isBlank(mobile)){
                DqeCallout.isTrigger = false;
                String status = '', text, color;
                DqeCallout.DqeResponsePhone drp = DqeCallout.getStatusValidatePhone(mobile, billingCountry);
                if (drp.IdError == 1 || drp.IdError == 2) {
                    status = mobileCorrectMessage;
                    color = '008000';
                    mobileValidateDQE = true;
                    typeMsg = ApexPages.Severity.CONFIRM;
                }
                else if (drp.IdError == 0) {
                    mobileValidateDQE = false;
                    status = mobileWrongMessage;
                    color = 'ff0000';
                    typeMsg = ApexPages.Severity.ERROR;
                }

                cont.DQE_Mobile_return_code__c = String.valueOf(drp.IdError);
                text = '<strong><font color="#' + color + '">'  + status + '</font></strong>';
                ApexPages.Message msg = new ApexPages.Message(typeMsg, text);
                ApexPages.addMessage(msg);
            }
        } else{
            mobileValidateDQE = true;
            cont.DQE_Mobile_return_code__c = '';
        }
        return null;
    }

    public boolean checkPreferredContact(){
        boolean toSave = true;
        String color = '0002E1';
        String status = label.Ciblage_Preferred_Contact_Warning;
        String text =' <strong> <font color="#' + color + '">'  + status + '</font> </strong> ';
        if(cont.Ciblage_Preferred_Contact__c){
           List<Contact> lstCont = [SELECT Id,Ciblage_Preferred_Contact__c FROM CONTACT WHERE Ciblage_Preferred_Contact__c=true AND AccountId=:cont.AccountId AND Id!=:cont.Id];
           //System.debug('size=' + lstCont.size()  + ' accountid=' + cont.AccountId + ' lstCont=' + lstCont) ;
           if(lstCont.size() > 0 ){ //exist already preferred contact
                if (!isCheckedPreferredContact){
                    toSave=false;
                    isCheckedPreferredContact=true;
                    ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.WARNING, text);
                    ApexPages.addMessage(msg);

                }else{
                    //untick
                    toSave = true;
                    isCheckedPreferredContact=false;
                    for(Contact cont : lstCont){
                        cont.Ciblage_Preferred_Contact__c= false;
                    }
                    update lstCont;
                }

           }

            /*
               * Si (preferred contact) alors
               *  |  Si pas (déjà checker) alors
               *  |   |  on affiche msg et on empêche le save -> return null.
               *  |  Sinon
               *  |   |  on décoche les autres.
               *  |   |  et on save -> rien à faire.
               *  |   Fin Si
               * Fin si
               *

             */

        }
        return toSave;
    }

    /**
    *Save the record
    *@return new record if saved and null if failed to save
    */
    public PageReference save(){
        /*checkEmail();
        checkPhone();
        checkMobile();*//*
        cont.DQE_Email_return_code__c = emailReturnCode;
        cont.DQE_Phone_return_code__c = phoneReturnCode;
        cont.DQE_Mobile_return_code__c = mobileReturnCode;*/
        if(emailValidateDQE && phoneValidateDQE && mobileValidateDQE){
            if ( checkPreferredContact() ) {
				//Saving Values after Operation - VC 27-DEC-2017
				this.cont.MailingStreet = this.strMailingStreet;
				this.cont.MailingPostalCode = this.strMailingPostalCode;
				this.cont.MailingCity = this.strMailingCity;
				this.cont.MailingCountry = this.strMailingCountry;
				//Saving Values after Operation - VC 27-DEC-2017
                controller.save();
                return controller.view();
            }
        }
        return null;
    }
}