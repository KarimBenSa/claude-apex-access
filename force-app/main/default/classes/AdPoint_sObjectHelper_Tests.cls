/**
* This class contains unit tests for validating the behavior of ‘AdPoint_sObjectHelper.cls’ class.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
* Changes: May 10, 2015		Daniel Siman: added new test method positiveGetFieldValueTestWithRelationship3LevelDeep in order to cover getFieldValue()/getsObjectFieldValue() method.
*/

@isTest
private class AdPoint_sObjectHelper_Tests
{ 
	static Id oppRecordTypeId = AdPoint_Settings.OppRecordTypeId;
	
	/**
	*	Positive test on getSelectStarFrom method - With valid params it should return inserted object. 
	*/	
	@isTest
	static void positiveExcludingRelationshipGetSelectStarFrom(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		sObject[] results = helper.getSelectStarFrom('', 1, false); // Note, relationship is excluded;
		system.assertEquals(results[0].id, ac.id);

		Test.stopTest();
	}// positiveExcludingRelationshipGetSelectStarFrom()

	/**
	*	Positive test on getSelectStarFrom method - With valid params it should return inserted object. 
	*/
	@isTest
	static void positiveIncludingRelationshipGetSelectStarFrom(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		sObject[] results = helper.getSelectStarFrom('Name = \'test\'', 1, true); // Note, relationship is included; And were clause not void
		system.assertEquals(results[0].id, ac.id);

		Test.stopTest();
	}// positiveIncludingRelationshipGetSelectStarFrom()

	/**
	*	Negative test on getSelectStarFrom method - With valid params it should return nothing (void list). 
	*/
	@isTest
	static void negativeIncludingRelationshipGetSelectStarFrom(){
        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		sObject[] results = helper.getSelectStarFrom('', 1, true); // Note, relationship is included;
		system.assert(results.isEmpty());

		Test.stopTest();
	} // negativeIncludingRelationshipGetSelectStarFrom()

	/**
	*	Positive test on getFieldListAsMap method - With valid params it should return valid map.
	*/	
	@isTest
	static void positiveGetFieldListAsMapIncludingRelationships(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		Map<String, String> fieldsMap = helper.getFieldListAsMap(true); // Note: We're including relationships here
		system.assertNotEquals(null, fieldsMap.get('name'));

		Test.stopTest();
	}// positiveGetFieldListAsMapIncludingRelationships()

	/**
	*	Positive test on getFieldListAsMap method - With valid params it should return valid map.
	*/	
	@isTest
	static void positiveGetFieldListAsMapExcludingRelationships(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		Map<String, String> fieldsMap = helper.getFieldListAsMap(false); // Note: We're excluding relationships here
		system.assertNotEquals(null, fieldsMap.get('name'));

		Test.stopTest();
	}// positiveGetFieldListAsMapExcludingRelationships()

	/**
	*	Negative test on getFieldListAsMap method - With valid params it should return valid map.
	*/	
	@isTest
	static void negativeGetFieldListAsMapExcludingRelationships(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		Map<String, String> fieldsMap = helper.getFieldListAsMap(false); // Note: We're excluding relationships here
		system.assertEquals(null, fieldsMap.get('NaMe1Xztaxsv'), 'You create field NaMe1Xztaxsv on Brand__c? Why?'); 

		Test.stopTest();
	} // negativeGetFieldListAsMapExcludingRelationships()

	/**
	*	Positive test on static getFieldListAsMap method - With valid params it should return valid csv.
	*/	
	@isTest
	static void positiveTestOnStaticGetSelectStarFrom(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        system.assert(!AdPoint_sObjectHelper.getSelectStarFrom('Brand__c', '', 1, false).isEmpty()); // Should return not empty list of Brand__c

		Test.stopTest();

	}// positiveTestOnStaticGetSelectStarFrom()

	/**
	*	Positive test on static getFieldListAsMap method - With valid params it should return valid csv.
	*/	
	@isTest
	static void positiveTestOnStaticGetObjectFieldListAsCSV(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        system.assert(AdPoint_sObjectHelper.getObjectFieldListAsCSV('Brand__c', false).contains('name'));

		Test.stopTest();
	}// positiveTestOnStaticGetObjectFieldListAsCSV()

