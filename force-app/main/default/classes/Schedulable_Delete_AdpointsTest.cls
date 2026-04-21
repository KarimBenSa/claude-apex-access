/**
 * Created by esrayoru on 18-Oct-18.
 */

@IsTest
private class Schedulable_Delete_AdpointsTest {

    static void initData(){
        Account a = new Account(Name='acc');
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

        insert new List<AdPoint_Field_Mapping__c>{
                new AdPoint_Field_Mapping__c(
                        SalesForce_Object_Field__c = 'AdPoint_Id__c',
                        AdPoint_Stage_Object_Field__c = 'OrderItemID__c',
                        AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
                        SalesForce_Object__c = 'AdPoint_Order_Line__c',
                        Direction__c = 'Inbound'
                ),
                new AdPoint_Field_Mapping__c(
                        SalesForce_Object_Field__c = 'Opportunity__c',
                        AdPoint_Stage_Object_Field__c = 'OppId__c',
                        AdPoint_Stage_Object__c = 'AdPoint_Stage_Ad__c',
                        SalesForce_Object__c = 'AdPoint_Order_Line__c',
                        Direction__c = 'Inbound'
                )
        };

        Id oppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Opportunity Rossel Quick Booking').getRecordTypeId();
        Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
                Name = 'opp',
                AccountId = a.Id,
                Type = 'PC',
                CloseDate = system.today().addDays(5),
                StageName = 'Quote sent',
                Amount = Decimal.ValueOf('38040.00'),
                Probability=Integer.valueOf('100'),
                Enterprise_Contact_Quote__c = c.Id,
                AdPoint_Id__c='670',
                Product__c = cliPr.id,
                PO_Reference__c = '213'
        );
        insert op;

        Adpoint_Order_Header__c order = new Adpoint_Order_Header__c(
                AdPoint_Id__c = '989',
                Opportunity__c = op.id,
                Name = 'Test',
                Account__c=a.Id
        );

