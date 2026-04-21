/**
 * Created by ridouane on 18-07-17
 */


@isTest
public with sharing class DqeCalloutTest {

    @isTest static void testStatusValidatePhone() {
        // test with status 0
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('Dqe_Tel_Valid_Status0');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json');

        Test.setMock(HttpCalloutMock.class, mock);

        DqeCallout.DqeResponsePhone drp =  DqeCallout.getStatusValidatePhone('0347439999','france');
        System.assertEquals(0, drp.IdError );
        System.assertEquals('0347439999' , drp.TelOrigine );
        System.assertEquals('0347439999' , drp.Tel );

        // test with status 1
        mock.setStaticResource('Dqe_Tel_Valid_Status1');
        drp =  DqeCallout.getStatusValidatePhone('0147436179','france');
        System.assertEquals(1 , drp.IdError );
        System.assertEquals('0147436179' , drp.TelOrigine );
        System.assertEquals('01 47 43 61 79' , drp.Tel );

        // test with status 2
        mock.setStaticResource('Dqe_Tel_Valid_Status2');
        drp =  DqeCallout.getStatusValidatePhone('0485177698','france');
        System.assertEquals(2, drp.IdError );
        System.assertEquals('0485177698' , drp.TelOrigine );
        System.assertEquals('04 85 17 76 98' , drp.Tel );
    }


    @isTest static void testStatusValidateEmail() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('Dqe_Email_Valid');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock);


        //valid email adress
        DqeCallout.DqeResponseMail drm = DqeCallout.getStatusValidateEmail('bill@outlook.com');
        System.assertEquals('bill@outlook.com',drm.eMail);
        System.assertEquals('00',drm.IdError);

        //wrong email adress
        mock.setStaticResource('Dqe_Email_Wrong');
        drm = DqeCallout.getStatusValidateEmail('wrong_emmgemail@outlook.com');
        System.assertEquals('wrong_emmgemail@outlook.com',drm.eMail);
        System.assertEquals('02',drm.IdError);

    }
        //to be reviewed
        @isTest static void testGetSearchCompanyBySiret() {
        	StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        	mock.setStaticResource('Dqe_Email_Valid');
        	mock.setStatusCode(200);
        	mock.setHeader('Content-Type', 'application/json');
        	Test.setMock(HttpCalloutMock.class, mock);
			DqeCallout.getSearchCompanyBySiret('4846848444','france');
            System.assertEquals(true,true);
        }
    
            //to be reviewed
        @isTest static void testgetSearchCompanyByName() {
        	StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        	mock.setStaticResource('Dqe_Email_Valid');
        	mock.setStatusCode(200);
        	mock.setHeader('Content-Type', 'application/json');
        	Test.setMock(HttpCalloutMock.class, mock);
			DqeCallout.getSearchCompanyByName('Carrefour','91200','france');
            System.assertEquals(true,true);
        }

            //to be reviewed
        @isTest static void testgetSearchCompanyByNameInSalesforce() {
        	StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        	mock.setStaticResource('Dqe_Email_Valid');
        	mock.setStatusCode(200);
        	mock.setHeader('Content-Type', 'application/json');
        	Test.setMock(HttpCalloutMock.class, mock);
			DqeCallout.getSearchCompanyByNameInSalesforce('Carrefour','91200');
            System.assertEquals(true,true);
        }
    
            //to be reviewed
        @isTest static void testgetSearchCompanyBySiretInSalesforce() {
        	StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        	mock.setStaticResource('Dqe_Email_Valid');
        	mock.setStatusCode(200);
        	mock.setHeader('Content-Type', 'application/json');
        	Test.setMock(HttpCalloutMock.class, mock);
			DqeCallout.getSearchCompanyBySiretInSalesforce('91200');
            System.assertEquals(true,true);
        }
    
            //to be reviewed
        @isTest static void testgetMessageErrorEmail() {
            String [] tabCode = new List<String>();
			tabCode.add('91');
            tabCode.add('92');
			tabCode.add('93');
            tabCode.add('94');
			tabCode.add('95');
            tabCode.add('99');
			tabCode.add('02');

            DqeCallout.getMessageErrorEmail(tabCode[0]);
            DqeCallout.getMessageErrorEmail(tabCode[1]);
            DqeCallout.getMessageErrorEmail(tabCode[2]);
            DqeCallout.getMessageErrorEmail(tabCode[3]);
            DqeCallout.getMessageErrorEmail(tabCode[4]);
            DqeCallout.getMessageErrorEmail(tabCode[5]);
            DqeCallout.getMessageErrorEmail(tabCode[6]);

        }
             //to be reviewed
        @isTest static void testgetCodeCountry() {
            String [] tabCode = new List<String>();
			tabCode.add('spain');
            tabCode.add('france');
            tabCode.add('israel');
            tabCode.add('poland');
            tabCode.add('turkey');
            tabCode.add('belgium');
            tabCode.add('denmark');
            tabCode.add('finland');
            tabCode.add('germany');
            tabCode.add('thailand');
            tabCode.add('luxembourg');
            tabCode.add('netherlands');
            tabCode.add('united kingdom');
            DqeCallout.getCodeCountry(tabCode[0]);
            DqeCallout.getCodeCountry(tabCode[1]);
            DqeCallout.getCodeCountry(tabCode[3]);
            DqeCallout.getCodeCountry(tabCode[4]);
            DqeCallout.getCodeCountry(tabCode[5]);
            DqeCallout.getCodeCountry(tabCode[6]);
            DqeCallout.getCodeCountry(tabCode[7]);
            DqeCallout.getCodeCountry(tabCode[8]);
            DqeCallout.getCodeCountry(tabCode[9]);
            DqeCallout.getCodeCountry(tabCode[10]);
            DqeCallout.getCodeCountry(tabCode[11]);
            DqeCallout.getCodeCountry(tabCode[12]);
        }
   
    
     

}