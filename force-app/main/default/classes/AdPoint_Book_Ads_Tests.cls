/**
* This class contains unit tests for validating the behavior of
* ‘AdPoint_Book_Ads.cls’ (VF page controller).
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-feb-10
*/

@isTest
public class AdPoint_Book_Ads_Tests{
    static User synchUser = Adpoint_Test_Helper.buildSyncUser();

    static void createFieldMapping(){
        AdPoint_Test_Helper.CreateFieldMappingData();
        insert new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
                AdPoint_Stage_Object_Field__c = 'OrderItemID__c',
                SalesForce_Object__c = 'AdPoint_Order_Line__c',
                SalesForce_Object_Field__c = 'AdPoint_Id__c',
                Direction__c = 'Inbound'
        );
    }// createFieldMapping()

    static Id oppRecordTypeId = AdPoint_Settings.OppRecordTypeId;

    /**
    *   This test method verifies, that method Adpoint_Book_Ads() shows error message: 'Account or Opportunity Id is missing.', where configuration contains:
    *           - accId is empty (not valid or not set)
    *           - oppId is empty (not valid or not set)
    *       Expectations:
    *           - Page will show error message: 'Account or Opportunity Id is missing.'
    */
    @isTest
    static void testBadAccIdOppID(){

        // Account Id and Opportunity Id are empty
        String badAccID = '';
        String badOppId = '';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);

        ApexPages.currentPage().getParameters().put('accId', badAccID);
        ApexPages.currentPage().getParameters().put('oppId', badOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        List<ApexPages.Message> msgs = ApexPages.getMessages();

        boolean isMsgShown = false ;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Account or Opportunity Id is missing.')) isMsgShown = true;
        }

        system.assert(isMsgShown, 'It should not work with empty accId and oppId');

        Test.stopTest();
    }

    /**
    *   This test method verifies, that method Adpoint_Book_Ads() returns URL with valid account id, where configuration contains:
    *           - Create Account with valid id
    *       Expectations:
    *           - Page will return URL with '/'+accid
    */
    @isTest
    static void testGoodAccID(){

        // Create Account
        Account a = new Account(Name='SampleName');
        insert a;

        String goodAccID = a.id;

        system.debug(loggingLevel.Error, 'SOQL testGoodAccID() BEFORE StartTest:' + limits.getQueries());
        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('accId', goodAccID);
        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of bookAd() method which returns result correctly, where configuration contains:
    *           -  Create account with valid 'accId'
    *       Expectations:
    *           - This Error message will be shown: "There is error from Adpoint:".
    */
    @isTest
    static void testErrorFromAdPoint(){
        // Create and insert Custom Setting to Adpoint_Configuration__c
        AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
                Service_Account_Name__c = synchUser.Username,
                SF_org_name_sync_field__c = 'apExternalID2__c',
                Accounts_Per_Batch__c = 4);
        insert conf;

        createFieldMapping();

        // Create Account
        Account a = new Account(Name='SampleName');
        insert a;

        String goodAccID = a.id;

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('accId', goodAccID);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.AdResult = '3444:ghj4:';
        controller.bookAd();
        List<ApexPages.Message> msgs = ApexPages.getMessages();

        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains(Label.Problem_With_Response)) isMsgShown = true;
            system.debug(loggingLevel.ERROR, 'error message: ' + msg.getDetail());
        }
        system.assert(isMsgShown, 'Error message did not shown.');

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of Adpoint_Book_Ads() method which returns result correctly, where configuration contains:
    *           - Invalid 'accId', because Account will not be created
    *           - Create contact
    *           - Create opportunity which will releate to contact
    *           - Create Opportunity which don't match requirement for Adpoint_Booking_Requires__c
    *       Expectations:
    *           - Page will show error message: 'There are requirements, which should be eliminate before adding Ad.<br><br>'.
    */
    @isTest
    static void testBadAccIDButGoodOppId(){
        // Create Contact
        Contact con = new Contact(LastName='SampleName');
        insert con;

        // Create Opportunity
        //Opportunity op = new Opportunity(Name='Op', CloseDate=Date.today(), StageName='Closed Won', AdPoint_Test_Helper=con.id);
        Opportunity op = new Opportunity(RecordTypeId = AdPoint_Settings.QuickBookingOppRecordTypeId,
                Name = 'opp',
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = con.Id
        );

        insert op;

        String goodOppId = op.id;

        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);
        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('There are requirements, which should be eliminate before adding Ad.<br><br>')) isMsgShown = true;
        }

        system.assert(isMsgShown, 'Opportunity.Adpoint_Booking_Requires__c is not OK');

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of Adpoint_Book_Ads() method which shows error message: 'Opportunity does not exist or Opportunity Id is in wrong format.', where configuration contains:
    *           - Create bad opportunity Id
    *           - Account Id does not exist
    *       Expectations:
    *           - Page will show error message: 'Opportunity does not exist or Opportunity Id is in wrong format.'
    */
    @isTest
    static void testBadOppId(){
        // Create bad opportunity Id
        String badOppId = '0014000000000xy';

        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppid', badOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Opportunity does not exist or Opportunity Id is in wrong format.')) isMsgShown = true;
        }
        system.assert(isMsgShown, 'Opportunity Id exists or Opportunity Id is in good format.');

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of getCanvas Params() which is invoked from method Adpoint_Book_Ads(). Method returns result correctly, where configuration contains:
    *           - Account Id does not exist
    *           - Create bad opportunity Id
    *       Expectations:
    *           - Method getCanvas Params() returns NULL correctly, because controller.displayCanvas is NULL
    */
    @isTest
    static void testGetCanvasParamsWithNullDisplayCanvas(){
        // Create bad opportunity Id
        String badOppId = '00124000003Dtva';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);

        ApexPages.currentPage().getParameters().put('oppId', badOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        system.assertEquals(null, controller.getCanvasParams(), 'Method getCanvasParams() did not return NULL');

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of method getCanvas Params() which is invoked from method Adpoint_Book_Ads(). Method returns result correctly, where configuration contains:
    *           - Create Account
    *           - Create Brand
    *           - Create Contact which is related to Account
    *           - Create Client Product which is releated to Brand and Account
    *           - Create Opportunity which is releated to Account, Contact and Client Product
    *       Expectations:
    *           - Method getCanvas Params() will not return NULL correctly, because controller.displayCanvas is not NULL
    */
    @isTest
    static void testGetCanvasParamsWithNotNullDisplayCanvas(){
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c = 'PREPAY');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Brand
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', op.id);

        Test.startTest();

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.displayCanvas = 'test';

        Test.stopTest();

        system.assertNotEquals(controller.AdOppid, null, 'AdOppId is null '+ApexPages.getMessages());
        system.assertEquals(controller.AdOppid, op.AdPoint_Id__c, 'Ids are not same');
        system.assertNotEquals(null, controller.getCanvasParams(), 'Method getCanvasParams() returns null because controller is empty.');
        system.assert(controller.getCanvasParams().contains('Operation'));
        system.assert(controller.getCanvasParams().contains('FormMode'));
        system.assert(controller.getCanvasParams().contains('OpportunityID'));
    }

    /**
    *   Purpose of this unit test method is to validate behavior of method prepareOrder() which is invoked from method Adpoint_Book_Ads(). Method returns result correctly, where configuration contains:
    *           - Create valid Account Id
    *       Expectations:
    *           - Method getCanvas Params() will return NULL correctly, because controller.displayCanvas is NULL
    *           - Method prepareOrder() creates OrderRecord
    */
    @isTest
    static void testPrepareOrderWithNotNullAccID(){
        // Create Account Id
        String goodAccID = '00124000003Dtva';

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);

        ApexPages.currentPage().getParameters().put('accId', goodAccID);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.displayCanvas = 'not null';
        controller.AdOppid = 'not null';
        controller.getCanvasParams();
        system.assertEquals(null, controller.newOrder.CustomerID, 'NewOrder field is not empty');

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of method prepareOrder() which is invoked from method Adpoint_Book_Ads(). Method returns result correctly, where configuration contains:
    *           - Create bad Opportunity Id
    *       Expectations:
    *           - Method getCanvas Params() fails, and throws Error message: 'Opportunity with ID does not exist.'
    */
    @isTest
    static void testPrepareOrderWithBadOppID(){
        /*  // Create bad Opportunity Id
          String badOppId = '00124000003Dtva';

          Test.startTest();
          Test.setCurrentPage(Page.Adpoint_Book_Ads);

          ApexPages.currentPage().getParameters().put('oppId', badOppId);

          Adpoint_Book_Ads controller = new Adpoint_Book_Ads();

          controller.getCanvasParams();

          List<ApexPages.Message> msgs = ApexPages.getMessages();

          boolean isMsgShown = false;
          for(Apexpages.Message msg:msgs){
              if (msg.getDetail().contains('Opportunity with ID do not exist')) isMsgShown = true;
          }
          system.assert(isMsgShown, 'Method prepareOrder() works with random Id, not with Opportunity Id which was created.');

          Test.stopTest();
          */
    }

    /**
    *   Purpose of this unit test method is to validate behavior of method prepareOrder() which is invoked from method Adpoint_Book_Ads(). Method returns result correctly, where configuration contains:
    *           - Create Account with Credit Status = 'GOOD'
    *           - Create Brand
    *           - Create Contact which is releated to Account
    *           - Create Client Product which is releated to Brand and Account
    *           - Create Opportunity which is releated to Account, Contact and Client Product. It has Is_Consolidated_Order__c = false and AdPoint_OrderType_Isconsolidated is not equal to 3
    *       Expectations:
    *           - Method prepareOrder() returns result correctly, New Order will be created with fields: PrepaymentRequiredCode equal 0 and AutoCalculatePrepayment equal FALSE
    */
    @isTest
    static void testPrepareOrderWithGoodOppID(){
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c ='510', Credit_Status__c = 'GOOD', Payment_Type__c = 'INVOICE');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name ='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName ='ln', AccountID =  a.id, AdPoint_Id__c ='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name ='cp',Brand__c = br.id, Account__c = a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213',
                Is_Consolidated_Order__c = false
        );

        insert op;

        String goodOppId = op.id;

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.getCanvasParams();

        system.assertEquals(controller.newOrder.PrepaymentRequiredCode, 0, 'PrepaymentRequiredCode in new Order does not have 0.'+ApexPages.getMessages());
        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of prepareOrder() method, called inside of getCanvasParams(), where configuration contains:
    *       - Account with Credit_Status__c = 'PREPAY'
    *       - Opportunity with Is_Consolidated_Order__c = true
    *   expection:
    *       - Method prepareOrder() returns result correctly and New Order will be created with fields:
    *           a) PrepaymentRequiredCode = 1
    *           b) InvoiceType = 2
    *
    */
    @isTest
    static void testInvoicingOfficeId(){
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='PREPAY', Payment_Type__c = 'Pre-pay Ad');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213',
                Is_Consolidated_Order__c = true
        );

        insert op;

        String goodOppId = op.id;

        system.debug(loggingLevel.Error, 'SOQL testInvoicingOfficeId() BEFORE StartTest:' + limits.getQueries());
        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.getCanvasParams();

        system.assertEquals(controller.newOrder.PrepaymentRequiredCode, 2, 'PrepaymentRequiredCode in new Order does not have value 2. '+ApexPages.getMessages());
        system.assertEquals(controller.newOrder.InvoiceType, 0, 'InvoiceType in new Order does not have value 2'+ApexPages.getMessages());

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of method contactAdmin() which is invoked from method Adpoint_Book_Ads().
    *   Method returns result correctly, where configuration contains:
    *           - Create Account with Credit Status = 'GOOD'
    *           - Create Brand
    *           - Create Contact which is releated to Account
    *           - Create Client Product which is releated to Brand and Account
    *           - Create Opportunity which is releated to Account, Contact and Client Product. It has Is_Consolidated_Order__c = false, AdPoint_OrderType_Isconsolidated is not equal to 3
    *       Expectations:
    *           - Method contactAdmin() returns result correctly and shows ApexPages Message: 'Administrator was informed about this error. Thank you.'
    *           - Adpoint_Canvas_Error__c is added to database
    */
    @isTest
    static void testContactAdmin(){
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        String goodOppId = op.id;
        String validAdtype = 'valid';
        String validApOrderId = '666';

        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);
        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();

        list<Adpoint_Canvas_Error__c> check1 = [SELECT Id
        FROM Adpoint_Canvas_Error__c
        WHERE AdPoint_Id__c = :controller.adForEdit];

        system.assertEquals(0,check1.size());

        controller.apOrderId = validApOrderId;
        controller.adtype = validAdtype;
        controller.messageAboutcontactAdmin();
        controller.contactAdmin();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        system.debug(LoggingLevel.ERROR,msgs);

        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            system.debug(LoggingLevel.ERROR,msg);
            if (msg.getDetail().contains('Administrator was informed about this error. Thank you.')) isMsgShown = true;
        }
        system.assert(isMsgShown, 'Method contactAdmin() does not show ApexPages Message');

        system.debug(LoggingLevel.ERROR,controller.adForEdit);
        system.debug(LoggingLevel.ERROR,[SELECT Id,Error_Message__c FROM Adpoint_Canvas_Error__c]);

        system.assert([SELECT Id FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit].size() > 0);
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains('apex/Adpoint_Book_Ads?'));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.apOrderId));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.adtype));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.oppId));

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of method bookAd() which is invoked from method Adpoint_Book_Ads().
    *   Method returs result correctly, where configuration contains:
    *           - AdResult = '1344:'
    *       Expectations:
    *           - Method bookAd() returns ApexPages message: 'Problem with deserialize JSON response:'
    */
    @isTest
    static void testBookAdWithNullNewOrderFromAp(){
        Test.startTest();

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();

        controller.AdResult = '1344:';
        controller.bookAd();
        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Problem with deserialize JSON response:')) isMsgShown = true;
        }
        system.assert(isMsgShown, 'Message should be shown and exception is must be caught');

        controller.contactAdmin();

        system.debug(LoggingLevel.ERROR,controller.adForEdit);
        system.debug(LoggingLevel.ERROR,[SELECT Id,Error_Message__c FROM Adpoint_Canvas_Error__c]);

        system.assert([SELECT Error_Message__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Error_Message__c.contains('Order was not decoded from JSON'));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains('apex/Adpoint_Book_Ads?'));

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of methods bookAd() and contactAdmin() which are invoked from method Adpoint_Book_Ads().
    *   Methods return result correctly, where configuration contains:
    *           - Create Account with Credit Status = 'GOOD'
    *           - Create Brand
    *           - Create Contact which is releated to Account
    *           - Create Client Product which is releated to Brand and Account
    *           - Create Opportunity which is releated to Account, Contact and Client Product. It has Is_Consolidated_Order__c = false, AdPoint_OrderType_Isconsolidated is not equal to 3
    *       Expectations:
    *           - method bookAd() returns ApexPages Message: 'No Order in JSON response:'
    */
    @isTest
    static void testBookAdWithNotValidNewOrderFromAp(){
        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();

        // Generate NewOrder from Ap
        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.AdResult = '1344:';
        controller.bookAd();

        Test.startTest();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            system.debug(LoggingLevel.ERROR,msg);
            if (msg.getDetail().contains('No Order in JSON response:')) isMsgShown = true;
        }

        system.assert(isMsgShown, 'Message is shown, because JSON is not valid for deserialization');
        controller.contactAdmin();

        system.debug(LoggingLevel.ERROR,controller.adForEdit);
        system.debug(LoggingLevel.ERROR,[SELECT Id,Error_Message__c FROM Adpoint_Canvas_Error__c]);

        system.assert([SELECT Error_Message__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Error_Message__c.contains('No Order in JSON response'));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains('apex/Adpoint_Book_Ads?'));
        system.assert(![SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains('orderid'));

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of methods bookAd() and contactAdmin() which are invoked from method Adpoint_Book_Ads().
    *   Methods return result correctly, where configuration contains:
    *           - Create Account with Credit Status = 'GOOD'
    *           - Create Brand
    *           - Create Contact which is releated to Account
    *           - Create Client Product which is releated to Brand and Account
    *           - Create Opportunity which is releated to Account, Contact and Client Product. It has Is_Consolidated_Order__c = false, AdPoint_OrderType_Isconsolidated is not equal to 3
    *       Expectations:
    *           - method bookAd() puts ApexPage message: 'Problem with deserialize JSON:' because it is trying to insert Ads
    */
    @isTest
    static void testBookAdPutMessageWithNullNewAdsFromAp(){
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        String goodOppId = op.id;

        // generate NewOrder from Ap
        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 6248);
        genNewOrderFromAp.writeStringField('Name', 'nm');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        genNewOrderFromAp.writeNumberField('OrderID', 2546);
        genNewOrderFromAp.writeStringField('RefNum', '21');
        genNewOrderFromAp.writeEndObject();

        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.AdResult = '1344:';
        controller.bookAd();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Problem with deserialize JSON')) isMsgShown = true;
        }
        system.assert(isMsgShown, 'JSON is null, but exception do not thrown');

        controller.contactAdmin();

        system.debug(LoggingLevel.ERROR,controller.adForEdit);
        system.debug(LoggingLevel.ERROR,[SELECT Id,Error_Message__c FROM Adpoint_Canvas_Error__c]);

        system.assert([SELECT Error_Message__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Error_Message__c.contains('Problem with deserialize JSON response for Ads:'));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.oppId));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.apOrderId));

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of method prepareOrder() which is invoke from getCanvasParams().
    *   Methods return result correctly, where configuration contains:
    *           -
    *       Expectations:
    *           - method bookAd() puts ApexPage message: 'Opportunity with ID do not exist'
    */
    @isTest
    static void testBookAdPutMessage(){

        string opid ='00124000003Dtva';

        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);

        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeStringField('Operation', 'nm');
        genNewOrderFromAp.writeStringField('FormMode', 'SFDC');
        genNewOrderFromAp.writeStringField('OpportunityID', '2546');
        genNewOrderFromAp.writeEndObject();

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);

        ApexPages.currentPage().getParameters().put('oppId', opid);
        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.displayCanvas = 'not null';
        controller.AdOppid = 'not null';
        controller.getCanvasParams();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Opportunity with ID do not exist')) isMsgShown = true;
        }
        system.assert(isMsgShown, 'Opportunity with ID exists');

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of methods bookAd() and contactAdmin() which are invoked from method Adpoint_Book_Ads().
    *   Methods return result correctly, where configuration contains:
    *           - Create Account with Credit Status = 'GOOD'
    *           - Create Opportunity which is releated to Account, Contact and Client Product. It has Is_Consolidated_Order__c = false, AdPoint_OrderType_Isconsolidated is not equal to 3
    *       Expectations:
    *           - Method bookAd() puts ApexPage message: 'No JSON response' becasue new Order from Ap is valid, but after deserialization is NULL
    */
    @isTest
    static void testBookAdPutMessageWithInvalidNewAdsFromAp(){
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        String goodOppId = op.id;

        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 6248);
        genNewOrderFromAp.writeStringField('Name', 'nm');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        genNewOrderFromAp.writeNumberField('OrderID', 2546);
        genNewOrderFromAp.writeStringField('RefNum', '21');
        genNewOrderFromAp.writeEndObject();

        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.newAdsFromAp = '[' + ']';
        controller.AdResult = '1344:';
        controller.bookAd();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('No JSON response')) isMsgShown = true;
            system.debug(loggingLevel.ERROR,msg);
        }
        system.assert(isMsgShown, 'No JSON response was expected');

        controller.contactAdmin();

        system.debug(LoggingLevel.ERROR,controller.adForEdit);
        system.debug(LoggingLevel.ERROR,[SELECT Id,Error_Message__c FROM Adpoint_Canvas_Error__c]);

        system.assert([SELECT Error_Message__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Error_Message__c.contains('No JSON response for Ads:'));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.oppId));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.apOrderId ));

        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of methods bookAd() and contactAdmin() which are invoked from method Adpoint_Book_Ads().
    *   Methods return result correctly, where configuration contains:
    *           - Create Opportunity which is releated to Account, Contact and Client Product. It has Is_Consolidated_Order__c = false, AdPoint_OrderType_Isconsolidated is not equal to 3
    *           - New Order from Ap have OrderID, its size is more, than 50 symbols
    *       Expectations:
    *           - Method bookAd() puts ApexPage message: 'Problem with creating order'.
    */
    @isTest
    static void testBookAdUpsertionOfOrderWithInvalidID(){
        createFieldMapping();

        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        String goodOppId = op.id;

        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 62428);
        genNewOrderFromAp.writeStringField('Name', 'L\'OREAL UK LTD/EVER');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        //genNewOrderFromAp.writeStringField('OrderID', '52152151512521542154215421531231232132132131231412515125124213213213213214214134213');
        //                                             0        1         2
        genNewOrderFromAp.writeStringField('OrderID', '1234567890123456789'); // more than 18 chars
        //genNewOrderFromAp.writeStringField('RefNum', '24434');
        genNewOrderFromAp.writeStringField('RefNum', '244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789244345678924434567892443456789');
        genNewOrderFromAp.writeEndObject();

        JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
        genNewAdsFromAp.writeStartObject();
        genNewAdsFromAp.writeNullField('ClassifiedCategoryName');
        Adpoint_Test_Helper.addDefault(genNewAdsFromAp, null); // add JSON objects from method which contains default objects
        genNewAdsFromAp.writeEndObject();

        // Create Product2
        Product2 product2 = new Product2(Name='test', IsActive = true);
        insert product2;

        // Create PricebookEntry
        PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0,
                Pricebook2Id=Test.getStandardPricebookId(),
                Product2Id=product2.id,
                IsActive = true,
                UseStandardPrice = false);
        insert pbe;

        // Create Opportunity Line Item
        OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='9443',
                OpportunityID=goodOppId,
                Quantity=8,
                TotalPrice=800,
                PricebookEntryId=pbe.id,
                Status__c = 'test');
        insert oli;

        Test.startTest();

        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.newAdsFromAp = '['+genNewAdsFromAp.getAsString()+']';
        controller.AdResult = '1344:';
        controller.bookAd();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains(Label.Issue_With_Err)) isMsgShown = true;
            system.debug(loggingLevel.ERROR,msg);
        }
        system.assert(isMsgShown, 'Message "' + Label.Issue_With_Err + '" is not shown');

        controller.contactAdmin();
        system.assert([SELECT Error_Message__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Error_Message__c.contains(Label.Issue_With_Err));
        system.assert([SELECT Fix_URL__c FROM Adpoint_Canvas_Error__c WHERE AdPoint_Id__c = :controller.adForEdit][0].Fix_URL__c.contains(controller.oppId));
        Test.stopTest();
    }

    /**
    *   Purpose of this unit test method is to validate behavior of methods bookAd() and contactAdmin() which are invoked from method Adpoint_Book_Ads().
    *   Methods return result correctly, where configuration contains:
    *           - NewAdsFromAp, that contains invalid AdPoint_ID__c (for example more, than 50 symbols)
    *       Expectations:
    *           - Method bookAd() puts ApexPage message: 'Issue with incomming ad Error: '.
    */

    @isTest
    static void testBookAdUpsertionOfAdsWithInvalidExtID(){
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        String goodOppId = op.id;
        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 62428);
        genNewOrderFromAp.writeStringField('Name', 'L\'OREAL UK LTD/EVER');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        genNewOrderFromAp.writeNumberField('OrderID', 2546);
        genNewOrderFromAp.writeStringField('RefNum', '24434');
        genNewOrderFromAp.writeEndObject();

        JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
        genNewAdsFromAp.writeStartObject();

        genNewAdsFromAp.writeNullField('ClassifiedCategoryName');
        set<String> setOfExclude = new set<String>();
        setOfExclude.add('orderitemid');

        Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);// add JSON objects from method which contains default objects
        //genNewAdsFromAp.writeStringField('orderitemid', '111111111111111111111111111111111111111111111111110');
        //                                              0         1         2         3         4          5
        genNewAdsFromAp.writeStringField('orderitemid', '123456789012345678901234567890123456789012345678901');
        genNewAdsFromAp.writeEndObject();

        // Create Product2
        Product2 product2 = new Product2(Name='test',    IsActive = true);
        insert product2;

        // Create PricebookEntry
        PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0,
                Pricebook2Id=Test.getStandardPricebookId(),
                Product2Id=product2.id, IsActive = true,
                UseStandardPrice = false);
        insert pbe;

        // Create Opportunity Line Item
        OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='9443',
                OpportunityID=goodOppId,
                Quantity=8,
                TotalPrice=800,
                PricebookEntryId=pbe.id,
                Status__c = 'test');
        insert oli;

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.newAdsFromAp = '['+genNewAdsFromAp.getAsString()+']';
        controller.AdResult = '1344:';
        controller.bookAd();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains(Label.Issue_With_Err)) isMsgShown = true;
        }

        system.assert(isMsgShown, 'Issue with incomming ad Error is not shown');

        Test.stopTest();
    }
    /**
    *   Purpose of this unit test method is to validate behavior of methods bookAd() which is invoked from method Adpoint_Book_Ads().
    *   Method return result correctly, where configuration contains:
    *           - create valid newOrderFromAp
    *           - create valid newAdsFromAp that contains 1 New Add
    *       Expectations:
    *           - bookAd() method puts ApexMessage message CONFIRM: 'Ad was booked'
    */
    @isTest
    static void testBookAdWithValidNewOrderFromApAndValidNewAdFromAp(){
        // Create and insert Custom Setting to Adpoint_Configuration__c
        AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
                Service_Account_Name__c = synchUser.Username,
                SF_org_name_sync_field__c = 'apExternalID2__c',
                Accounts_Per_Batch__c = 4);
        insert conf;

        createFieldMapping();

        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        String goodOppId = op.id;
        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 62428);
        genNewOrderFromAp.writeStringField('Name', 'L\'OREAL UK LTD/EVER');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        genNewOrderFromAp.writeNumberField('OrderID', 2546);
        genNewOrderFromAp.writeStringField('RefNum', '24434');
        genNewOrderFromAp.writeEndObject();
        genNewOrderFromAp.close();

        JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
        genNewAdsFromAp.writeStartArray();
        genNewAdsFromAp.writeStartObject();
        genNewAdsFromAp.writeNullField('ClassifiedCategoryName');
        Adpoint_Test_Helper.addDefault(genNewAdsFromAp, null); // add JSON objects from method which contains default objects
        genNewAdsFromAp.writeEndObject();
        genNewAdsFromAp.writeEndArray();
        genNewAdsFromAp.close();

        // Create Product 2
        Product2 product2 = new Product2(Name='test',    IsActive = true);
        insert product2;

        // Create PricebookEntry
        PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false);
        insert pbe;

        // Create Opportunity Line Item
        OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='9443',
                OpportunityID=goodOppId,
                Quantity=8,
                TotalPrice=800,
                PricebookEntryId=pbe.id,
                Status__c = 'test');
        insert oli;

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.newAdsFromAp = genNewAdsFromAp.getAsString();
        controller.AdResult = '1344:';
        controller.bookAd();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        system.debug(LoggingLevel.ERROR,msgs);

        boolean isMsgShown = false;

        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains(Label.Ad_Was_Booked)) isMsgShown = true;
        }

        system.assert(isMsgShown, 'Ad was booked');


        Test.stopTest();
    }
    /**
    *   Purpose of this unit test method is to validate behavior of method bookAd() which is invoked from method Adpoint_Book_Ads().
    *   Method return result correctly, where configuration contains:
    *           - valid newOrderFromAp
    *           - valid newAdsFromAp that contains more than 1 New Add
    *       Expectations:
    *           - method bookAd() puts ApexPages message CONFIRM: 'Ads were booked'
    **/
    @isTest
    static void testBookAdWithValidNewOrderFromApAndValidNewAdsFromAp(){
        // Create and insert Custom Setting to Adpoint_Configuration__c
        AdPoint_Configuration__c conf = new AdPoint_Configuration__c(Name = 'AdpointConfiguration',
                Service_Account_Name__c = synchUser.Username,
                SF_org_name_sync_field__c = 'apExternalID2__c',
                Accounts_Per_Batch__c = 4);
        insert conf;

        createFieldMapping();
        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        String goodOppId = op.id;
        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 62428);
        genNewOrderFromAp.writeStringField('Name', 'L\'OREAL UK LTD/EVER');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        genNewOrderFromAp.writeNumberField('OrderID', 2546);
        genNewOrderFromAp.writeStringField('RefNum', '24434');
        genNewOrderFromAp.writeEndObject();
        genNewOrderFromAp.close();

        /* Create JSON */
        JSONGenerator genArrayNewAdsFromAp = JSON.createGenerator(true);
        genArrayNewAdsFromAp.writeStartArray();
        genArrayNewAdsFromAp.writeStartObject();
        genArrayNewAdsFromAp.writeNullField('ClassifiedCategoryName');
        Adpoint_Test_Helper.addDefault(genArrayNewAdsFromAp, null);// add JSON objects from method which contains default objects
        genArrayNewAdsFromAp.writeEndObject();
        genArrayNewAdsFromAp.writeStartObject();
        genArrayNewAdsFromAp.writeNullField('ClassifiedCategoryName');
        Adpoint_Test_Helper.addDefault(genArrayNewAdsFromAp, new set<String>{'OrderID','orderitemid'});// add JSON objects from method which contains default objects
        genArrayNewAdsFromAp.writeNumberField('OrderID', 2546);
        genArrayNewAdsFromAp.writeNumberField('orderitemid', 9445);
        genArrayNewAdsFromAp.writeEndObject();
        genArrayNewAdsFromAp.writeEndArray();
        genArrayNewAdsFromAp.close();


        // Create Product2
        Product2 product2 = new Product2(Name='test', IsActive = true);
        insert product2;

        // Create PricebookEntry
        PricebookEntry pbe = new PricebookEntry(UnitPrice=100.0, Pricebook2Id=Test.getStandardPricebookId(), Product2Id=product2.id, IsActive = true, UseStandardPrice = false);
        insert pbe;

        // Create Opportunity Line Item
        OpportunityLineItem oli = new OpportunityLineItem(Adpoint_Id__c='9443',
                OpportunityID=goodOppId,
                Quantity=8,
                TotalPrice=800,
                PricebookEntryId=pbe.id,
                Status__c = 'test');
        insert oli;

        // Create Opportunity Line Item
        OpportunityLineItem oli1 = new OpportunityLineItem(Adpoint_Id__c='9445',
                OpportunityID=goodOppId,
                Quantity=8,
                TotalPrice=800,
                PricebookEntryId=pbe.id,
                Status__c = 'test');
        insert oli1;

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString(); // New Order from Ap
        controller.newAdsFromAp = genArrayNewAdsFromAp.getAsString(); // New Ads from Ap
        controller.AdResult = '1344:';
        controller.bookAd();

        List<ApexPages.Message> msgs = ApexPages.getMessages();
        system.debug(LoggingLevel.ERROR,msgs);

        boolean isMsgShown = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains(Label.Ads_Were_Booked)) isMsgShown = true;
        }

        system.assert(isMsgShown, 'Message "Ads were booked did" not shown');

        Test.stopTest();
    }
    /**
    *   Purpose of this unit test method is to validate behavior of methods bookAd() which is invoked from method Adpoint_Book_Ads().
    *   Method returns result correctly, where configuration contains:
    *           - in genNewAdsFromAp, if AdPattern = 0
    *       Expectations:
    *           - Method bookAd() returns adType = 'Display'
    */
    @isTest
    static void testCreateAdPointOrderLineWithAdTypeDisplay(){

        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;


        String goodOppId = op.id;
        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 62428);
        genNewOrderFromAp.writeStringField('Name', 'L\'OREAL UK LTD/EVER');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        genNewOrderFromAp.writeNumberField('OrderID', 2546);
        genNewOrderFromAp.writeStringField('RefNum', '24434');
        genNewOrderFromAp.writeEndObject();
        genNewOrderFromAp.close();



        /* Create JSON */
        JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
        genNewAdsFromAp.writeStartObject();
        genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

        set<String> setOfExclude = new set<String>();
        setOfExclude.add('AdPattern');
        Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);// add JSON objects from method which contains default objects
        genNewAdsFromAp.writeStringField('AdPattern', 'Display');
        genNewAdsFromAp.writeEndObject();

        /* Create JSON */
        JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(true);
        genNewAdsFromAp1.writeStartObject();
        genNewAdsFromAp1.writeNullField('ClassifiedCategoryName');

        setOfExclude = new set<String>();
        setOfExclude.add('AdPattern');
        setOfExclude.add('OrderID');
        setOfExclude.add('orderitemid');

        Adpoint_Test_Helper.addDefault(genNewAdsFromAp1, setOfExclude);// add JSON objects from method which contains default objects
        genNewAdsFromAp1.writeStringField('AdPattern', 'Display');
        genNewAdsFromAp1.writeNumberField('OrderID', 2546);
        genNewAdsFromAp1.writeNumberField('orderitemid', 9445);
        genNewAdsFromAp1.writeEndObject();

        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.newAdsFromAp = '['+genNewAdsFromAp.getAsString()+','+genNewAdsFromAp1.getAsString()+']';
        controller.AdResult = '1344:';
        controller.bookAd();

        system.assertEquals(controller.adType, 'Display', 'Ad Type is not equal Display');

        Test.stopTest();
    }
    /**
    *   Purpose of this unit test method is to validate behavior of method bookAd() which is invoked from method Adpoint_Book_Ads().
    *   Method returns result correctly, where configuration contains:
    *           - in genNewAdsFromAp, if AdPattern = 5
    *       Expectations:
    *           - method bookAd() returns adType = 'Insert'
    */
    @isTest
    static void testCreateAdPointOrderLineWithAdTypeInsert(){

        // Create Account
        Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
        insert a;

        // Create Brand
        Brand__c br = new Brand__c(Name='brand');
        insert br;

        // Create Contact
        Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
        insert c;

        // Create Client Product
        Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
        insert cliPr;

        // Create Opportunity
        Opportunity op = new Opportunity(RecordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Account_Contact__c = c.Id,
            //AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );

        insert op;

        createFieldMapping();

        String goodOppId = op.id;
        JSONGenerator genNewOrderFromAp = JSON.createGenerator(true);
        genNewOrderFromAp.writeStartObject();
        genNewOrderFromAp.writeNumberField('CustomerID', 62428);
        genNewOrderFromAp.writeStringField('Name', 'L\'OREAL UK LTD/EVER');
        genNewOrderFromAp.writeNumberField('OpportunityID', 1);
        genNewOrderFromAp.writeNumberField('OrderID', 2546);
        genNewOrderFromAp.writeStringField('RefNum', '24434');
        genNewOrderFromAp.writeEndObject();
        genNewOrderFromAp.close();

        /* Create JSON */
        JSONGenerator genNewAdsFromAp = JSON.createGenerator(true);
        genNewAdsFromAp.writeStartObject();

        genNewAdsFromAp.writeNullField('ClassifiedCategoryName');

        set<String> setOfExclude = new set<String>();
        setOfExclude.add('AdPattern');

        Adpoint_Test_Helper.addDefault(genNewAdsFromAp, setOfExclude);// add JSON objects from method which contains default objects
        genNewAdsFromAp.writeStringField('AdPattern', 'Insert'); // Change value in AdPattern from 2 to 5

        genNewAdsFromAp.writeEndObject();

        system.debug(loggingLevel.ERROR, genNewAdsFromAp);

        /* Create JSON */
        JSONGenerator genNewAdsFromAp1 = JSON.createGenerator(true);
        genNewAdsFromAp1.writeStartObject();
        genNewAdsFromAp1.writeNullField('ClassifiedCategoryName');

        setOfExclude.add('AdStatus');
        setOfExclude.add('orderitemid');

        Adpoint_Test_Helper.addDefault(genNewAdsFromAp1, setOfExclude);// add JSON objects from method which contains default objects
        genNewAdsFromAp1.writeStringField('AdStatus', 'In draft'); // change AdStatus from Confirmed to In draft
        genNewAdsFromAp1.writeNumberField('orderitemid', 9445);
        genNewAdsFromAp1.writeEndObject();
        /*-----------------------------------------------------------------------*/
        Test.startTest();
        Test.setCurrentPage(Page.Adpoint_Book_Ads);
        ApexPages.currentPage().getParameters().put('oppId', goodOppId);

        Adpoint_Book_Ads controller = new Adpoint_Book_Ads();
        controller.newOrderFromAp = genNewOrderFromAp.getAsString();
        controller.newAdsFromAp = '['+genNewAdsFromAp.getAsString()+','+genNewAdsFromAp1.getAsString()+']';
        controller.AdResult = '1344:';
        controller.bookAd();

        system.debug(loggingLevel.ERROR, controller);

        system.assertEquals(controller.adType, 'Insert', 'Ad Type is not equal Insert');

        Test.stopTest();
    }

}