        insert order;



    }
    static testMethod void validateDeletebatch1()
    {
        Test.startTest();
        Datetime mydate = datetime.now().addmonths(-4);
        AdPoint_Stage_Batch__c  a = new AdPoint_Stage_Batch__c (  CreatedDate = mydate );
        insert a;
        List<AdPoint_Stage_Batch__c> lstAdStageBatch1 = [SELECT id, CreatedDate FROM AdPoint_Stage_Batch__c WHERE CreatedDate < LAST_N_MONTHS:3 LIMIT 1000];
        System.assertEquals(1,lstAdStageBatch1.size());


        mydate = datetime.now() ;
        AdPoint_Stage_Batch__c  b = new AdPoint_Stage_Batch__c (  CreatedDate = mydate );
        insert b;
        List<AdPoint_Stage_Batch__c> lstAdStageBatch2 = [SELECT id, CreatedDate FROM AdPoint_Stage_Batch__c WHERE  CreatedDate < LAST_N_MONTHS:0 LIMIT 1000];
        System.assertEquals(1,lstAdStageBatch2.size());

        mydate = datetime.now().addmonths(-2) ;
        AdPoint_Stage_Batch__c  c = new AdPoint_Stage_Batch__c (  CreatedDate = mydate );
        insert c;
        List<AdPoint_Stage_Batch__c> lstAdStageBatch3 = [SELECT id, CreatedDate FROM AdPoint_Stage_Batch__c WHERE  CreatedDate < LAST_N_MONTHS:1 LIMIT 1000];
        System.assertEquals(2,lstAdStageBatch3.size());

        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute());
        String ss = String.valueOf(Datetime.now().second());
        Schedulable_Delete_Adpoints tt= new Schedulable_Delete_Adpoints();
        tt.execute(null);
        String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
        String jobId = System.schedule('A', nextFireTime, tt);
        Test.stopTest();
        lstAdStageBatch1 = [SELECT id, CreatedDate FROM AdPoint_Stage_Batch__c WHERE CreatedDate < LAST_N_MONTHS:3 LIMIT 1000];
        lstAdStageBatch2 = [SELECT id, CreatedDate FROM AdPoint_Stage_Batch__c WHERE CreatedDate < LAST_N_MONTHS:0 LIMIT 1000];
        lstAdStageBatch3 = [SELECT id, CreatedDate FROM AdPoint_Stage_Batch__c WHERE CreatedDate < LAST_N_MONTHS:1 LIMIT 1000];

        System.assertEquals(0,lstAdStageBatch1.size());
        System.assertEquals(1,lstAdStageBatch2.size());
        System.assertEquals(1,lstAdStageBatch3.size());

    }
    static testMethod void validateDeletebatch2()
    {
        initData();
        Test.startTest();
        Datetime d = datetime.now().addmonths(-4);
        Opportunity oppo=[SELECT ID FROM Opportunity][0];
        AdPoint_Stage_Ad__c  a = new AdPoint_Stage_Ad__c (  AdStatus__c = 'Prebookedsf', EditionID__c='38',
                Edition__c='VLAN_Andenne Potins_B', GrossPrice__c=5656556, NetPrice__c=3899, OrderID__c=555,OrderItemID__c='107428000' ,
                CustomerId__c='123',OppId__c=oppo.Id,CreatedDate = d );
        insert a;
        List<AdPoint_Stage_Ad__c> lstAdStageBatch = [SELECT id, CreatedDate FROM AdPoint_Stage_Ad__c WHERE CreatedDate < LAST_N_MONTHS:3 LIMIT 1000];
        System.assertEquals(1,lstAdStageBatch.size());
        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute());
        String ss = String.valueOf(Datetime.now().second());
        Schedulable_Delete_Adpoints tt= new Schedulable_Delete_Adpoints();
        tt.execute(null);
        String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
        String jobId = System.schedule('A', nextFireTime, tt);
        Test.stopTest();
        lstAdStageBatch = [SELECT id, CreatedDate FROM AdPoint_Stage_Ad__c WHERE CreatedDate < LAST_N_MONTHS:3 LIMIT 1000];
        System.assertEquals(0,lstAdStageBatch.size());



    }
    static testMethod void validateDeletebatch3()
    {
        Test.startTest();
        Datetime d = datetime.now().addmonths(-2);
        AdPoint_Error__c  a = new AdPoint_Error__c (  CreatedDate = d ,Object_Type__c = 'OpportunityLineItems');
        insert a;
        List<AdPoint_Error__c> lstAdStageBatch = [SELECT id, CreatedDate FROM AdPoint_Error__c WHERE CreatedDate < LAST_N_MONTHS:1 AND Object_Type__c = 'OpportunityLineItems' LIMIT 1000];
        System.assertEquals(1,lstAdStageBatch.size());
        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute());
        String ss = String.valueOf(Datetime.now().second());
        Schedulable_Delete_Adpoints tt= new Schedulable_Delete_Adpoints();
        tt.execute(null);
        String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
        String jobId = System.schedule('A', nextFireTime, tt);
        Test.stopTest();
        lstAdStageBatch = [SELECT id, CreatedDate FROM AdPoint_Error__c WHERE CreatedDate < LAST_N_MONTHS:1 AND Object_Type__c ='OpportunityLineItems'  LIMIT 1000];
        System.assertEquals(0,lstAdStageBatch.size());


    }
    static testMethod void validateDeletebatch4()
    {
        Test.startTest();
        Datetime d = datetime.now().addmonths(-4);
        AdPoint_Error__c  a = new AdPoint_Error__c (  CreatedDate = d , Object_Type__c= 'Opportunity');
        insert a;
        List<AdPoint_Error__c> lstAdStageBatch = [SELECT id, CreatedDate FROM AdPoint_Error__c WHERE CreatedDate < LAST_N_MONTHS:3  and Object_Type__c= 'Opportunity' LIMIT 1000];
        System.assertEquals(1,lstAdStageBatch.size());
        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute());
        String ss = String.valueOf(Datetime.now().second());
        Schedulable_Delete_Adpoints tt= new Schedulable_Delete_Adpoints();
        tt.execute(null);
        String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
        String jobId = System.schedule('A', nextFireTime, tt);
        Test.stopTest();
        lstAdStageBatch = [SELECT id, CreatedDate FROM AdPoint_Error__c WHERE CreatedDate < LAST_N_MONTHS:3 and Object_Type__c= 'Opportunity'  LIMIT 1000];
        System.assertEquals(0,lstAdStageBatch.size());



    }

}