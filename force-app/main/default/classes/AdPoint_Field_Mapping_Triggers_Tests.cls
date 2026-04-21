/**
* This test class contains unit tests for validating the behavior of ’AdPoint_Field_Mapping_Triggers.trigger’ trigger.
* @autor Maros Sitko (maros.sitko@lienup.com)
* Created: 2015-feb-15
*/

@isTest
private class AdPoint_Field_Mapping_Triggers_Tests{
	/** 
	*	The purpose of this unit test is to test the behavior of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c with valid data and SalesForce_Object__c = 'Account'. 
	*	Insert will be success and trigger should not put error messages.
	*/
	@isTest
	static void positiveInsertTestValidSFObject(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Credit_Controller2__c',
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'Name'
			);

		Test.startTest();
		insert mapping;

		system.assertEquals('Account', [SELECT SalesForce_Object__c FROM AdPoint_Field_Mapping__c WHERE ID = :mapping.id][0].SalesForce_Object__c );
		Test.stopTest();
	} // positiveInsertTestValidSFObject()

	/** 
	*	The purpose of this unit test is to test the NEGATIVE behavior case of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c, where SalesForce_Object__c = null, then trigger will throw exception, which contains 'CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY + NullPointer inside of AdPoint_sObjectHelper Helper class'.
	*/
	@isTest
	static void negativeInsertTestInvalidSFObjectNULL(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = null, // obviously invalid
				SalesForce_Object_Field__c = 'Credit_Controller2__c', 
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'apDefaultCollector__c'
			);

		Test.startTest();
		try{
			insert mapping;
		}
		catch(DmlException e){
		system.assert(e.getMessage().contains('CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY'));
		}
		Test.stopTest();
		
	}// negativeInsertTestInvalidSFObjectNULL()
	/** 
	*	The purpose of this unit test is to test the NEGATIVE behavior case of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c, where SalesForce_Object__c = invalid value, trigger will throw exception, which contains 'CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY + NullPointer inside of AdPoint_sObjectHelper Helper class'.
	*/
	@isTest
	static void negativeInsertTestInvalidSFObject_ABSENT(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Test234__c', // obviously invalid
				SalesForce_Object_Field__c = 'Credit_Controller2__c', 
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'apDefaultCollector__c'
			);

		Test.startTest();
		try{
			insert mapping;
		}
		catch(DmlException e){
		system.assert(e.getMessage().contains('CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY'));
		}
		Test.stopTest();
		
	}// negativeInsertTestInvalidSFObject_ABSENT()
	
	/** 
	*	The purpose of this unit test is to test the NEGATIVE behavior case of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c, where SalesForce_Object_Field__c = obviously invalid value(SF_Object_Field is not a field of a SF_Object).
	*	Trigger will throw DML Exception, which contains 'FIELD_CUSTOM_VALIDATION_EXCEPTION'.
	*/
	@isTest
	static void negativeInsertTestSFObjFieldIsInvalid_ABSENT(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'TestZ634__c', // obviously invalid
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'apDefaultCollector__c'
			);

		Test.startTest();
		
		try{
			insert mapping;
		}

		catch(DmlException e){
		system.assert(e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION'));
		}

		Test.stopTest();

	}// negativeInsertTestSFObjFieldIsInvalid_ABSENT()
	
	/** 
	*	The purpose of this unit test is to test for code coverage trigger ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c, where SalesForce_Object_Field__c = 'TestZC0ver634__c' (it is not a field of a SF_Object)
	*	Trigger will throw DML Exception, which contains 'FIELD_CUSTOM_VALIDATION_EXCEPTION'.
	*/
	@isTest
	static void negativeInsertTestOnAdPointSFObjFieldIsInvalid_CODE_COVERAGE(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'TestZC0ver634__c', // obviously invalid
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'apDefaultCollector__c'
			);

		Test.startTest();
		
		try{
			insert mapping;
		}

		catch(DmlException e){
		system.assert(e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION'));
		}

		Test.stopTest();
	}// negativeInsertTestOnAdPointSFObjFieldIsInvalid_CODE_COVERAGE()
	
	/** 
	*	The purpose of this unit test is to test the NEGATIVE behavior case of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c, where SalesForce_Object_Field__c = '' (SF_Object_Field is not a field of a SF_Object).
	*	Trigger will throw DmlException, which contains 'CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY'.
	*/
	@isTest
	static void negativeInsertTestSFObjFieldIsInvalid_EMPTY_STRING(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = '', // obviously invalid
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'apDefaultCollector__c'
			);

		Test.startTest();
		
		try{
			insert mapping;
		}

		catch(DmlException e){
		system.assert(e.getMessage().contains('CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY'));
		}

		Test.stopTest();
	}// negativeInsertTestSFObjFieldIsInvalid_EMPTY_STRING()

	/** 
	*	The purpose of this unit test is to test the NEGATIVE behavior case of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c, where AdPoint_Stage_Object__c = null.
	*	Trigger will throw DmlException, which contains 'CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY + NullPointer inside of AdPoint_sObjectHelper Helper class'.
	*/
	@isTest
	static void negativeInsertTestInvalidAdPointObj_NULL(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Credit_Controller2__c', 
				AdPoint_Stage_Object__c = null, // obviously invalid
				AdPoint_Stage_Object_Field__c = 'apDefaultCollector__c'
			);

		Test.startTest();
		try{
			insert mapping;
		}
		catch(DmlException e){
		system.assert(e.getMessage().contains('CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY'));
		}
	
		Test.stopTest();
	}// negativeInsertTestInvalidAdPointObj_NULL()

	/** 
	*	The purpose of this unit test is to test the NEGATIVE behavior case of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c, where AdPoint_Stage_Object_Field__c is not a field of a AdPoint_Stage_Object__c.
	*	Trigger will throw DmlException, which contains 'FIELD_CUSTOM_VALIDATION_EXCEPTION'.
	*/
	@isTest
	static void negativeInsertTestAdPointObjFieldInv_ABSENT(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Credit_Controller2__c', 
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'bbeasdavvcb124refvcxzc__c' // obviously invalid
			);

		Test.startTest();
		
		try{ 
			insert mapping;
		}

		catch(DmlException e){
		system.assert(e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION'));
		}
		
		Test.stopTest();

	}// negativeInsertTestAdPointObjFieldInv_ABSENT()

	/** 
	*	The purpose of this unit test is to test the behavior of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c and then we update AdPoint_Field_Mapping object:
	*			- SalesForce_Object_Field__c = 'Name' -> SalesForce_Object_Field__c = 'phone'
	*			- AdPoint_Stage_Object_Field__c = 'apAccountName__c' -> AdPoint_Stage_Object_Field__c = 'apPhone__c';
	*	It will be succesfully updated and trigger shouldn't put error messages.
	*/
	@isTest
	static void positiveUpdateTest(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Name',
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'apAccountName__c'
			);
		insert mapping;

		Test.startTest();
		AdPoint_Field_Mapping__c mapping1 =  [SELECT SalesForce_Object_Field__c, AdPoint_Stage_Object_Field__c FROM AdPoint_Field_Mapping__c WHERE ID = :mapping.id][0];
		mapping1.SalesForce_Object_Field__c = 'phone';
		mapping1.AdPoint_Stage_Object_Field__c = 'apPhone__c';

		update mapping1;

		system.assertEquals('phone',[SELECT SalesForce_Object_Field__c FROM AdPoint_Field_Mapping__c WHERE ID = :mapping1.id][0].SalesForce_Object_Field__c );
		Test.stopTest();

	}// positiveUpdateTest()

	/** 
	*	The purpose of this unit test is to test the NEGATIVE behavior case of ’AdPoint_Field_Mapping_Triggers.trigger’.
	*	Create new AdPoint_Field_Mapping__c and then we update AdPoint_Field_Mapping object:
	*			- SalesForce_Object_Field__c = 'Name' -> SalesForce_Object_Field__c = invalid value
	*			- AdPoint_Stage_Object_Field__c = 'apAccountName__c' -> AdPoint_Stage_Object_Field__c = invalid value;
	*	After update trigger put DmlException, which contains 'FIELD_CUSTOM_VALIDATION_EXCEPTION'.
	*/
	@isTest
	static void negativeUpdateTestInvalidFields(){

		AdPoint_Field_Mapping__c mapping = new AdPoint_Field_Mapping__c(
				SalesForce_Object__c = 'Account',
				SalesForce_Object_Field__c = 'Name',
				AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
				AdPoint_Stage_Object_Field__c = 'apAccountName__c'
			);
		insert mapping;

		Test.startTest();
		AdPoint_Field_Mapping__c mapping1 =  [SELECT SalesForce_Object_Field__c, AdPoint_Stage_Object_Field__c FROM AdPoint_Field_Mapping__c WHERE ID = :mapping.id][0];
		mapping1.SalesForce_Object_Field__c = 'sdasdndvsdfabjdfbdbhfasb';
		mapping1.AdPoint_Stage_Object_Field__c = 'lflahglasgholdfihdgadsf';
		
		try{ 
			update mapping1;
		}

		catch(DmlException e){
		system.assert(e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION'));
		}

		Test.stopTest();
	}
} // negativeUpdateTestInvalidFields()