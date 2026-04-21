/**
 * Created by ridouane on 06/02/2018.
 */
@isTest
public with sharing class TestUpdateSegment {

    @isTest static void testUpdateSegment() {
        Test.startTest();
        NAF_Code__c nf = new NAF_Code__c();
        nf.Name = '12345';
        nf.Sector__c = 'Banques - Finance' ;
        insert nf;

        Account acc = new Account(Name='Oreo', BillingStreet='Rue grande, 143',
                BillingPostalCode='1090', BillingCity='Bruxelles', BillingCountry='Belgium',
                SIRET__c='45167897300293',NAF_Code2__c='12345');

        insert acc;

        Account acc2 = new Account(Name='Oreo', BillingStreet='Rue grande, 143',
                BillingPostalCode='1090', BillingCity='Bruxelles', BillingCountry='Belgium',
                SIRET__c='45167897300293',NAF_Code2__c='44');

        insert acc2;
        Test.stopTest();

        acc = [SELECT Name,NAF_Code2__c,Segment__c FROM Account WHERE ID=: acc.ID];
        System.assertEquals('12345',nf.Name);
        System.assertEquals('Oreo',acc.Name);
    /*
        System.assertEquals('12345',acc.NAF_Code2__c);
        System.assertEquals('Banques - Finance',acc.Segment__c);

        acc2 = [SELECT Name,NAF_Code2__c,Segment__c FROM Account WHERE ID=: acc2.ID];
        System.assertEquals(null,acc2.Segment__c);

    */
    }
}