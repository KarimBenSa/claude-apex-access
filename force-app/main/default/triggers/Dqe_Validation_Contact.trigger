/**
 * Created by ridouane on 25-07-2017.
 * Commented by Killian on 08-08-2017 because the process is now in the extension of the custom VF page "DQE_NewContact"
 */

trigger Dqe_Validation_Contact on Contact (before insert) {
    System.debug('trigger Dqe_Validation_Contact:' + Trigger.new[0]);
        // Map<Id,Contact> mapContact = new Map<Id,Contact>([SELECT ID,NAME, Account.BillingCountry FROM CONTACT WHERE ID IN :Trigger.new ]);
      //  for (Contact cont : Trigger.new) {

            Contact cont = Trigger.new[0];
            System.debug('mail=' + cont.Email);
            // Contact contPlus = [SELECT ID,NAME, Account.BillingCountry FROM CONTACT WHERE ID = :cont.Id];
            Account acc = [ SELECT ID, NAME , BillingCountry  FROM ACCOUNT WHERE ID = :cont.AccountId ] ;
            String country = acc.BillingCountry;
            //DqeCallout.DqeResponsePhone drpPhone  =  DqeCallout.getStatusValidatePhone(Cont.Phone, country);
           // DqeCallout.DqeResponsePhone drpMobile =  DqeCallout.getStatusValidatePhone(Cont.Phone, country);
          //  DqeCallout.DqeResponseMail  drmMail   =  DqeCallout.getStatusValidateEmail(cont.Email);
            String error = '';
            Boolean isCorrectPhone,isCorrectMobile,isCorrectEmail = false ;
           // Boolean isValidEmail = (  (drmMail.IdError.equals('00')) || (drmMail.IdError.equals('01')) );

          // cont.DQE_Email_return_code__c   =  drmMail.IdError;
          // cont.DQE_Mobile_return_code__c  =  String.valueOf(drpMobile.IdError);
           //cont.DQE_Phone_return_code__c   =  String.valueOf(drpPhone.IdError);


    //------VALIDATE PHONE-------------------------------------------------------------------------------------------------------------------------------
            /*if ( drpPhone.IdError == 1 || drpPhone.IdError == 2) {
                //correct number phone
                isCorrectPhone = true;
                cont.Phone = drpPhone.Tel;
                cont.DQE_Phone_return_code__c   =  String.valueOf(drpPhone.IdError);

            }else if ( drpPhone.IdError == 0) {
                //wrong number phone
                error += 'Error : Wrong number phone \n';
                cont.DQE_verified_Phone__c = true;
            }*/

            //----  VALIDATE MOBILE   ---------------------------------------------------------------------------------------------------------------------------------
          /*  if ( drpMobile.IdError == 1 || drpMobile.IdError == 2) {
                //correct mobile phone
                isCorrectMobile = true;
                cont.DQE_verified_Mobile__c = true;
                cont.MobilePhone =  drpMobile.Tel;

            } else if ( drpMobile.IdError == 0 ) {
                //wrong mobile phone
                error += 'Error : Wrong mobile phone \n';
            }*/

            //----  VALIDATE EMAIL  ----------------------------------------------------------------------------------------------------------------------------------
          /*  if ( (drmMail.IdError.equals('00')) || (drmMail.IdError.equals('01'))
                    || (drmMail.IdError.equals('99')) || (drmMail.IdError.equals('95')) || (drmMail.IdError.equals('94'))
                    || (drmMail.IdError.equals('93'))  ){
                isCorrectEmail = true ;
                cont.DQE_verified_Email__c = isValidEmail ;
            }else{
                if ( (drmMail.IdError.equals('91')) || (drmMail.IdError.equals('92')) || (drmMail.IdError.equals('02')) ){
                    //wrong email:
                    error += 'Error on  email : + ' + DqeCallout.getMessageErrorEmail(drmMail.IdError) + '\n';
                }
            }  */
            if ( error != '' ) {
                cont.addError(error);
            }

     //   }


}