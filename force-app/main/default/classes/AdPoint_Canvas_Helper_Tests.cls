/**
* This class contains unit tests for validating the behavior of ‘AdPoint_Canvas_Helper.cls’ class.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: February 10, 2015
*/

@isTest public class AdPoint_Canvas_Helper_Tests{
	
	
	/** 
	*	This test method verifies, that method getPatter() always return a valid string.
	*	Scenarios with expectations:
	*   	- If patterNumber = 0, method getPatter() will be return string 'Display'. 
	* 		- If patterNumber = 1, method getPatter() will be return string 'Classified'.
	* 		- If patterNumber = 2, method getPatter() will be return string 'Digital'.
	* 		- If patterNumber = 3, method getPatter() will be return string 'Radio'.
	* 		- If patterNumber = 4, method getPatter() will be return string 'TV'.
	* 		- If patterNumber = 5, method getPatter() will be return string 'Insert'.
	* 		- If patterNumber = 15 (patterNumber > 5), method getPatter() will be return null.
	*/
	@isTest static void testGetPatterName(){
		 
    	
		system.debug(loggingLevel.Error, 'SOQL testGetPatterName() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
		
		// patterNumber = 0 method getPatter() will be return string 'Display'
		system.assertEquals('Display', AdPoint_Canvas_Helper.getPatterName(0), 'Method AdPoint_Canvas_Helper.getPatterName() did not return valid string');	
		// patterNumber = 1 method getPatter() will be return string 'Classified'
		system.assertEquals('Classified', AdPoint_Canvas_Helper.getPatterName(1), 'Method AdPoint_Canvas_Helper.getPatterName() did not return valid string');
		// patterNumber = 2 method getPatter() will be return string 'Digital'
		system.assertEquals('Digital', AdPoint_Canvas_Helper.getPatterName(2), 'Method AdPoint_Canvas_Helper.getPatterName() did not return valid string');
		// patterNumber = 3 method getPatter() will be return string 'Radio'
		system.assertEquals('Radio', AdPoint_Canvas_Helper.getPatterName(3), 'Method AdPoint_Canvas_Helper.getPatterName() did not return valid string');
		// patterNumber = 4 method getPatter() will be return string 'TV'
		system.assertEquals('TV', AdPoint_Canvas_Helper.getPatterName(4), 'Method AdPoint_Canvas_Helper.getPatterName() did not return valid string');
		// patterNumber = 5 method getPatter() will be return string 'Insert'
		system.assertEquals('Insert', AdPoint_Canvas_Helper.getPatterName(5), 'Method AdPoint_Canvas_Helper.getPatterName() did not return valid string');
		// patterNumber = 15 method getPatter() will be return null
		system.assertEquals(null,  AdPoint_Canvas_Helper.getPatterName(15), 'Method AdPoint_Canvas_Helper.getPatterName() did not return NULL');
		
		system.debug(loggingLevel.Error, 'SOQL testGetPatterName() BEFORE StopTest:' + limits.getQueries());
		Test.stopTest();
	}// testGetPatterName()

	/** 
	*	This test method verifies, that method AdPoint_Canvas_Helper.getConfirmedStatusId() return id of confirmed status for AdPoint.
	*	Scenario:
	*		- Call method AdPoint_Canvas_Helper.getConfirmedStatusId().
	*	Expectations:
	*		- Return id of confirmed status for adpoint.
	*/
	@isTest static void testGetConfirmedStatusId(){
    	
		system.debug(loggingLevel.Error, 'SOQL testGetConfirmedStatusId() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
		
		system.assertEquals('2', AdPoint_Canvas_Helper.getConfirmedStatusId(), 'Method AdPoint_Canvas_Helper.getConfirmedStatusId() did not return 2');	
		
		system.debug(loggingLevel.Error, 'SOQL testGetConfirmedStatusId() BEFORE StopTest:' + limits.getQueries());
		Test.stopTest();
	}// testGetConfirmedStatusId()

	/** 
	*	This test method verifies, that method AdPoint_Canvas_Helper.getAdpointCurrency() return correctly adpoint id of currency based on salesforce currency iso code.
	*	Scenarios and Expectations:
	*		- If currencyCode = 'BRL', method will return value adpoint id = !.
	*		- If currencyCode = 'CAD', method will return value adpoint id = 2.
	*		- If currencyCode = 'CLP', method will return value adpoint id = 3. 
	*		- If currencyCode = 'CZK', method will return value adpoint id = 4.
	*		- If currencyCode = 'DKK', method will return value adpoint id = 5.
	*		- If currencyCode = 'EUR', method will return value adpoint id = 6.
	*		- If currencyCode = 'SEK', method will return value adpoint id = 7.
	*		- If currencyCode = 'GBP', method will return value adpoint id = 8.
	*		- If currencyCode = 'HKD', method will return value adpoint id = 9. 
	*		- If currencyCode = 'HRK', method will return value adpoint id = 10.
	*		- If currencyCode = 'HUF', method will return value adpoint id = 11.
	*		- If currencyCode = 'KRW', method will return value adpoint id = 12.
	*		- If currencyCode = 'MXN', method will return value adpoint id = 13.
	*		- If currencyCode = 'PLN', method will return value adpoint id = 14.
	*		- If currencyCode = 'USD', method will return value adpoint id = 15.
	*		- If currencyCode = 'RUB', method will return value adpoint id = 16.
	*		- If currencyCode = 'GTQ', method will return value adpoint id = 17.
	*		- If currencyCode = 'COP', method will return value adpoint id = 18. 
	*		- If currencyCode = 'RMB', method will return value adpoint id = 19.
	*		- If currencyCode = 'NIO', method will return value adpoint id = 20.
	*		- If currencyCode = 'macka' (is not equal BRL OR CAD OR CLP OR CZK OR DKK OR EUR OR SEK OR GBP OR HKD OR HRK OR HUF OR KRW OR MXN
									     OR PLN OR USD OR RUB OR GTQ OR COP OR CNY OR NIO ), method will return adpoint id = 8.
	*/
	@isTest static void testGetAdpointCurrency(){
    	
		system.debug(loggingLevel.Error, 'SOQL testGetAdpointCurrency() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
		
		// currencyCode = 'BRL'
		system.assertEquals(1, AdPoint_Canvas_Helper.getAdpointCurrency('BRL'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'CAD'
		system.assertEquals(2, AdPoint_Canvas_Helper.getAdpointCurrency('CAD'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'CLP'
		system.assertEquals(3, AdPoint_Canvas_Helper.getAdpointCurrency('CLP'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'CZK'
		system.assertEquals(4, AdPoint_Canvas_Helper.getAdpointCurrency('CZK'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'DKK'
		system.assertEquals(5, AdPoint_Canvas_Helper.getAdpointCurrency('DKK'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'EUR'
		system.assertEquals(6, AdPoint_Canvas_Helper.getAdpointCurrency('EUR'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'SEK'
		system.assertEquals(7, AdPoint_Canvas_Helper.getAdpointCurrency('SEK'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'GBP'
		system.assertEquals(8, AdPoint_Canvas_Helper.getAdpointCurrency('GBP'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
	    // currencyCode = 'HKD'
		system.assertEquals(9, AdPoint_Canvas_Helper.getAdpointCurrency('HKD'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');
	    // currencyCode = 'HRK'
		system.assertEquals(10, AdPoint_Canvas_Helper.getAdpointCurrency('HRK'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'HUF'
		system.assertEquals(11, AdPoint_Canvas_Helper.getAdpointCurrency('HUF'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'KRW'
		system.assertEquals(12, AdPoint_Canvas_Helper.getAdpointCurrency('KRW'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'MXN'
		system.assertEquals(13, AdPoint_Canvas_Helper.getAdpointCurrency('MXN'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
	    // currencyCode = 'PLN'
		system.assertEquals(14, AdPoint_Canvas_Helper.getAdpointCurrency('PLN'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'USD'
		system.assertEquals(15, AdPoint_Canvas_Helper.getAdpointCurrency('USD'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'RUB'
		system.assertEquals(16, AdPoint_Canvas_Helper.getAdpointCurrency('RUB'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'GTQ'
		system.assertEquals(17, AdPoint_Canvas_Helper.getAdpointCurrency('GTQ'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
	    // currencyCode = 'COP'
		system.assertEquals(18, AdPoint_Canvas_Helper.getAdpointCurrency('COP'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'CNY'
		system.assertEquals(19, AdPoint_Canvas_Helper.getAdpointCurrency('CNY'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'NIO'
		system.assertEquals(20, AdPoint_Canvas_Helper.getAdpointCurrency('NIO'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
		// currencyCode = 'macka'
		system.assertEquals(8, AdPoint_Canvas_Helper.getAdpointCurrency('macka'), 'Method AdPoint_Canvas_Helper.getAdpointCurrency() did not return correctly AdPoint id');	
	
		system.debug(loggingLevel.Error, 'SOQL testGetAdpointCurrency() BEFORE StopTest:' + limits.getQueries());
		Test.StopTest();
	}// testGetAdpointCurrency()

	/** 
	*	This test method verifies, that method AdPoint_Canvas_Helper.deserializeJSON() return NULL, if JSON string is empty.
	*	Scenario:
	*		- Create empty JSON string.
	*	Expectations:
	*		- Method AdPoint_Canvas_Helper.deserializeJSON() will return NULL.
	*/
	@isTest static void testDeserializeVoidJSONReturnsNull(){
    
		system.debug(loggingLevel.Error, 'SOQL testDeserializeVoidJSONReturnsNull() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
		
		system.assertEquals(null, AdPoint_Canvas_Helper.deserializeJSON('[]'), 'Method deserializeJSON() did not return NULL');	
		
		system.debug(loggingLevel.Error, 'SOQL testDeserializeVoidJSONReturnsNull() BEFORE StopTest:' + limits.getQueries());
		Test.stopTest();
	}// testDeserializeVoidJSONReturnsNull()

	/** 
	*	This test method verifies, that method AdPoint_Canvas_Helper.deserializeJSON() return valid result from JSON's string.
	*	Scenario:
	*		- Create one JSON string with one value.
	*	Expectations:
	*		- Method AdPoint_Canvas_Helper.deserializeJSON() will return valid result.
	*/
	@isTest static void testDeserializeNonVoidJSONReturnsNotNull(){
    
		system.debug(loggingLevel.Error, 'SOQL testDeserializeNonVoidJSONReturnsNotNull() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
		
		// Create JSON string
		string json = '[{"Test": 0}]';
		list<map<String, Object>> result = AdPoint_Canvas_Helper.deserializeJSON(json);
		
		system.assertNotEquals(null, AdPoint_Canvas_Helper.deserializeJSON(json), 'Method AdPoint_Canvas_Helper.deserializeJSON() return NULL');
		system.assertEquals(0, result[0].get('test'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result');
		
		system.debug(loggingLevel.Error, 'SOQL testDeserializeNonVoidJSONReturnsNotNull() BEFORE StopTest:' + limits.getQueries());
		Test.stopTest();
	}// testDeserializeNonVoidJSONReturnsNotNull()
	
	/** 
	*	This test method verifies, that method AdPoint_Canvas_Helper.deserializeJSON() will parse correctly and return valid result from JSON's string.
	*	Scenario:
	*		1. create JSON with one string.
	*		2. create JSON with three strings.
	*		3. create JSON with error in string.
	*	Expectations:
	*		1. method AdPoint_Canvas_Helper.deserializeJSON() will parse correctly and return valid result from JSON's string.
	*		2. method AdPoint_Canvas_Helper.deserializeJSON() will parse correctly and return valid result from JSON's string.
	*		3. method AdPoint_Canvas_Helper.deserializeJSON() will parse correctly in spite of error in JSON's string.
	*/
	@isTest static void testDeserializeJSONReturnsTest2(){
    
		system.debug(loggingLevel.Error, 'SOQL testDeserializeJSONReturnsTest2() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
	
		// 1. Create JSON with one string 	
		string myJson = '[{"TestInteger":0, "testString":"LKJH","PublDate":"2015-07-18","SpecialCharacter":"`!@#$%^&*()_?;\'"}]'; 
		list<map<String, Object>> result = AdPoint_Canvas_Helper.deserializeJSON(myJson);
	
		system.assertEquals(1, result.size(), 'JSON was not parsed correctly');
		system.assertEquals(0, result[0].get('testinteger'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result');
		system.assertEquals('LKJH', result[0].get('teststring'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result');
		system.assertEquals('2015-07-18', result[0].get('publdate'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result');
		system.assertEquals('`!@#$%^&*()_?;\'', result[0].get('specialcharacter'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result');
	 
		// 2. Create JSON with three strings 
		myJson = '[{"TestString1": "testString1"},{"TestString2": "testString2"},{"TestString3": "testString3"}]'; 
		result = AdPoint_Canvas_Helper.deserializeJSON(myJson);
	
		system.assertEquals(3, result.size(), 'JSON was not parsed correctly');
		system.assertEquals('testString1', result[0].get('teststring1'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result from string 1');
		system.assertEquals('testString2', result[1].get('teststring2'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result from string 2');
		system.assertEquals('testString3', result[2].get('teststring3'), 'JSON was not parsed correctly and method AdPoint_Canvas_Helper.deserializeJSON() did not return correctly result from string 3');
	
		// 3. Create JSON with error in string
		myJson = '[{"TestInteger":0 "testString":"LKJH","PublDate":"2015-07-18","SpecialCharacter":"`!@#$%^&*()_?;\'"}]';
	
		boolean containsErr = false;
			try {	
				result = AdPoint_Canvas_Helper.deserializeJSON(myJson);
				} catch (Exception ex){
					containsErr = true;
					}
		system.assertEquals(true, containsErr, 'JSON was parsed correctly in spite of there was error');
	
		system.debug(loggingLevel.Error, 'SOQL testDeserializeJSONReturnsTest2() BEFORE StopTest:' + limits.getQueries());
		Test.stopTest();
	} // testDeserializeJSONReturnsTest2()
	
	/** 
	*	This test method verifies, that method AdPoint_Canvas_Helper.addErrorLog() correctly create field Adpoint_Canvas_Error__c.
	*	Scenario: 
	*		- Create ErrorLog.
	*	Expectations:
	*		- Method AdPoint_Canvas_Helper.addErrorLog() will fill correctly field Adpoint_Canvas_Error__c.
	*/
	@isTest
	static void testAddErrorLog(){
    
		system.debug(loggingLevel.Error, 'SOQL testAddErrorLog() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();

		AdPoint_Canvas_Helper.addErrorLog('Opportunity', '', 'test', '674', 'message', 'respone', 'URL');
		Adpoint_Canvas_Error__c error = [SELECT AdPoint_Id__c, Object_Type__c, AdPoint_Process_Name__c,json__c   
											FROM Adpoint_Canvas_Error__c 
												WHERE AdPoint_Id__c='674'][0];	
												
		system.assertEquals(error.Object_Type__c, Label.opp, 'Object_Type__c is missing in Adpoint_Canvas_Error__c');
		system.assertEquals(error.AdPoint_Id__c, '674', 'AdPoint_Id__c is missing in Adpoint_Canvas_Error__c');
		system.assertEquals(error.AdPoint_Process_Name__c, 'test', 'AdPoint_Process_Name__c is missing in Adpoint_Canvas_Error__c');
		system.assertEquals(error.json__c, 'respone', 'json__c is missing in Adpoint_Canvas_Error__c');
		
		system.debug(loggingLevel.Error, 'SOQL testAddErrorLog() BEFORE StopTest:' + limits.getQueries());
		Test.stopTest();
	}// estAddErrorLog()

	/** 
	*	This test method contains unit tests for validating the behavior of CreateQuickBookOpp(), where configuration:
	*	Scenario:
	*		1. Create account with name = 'not create quick book test'.
	*		2. Create account with name not equals to 'not create quick book test'.
	*		3. Create and Insert quick book opportunity which is releated to Account.
	*	Expectations:
	*		1. Quick book Opportunity will not be created and method will return null.
	*		2. Quick book Opportunity will be created and method will not return null.
	*		3. Quick book Opportunity will be created and method will return null.
	*/
	@isTest
	static void testCreateQuickBookOppWithNullParams(){
    
		system.debug(loggingLevel.Error, 'SOQL testCreateQuickBookOppWithNullParams() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
	
		// 1. Create Account with Name='not create quick book test'
		Account acc = new Account(Name='not create quick book test');
		insert acc; //2016-Oct-21 Alzbeta Sarnikova: added line
		system.assertEquals(null, AdPoint_Canvas_Helper.CreateQuickBookOpp(acc,null), 'Method CreateQuickBookOpp() did not return NULL');
	
		// 2. Create Account		
		Account a = new Account(Name='testJ');
		insert a;
		
		//2016-Oct-21 Alzbeta Sarnikova: added
		//Create Contact
		Contact c = new Contact(LastName='test', Adpoint_Temporary_Not_sync__c = true, AccountId = a.id, FirstName='test', Salutation='Mr.', Fax='515151', MobilePhone='+99999999999', Email='test@test.com');
		insert c;
		
		Id quickBookOppId = AdPoint_Canvas_Helper.CreateQuickBookOpp(a,c.id);	
		system.assertNotEquals(null, quickBookOppId, 'Method CreateQuickBookOpp() did return NULL' );
		//Id quickBookOppId = AdPoint_Canvas_Helper.CreateQuickBookOpp(a,c.id);
		/*Opportunity res = [SELECT Id, Adpoint_Never_Sync__c, Is_Quick_Book_Opp__c, Account_Contact__c 
							FROM Opportunity 
								WHERE AccountId =: a.id];
								
		system.assertEquals(true, res.Adpoint_Never_Sync__c);
		system.assertEquals(true, res.Is_Quick_Book_Opp__c);
		system.assertEquals(null, res.Account_Contact__c);*/
	
	
		// 3. Create Quick book opportunity which is releated to Account		
		Opportunity quickBookOpp = new Opportunity(
				Name = a.Name + ' - Quick Booking',
				AccountId = a.Id,
				StageName = 'Closed Won',
				CloseDate = Date.Today(),
				Account_Contact__c = c.id,
				AdPoint_Never_Sync__c = true,
				Is_Quick_Book_Opp__c = true
				//Type = 'PC'
			);
		insert quickBookOpp;
			
		for (Opportunity resul : [SELECT Id, Adpoint_Never_Sync__c, Is_Quick_Book_Opp__c, Account_Contact__c, StageName 
									FROM Opportunity 
										WHERE AccountId = : a.id]){
			system.debug(loggingLevel.ERROR, resul);
			system.assertEquals(true, resul.Adpoint_Never_Sync__c);
			system.assertEquals(true, resul.Is_Quick_Book_Opp__c);
			system.assertEquals(c.id, resul.Account_Contact__c);
			//system.assertEquals('Closed Won', resul.StageName);
		}
		system.assertNotEquals(quickBookOppId, AdPoint_Canvas_Helper.CreateQuickBookOpp(a,c.id), 'Method CreateQuickBookOpp() did not return NULL');
		//system.assertEquals(null, AdPoint_Canvas_Helper.CreateQuickBookOpp(a,c.id), 'Method CreateQuickBookOpp() did not return NULL');
		
		system.debug(loggingLevel.Error, 'SOQL testCreateQuickBookOppWithNullParams() BEFORE StopTest:' + limits.getQueries());
		Test.stopTest();
	}// testCreateQuickBookOppWithNullParams()

	/** 
	*	This test method verifies, that ImmediateCreateContact updates field Adpoint_Sync_Due__c to true and will create new Contact before synchronisation.
	*	Method contains web service.
	*		Configuration: 
	*			- Valid Account.
	* 			- Contact which is releated to Account and Adpoint_Temporary_Not_sync__c = true.
	*       Expectations:
	*			- Contact will be created in AdPoint enviroment and after synchronisation Adpoint_Temporary_Not_sync__c will be set to false.
	*/

	@isTest
	static void testImmediateCreateContactWithValidParams(){
		AdPoint_Configuration__c conf = new AdPoint_Configuration__c(
					Name = 'AdpointConfiguration',
					Service_Base_URL__c  = 'http://www.example.com',
					UI_Integration_Base_URL__c = 'test.xxx.yyyy.me',
					Sync_Acc_Service_URL__c = 'test.xxx.zzzz.me',
					Booking_Service_URL__c = 'test.xxx.aaaa.me',
					Email_Diagnostic_Address__c = 'test@example.com',
					Email_Diagnostic__c = true,
					Self_Service_Account_RecordType_Id__c = 'SSARTId',
					Self_Service_Contact_RecordType_Id__c = 'ssCRTid',
					Inbound_Sync_Enabled__c = false,	
					Booking_Service_User__c = 'bookuSettuserc',
					Booking_Service_Password__c = 'pass3456',
					Service_Account_Name__c = 'servACCname',
					Default_New_Ad_Status__c = 7,
					Accounts_Per_Batch__c = 10,
					SFBookingSvcProxy_AdpointID__c = '12443');
    	insert conf;
		
		Account a = new Account(Name='test', AdPoint_Id__c='674');
		insert a;

		Contact c = new Contact(LastName='test', Adpoint_Temporary_Not_sync__c = true, AccountId = a.id, FirstName='test', Salutation='Mr.', Fax='515151', MobilePhone='+80054531231', Email='test@test.com');
		insert c;
		
		// Select from DB and check Adpoint_Sync_due__c and Adpoint_Temporary_Not_sync__c
		Account acc = [select Adpoint_Sync_due__c, id, Account.Name 
							from Account 
								where id =: a.id];
								
		system.assertEquals(false,acc.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
				
		Contact con = [select Adpoint_Temporary_Not_sync__c, id, Account.Name 
							from Contact 
								where id =: c.id];
								
		system.assertEquals(true,con.Adpoint_Temporary_Not_sync__c,'Contact have false in Adpoint_Temporary_Not_sync__c.');
		
		Blob headerValue = Blob.valueOf(conf.Booking_Service_User__c + ':' + conf.Booking_Service_Password__c);
		String hash  = 'Basic ' + EncodingUtil.base64Encode(headerValue);
				
		system.assertEquals(hash,AdPoint_Settings.getBookingServiceUserPasswordHash()); 
		
		system.debug(loggingLevel.Error, 'SOQL testImmediateCreateContactWithValidParams() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
		
		// Set Mockup
		Test.setMock(WebServiceMock.class, new AdPoint_SangSync_MockImplCon());
		
		AdPoint_Canvas_Helper.ImmediateCreateContact(c.id);
		
		// Select from DB and check Adpoint_Sync_due__c and Adpoint_Temporary_Not_sync__c
		acc = [select Adpoint_Sync_due__c, id, Account.Name from Account where id =: a.id];
		system.assertEquals(false,acc.Adpoint_Sync_due__c,'Account have false in Adpoint_Sync_due__c.');
				
		con = [select Adpoint_Temporary_Not_sync__c, id, Account.Name, Adpoint_id__c from Contact where id =: c.id];
		system.assertEquals(false,con.Adpoint_Temporary_Not_sync__c,'Contact have false in Adpoint_Temporary_Not_sync__c.');
	
		//Check Ids
		system.assertEquals(con.Adpoint_id__c,'1234','Ids are not same');

		system.debug(loggingLevel.Error, 'SOQL testImmediateCreateContactWithValidParams() BEFORE StartTest:' + limits.getQueries());
		Test.stopTest();
	}// testImmediateCreateContactWithValidParams()
	
	/** 
	*	This test method verifies, that method Adpoint_Canvas_Helper.isNumber() correctly identify string.
	*		Configuration:
	*			- Create string. 
	*		Scenario:
	*			1. Create string with different values with delimiter (:).
	*			2. Create string with only numbers.
	*			3. Create string with delimiter (:).
	*			4. Create string with delimiter (.).
	*		Expectations:
	*			1. Method correctly identify string, which was create and return false.
	*			2. Method correctly identify number, which was create and return true.
	*			3. Method correctly identify string, which was create and return false.
	*			4. Method correctly identify string, which was create and return false.
	*/
	@isTest
	static void testIsNumber(){
    
		system.debug(loggingLevel.Error, 'SOQL testIsNumber() BEFORE StartTest:' + limits.getQueries());
		Test.startTest();
		
		// 1. Create string with different values with delimiter (:)
		string myStr = 'ws456f:ghj4:';
		system.assertEquals(false,Adpoint_Canvas_Helper.isNumber(myStr), 'Method did not identify string correctly'); 
		
		// 2. Create string with only numbers
		string myStr2 = '3444';
		system.assertEquals(true,Adpoint_Canvas_Helper.isNumber(myStr2), 'Method did not identify number correctly'); 
		
		// 3. Create string with delimiter (:)
		string myStr3 = '3444:23345699992';
		system.assertEquals(false,Adpoint_Canvas_Helper.isNumber(myStr3), 'Method did not identify string correctly'); 
		
		// 4. Create string with delimiter (.)
		string myStr4 = '3444.23345699992';
		system.assertEquals(false,Adpoint_Canvas_Helper.isNumber(myStr4), 'Method did not identify string correctly'); 
		
		
		system.debug(loggingLevel.Error, 'SOQL testIsNumber() BEFORE StartTest:' + limits.getQueries());
		Test.stopTest();
	}// testIsNumber()
}