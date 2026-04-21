/**
Contact extension used for Visualforce page DqeValidation.
It use one parameter "action" : to use in context to validate a phone, mobile or email on one contact.
@since 10-07-2017
@see class DqeCallout
*/
public with sharing class DqeValidateExtension {
    public static Contact cont;
    public static String inputValue { get{
        if(cont == null) {
            cont = [ SELECT ID,Phone,MobilePhone,Email,Account.BillingCountry
                     FROM CONTACT
                     WHERE ID=: ApexPages.currentPage().getParameters().get('id')];
            String act = ApexPages.currentPage().getParameters().get('type');
            if (act == 'phone') {
                inputValue = cont.Phone;
            }else if (act == 'mobile') {
                inputValue = cont.MobilePhone;
            }else if (act == 'email') {
                inputValue = cont.Email;
            }
        }
        return inputValue;

    }set;}
    public static ApexPages.StandardController std;
    public static String labelTitle {get;set;}
    public static String labelInput {get;set;}
    public static String correctMessage {get{
        if(correctMessage == null){
            String action = ApexPages.currentPage().getParameters().get('type');
            if (action == 'phone'){
                correctMessage = label.Dqe_correct_phone;
                wrongMessage = label.Dqe_wrong_phone;
            }else if (action == 'mobile') {
                correctMessage = label.Dqe_Correct_Mobile_Number;
                wrongMessage = label.Dqe_Wrong_Mobile_Number ;
            }else if (action == 'email') {
                correctMessage = label.Dqe_Correct_Email_Address;
                wrongMessage =   label.Dqe_Wrong_Email_Address;
            }
        }
        return correctMessage;

    }set;}

    public static String wrongMessage {get{
        if(wrongMessage == null){
            String action = ApexPages.currentPage().getParameters().get('type');
            if (action == 'phone'){
                wrongMessage = label.Dqe_wrong_phone;
            }else if (action == 'mobile') {
                wrongMessage = label.Dqe_Wrong_Mobile_Number ;
            }else if (action == 'email') {
                wrongMessage = label.Dqe_Wrong_Email_Address;

            }
        }
        return wrongMessage;

    }set;}


    public static boolean validateDQE = false;
    public static String action{get;set;}
/**
        Constructor of extension.
        @param  stdController contact standard controller
 */
    public DqeValidateExtension(ApexPages.StandardController stdController){
        cont = [ SELECT ID,Phone,MobilePhone,Email,Account.BillingCountry  FROM CONTACT WHERE ID=: ApexPages.currentPage().getParameters().get('id') ];
        init();
        if (action == 'phone'){
            inputValue = cont.Phone;
        }else if (action == 'mobile') {
            inputValue = cont.MobilePhone;
        }else if (action == 'email') {
            inputValue = cont.Email;
        }
    }

    private static void init() {
        action = ApexPages.currentPage().getParameters().get('type');
        if (action == 'phone'){
            labelTitle =  label.Dqe_Validate_Phone;
            correctMessage = label.Dqe_correct_phone;
            wrongMessage = label.Dqe_wrong_phone;
            labelInput = label.Dqe_Phone;
        }else if (action == 'mobile') {
            labelTitle = label.Dqe_Validate_Mobile;
            correctMessage = label.Dqe_Correct_Mobile_Number;
            wrongMessage = label.Dqe_Wrong_Mobile_Number ;
            labelInput = label.Dqe_Mobile;
        }else if (action == 'email') {
            labelTitle = label.Dqe_Validate_Email;
            correctMessage = label.Dqe_Correct_Email_Address;
            wrongMessage = label.Dqe_Wrong_Email_Address ;
            labelInput = label.Dqe_Email;
        }
    }

    /**
       Get current contact.
       @return sobject current Contact
     */
    public static Contact getContact() {
        return cont;
    }
    /**
        Remote action that redirect to contact page with saving input (tel,mobile or mail)
        @return pagereference contains url to redirect to contact.
     */

    @RemoteAction
    public static PageReference save() {
        DqeCallout.isTrigger = false;
        init();
        cont = [ SELECT ID,Phone,MobilePhone,Email,Account.BillingCountry  FROM CONTACT WHERE ID=: ApexPages.currentPage().getParameters().get('id') ];
        if (action == 'phone' || action == 'mobile'){
            DqeCallout.DqeResponsePhone drp = DqeCallout.getStatusValidatePhone( inputValue, cont.Account.BillingCountry); //necessary to remake a callout.the number can change.
            validateDQE  = (drp.IdError == 1 || drp.IdError == 2 );

        }else if (action == 'email'){
            DqeCallout.DqeResponseMail drm = DqeCallout.getStatusValidateEmail(inputValue);
            validateDQE  = (drm.IdError.equals('00'))  || (drm.IdError.equals('01') ) ;
        }


        if (action == 'phone'){
            cont.Phone = inputValue ;
            cont.DQE_verified_Phone__c = validateDQE ;
        }else if (action == 'mobile') {
            cont.MobilePhone = inputValue;
            cont.DQE_verified_Mobile__c = validateDQE ;
        }else if (action == 'email') {
            cont.Email = inputValue;
            cont.DQE_verified_Email__c = validateDQE ;

        }
        update cont;
        PageReference pageRef = new PageReference('/' + ApexPages.currentPage().getParameters().get('id') );
        return pageRef;
    }
    /**
        Remote action that redirect to contact page without saving any input.
        @return pagereference contains url to redirect to contact.
     */
    @RemoteAction
    public static PageReference cancel() {
        PageReference pageRef = new PageReference('/' + ApexPages.currentPage().getParameters().get('id') );
        return pageRef;
    }
    /**
        Remote action that redirect to contact page without saving any input.
        @return pagereference always null.
     */
    @RemoteAction
    public static PageReference check() {
        DqeCallout.isTrigger = false;
        init();
        cont = [SELECT ID,Phone,MobilePhone,Account.BillingCountry  FROM CONTACT WHERE ID=: ApexPages.currentPage().getParameters().get('id')] ;
        String status='';
        String text;
        String color;
        ApexPages.Severity typeMsg = ApexPages.Severity.INFO;
        if (action == 'phone' || action == 'mobile' ) {
            DqeCallout.DqeResponsePhone drp = DqeCallout.getStatusValidatePhone(inputValue, cont.Account.BillingCountry);
            if (drp.IdError == 1 || drp.IdError == 2) {
                status = correctMessage;
                color = '008000';
                validateDQE = true;
                inputValue = (String) drp.Tel;
                typeMsg = ApexPages.Severity.CONFIRM;
            } else if (drp.IdError == 0) {
                validateDQE = false;
                status = wrongMessage;
                color = 'ff0000';
                typeMsg = ApexPages.Severity.ERROR;
            }
        }else if (action == 'email'){
            DqeCallout.DqeResponseMail drm = DqeCallout.getStatusValidateEmail(inputValue);
            if (  (drm.IdError.equals('00')) ||  (drm.IdError.equals('01') ) )  {
                status = correctMessage;
                color = '008000';
                validateDQE = true;
                inputValue = (String) drm.eMail;
                typeMsg = ApexPages.Severity.CONFIRM;
            }else{
                validateDQE = false;
                status = wrongMessage;
                color = 'ff0000';
                typeMsg = ApexPages.Severity.ERROR;

            }
        }
        text = '<strong><font color="#' + color + '">'  + status + '</font></strong>';
        ApexPages.Message msg = new ApexPages.Message(typeMsg, text);
        ApexPages.addMessage(msg);




        return null;
    }

}