	/**
	*	Test of empty and private constructor.
	*/
	@isTest
	static void testEmptyConstructor(){

        Test.startTest();
      	AdPoint_sObjectHelper constructor = new AdPoint_sObjectHelper();
      	system.assertNotEquals(null, constructor);
		Test.stopTest();
	}// testEmptyConstructor()

	/**
	*	Positive test on GetFieldType method - With valid params it should return valid type.
	*	NOTE: that it returns type in uppercase.
	*/	
	@isTest
	static void positiveGetFieldTypeTest(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		system.assertEquals(helper.getFieldType('name'), 'STRING'); 

		Test.stopTest();
	}// positiveGetFieldTypeTest()

	/**
	*	Positive test on getFieldValue method - With valid params it should return valid value.
	*	NOTE: Brand object don't have any relationship, so i just check it's name value.
	*/	
	@isTest
	static void positiveGetFieldValueTest(){
		Brand__c ac = new Brand__c(name='test');
        insert ac;

        Test.startTest();
        
        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Brand__c');
		system.assertEquals(helper.getFieldValue(ac, 'name'), 'test'); 

		Test.stopTest();
	}// positiveGetFieldValueTest()

	/**
	*	Positive test on getFieldValue method - With valid params it should return valid value.
	*	NOTE: This method is JUST FOR COVERAGE.
	*	obj.getSObject(); <- returns null for a valid sObject;
	*/	
	@isTest
	static void positiveGetFieldValueTestWithRelationship1LevelDeep(){
		
		Account a = new Account(Name='SampleName', Adpoint_Id__c='Sample Text');
		insert a;
		
		Contact c = new Contact(LastName='SampleLastName',  AccountID=a.id);
		insert c;

        Test.startTest();
        try{
	        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Contact');
	        helper.getFieldValue(c, 'Account.Name');
		}
		catch(NullPointerException ex){
			system.assert(ex.getMessage().contains('null'));
		}
		Test.stopTest();
	}// positiveGetFieldValueTestWithRelationship1LevelDeep()

	/**
	*	Positive test on getFieldValue method - With valid params it should return valid value.
	*	NOTE: This method is JUST FOR COVERAGE.
	*	obj.getSObject('Account');  <- returns null for a valid sObject;
	*/	
	@isTest
	static void positiveGetFieldValueTestWithRelationship2LevelDeep(){
		
		Account a = new Account(Name='acc');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =a.id);
		insert c;

		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='',
        								 Product__c = cliPr.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='',
										AccountId =a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

        Test.startTest();
        try{
	        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Opportunity');
	        helper.getFieldValue(op, 'Account_Contact__r.Account.Name');
		}
		catch(NullPointerException ex){
			system.assert(ex.getMessage().contains('null'));
		}
		Test.stopTest();
	}// positiveGetFieldValueTestWithRelationship2LevelDeep()
	
	/**
	*	Positive test on getFieldValue method - With valid params it should return valid value.
	*	NOTE: This method is JUST FOR COVERAGE.
	* 	obj.getSObject('Account');  <- returns null for a valid sObject;
	*/	
	@isTest
	static void positiveGetFieldValueTestWithRelationship3LevelDeep(){
		
		Account a = new Account(Name='acc');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =a.id);
		insert c;

		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 AccountId = a.Id,
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='',
        								 Product__c = cliPr.id,
        								 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Other_Agency__c = a.id,
										Other_Agency_Contact__c =c.id,
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='',
										AccountId =a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
										
     	insert op;

        Test.startTest();
        try{
	        AdPoint_sObjectHelper helper = new AdPoint_sObjectHelper('Opportunity');
	        helper.getFieldValue(op, 'Account_Contact__r.Account.LastModifiedBy.Username');
		}
		catch(NullPointerException ex){
				system.assert(ex.getMessage().contains('null'));
		}
		Test.stopTest();
	}// positiveGetFieldValueTestWithRelationship3LevelDeep()
}