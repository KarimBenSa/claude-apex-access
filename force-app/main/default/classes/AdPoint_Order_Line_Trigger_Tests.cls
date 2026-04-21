/**
* This class contains unit tests for validating the behavior of
* ’AdPoint_Order_Line_Trigger.trigger’ trigger.
* @autor Maros Sitko (maros.sitko@lineup.com)
* Created: 2015-feb-10
* Changed:
*		2015-jun-08 – updated test data object (AdPoint_Order_Line__c) in test method positiveUpdateTestOnAdPoint_Order_Line_trigger() 
*					  changed to Ad_Type__c = 'Online' in order to cover if statement conditional(Adpoint is using Online, but in Salesforce we use Digital)
*
*/

@isTest
private class AdPoint_Order_Line_Trigger_Tests {
	 
	/** 
	*	Positive test on trigger - if we create AdPoint_Order_Line with null AdPoint_Order__c and null Opportunity
	*	But with valid AdPoint_Order_Header, that is set as a AdPoint_parent_order_id__c
	*	Trigger should set Opportunity__c and  AdPoint_Order__c to a valid values
	*/
	@isTest
	static void positiveInsertTestOnAdPoint_Order_Line_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						Account__c = a.id,
						Opportunity__c = AdPoint_Canvas_Helper.CreateQuickBookOpp(a, c.id),
						AdPoint_Id__c = '9473',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		insert tempOrder;
		
		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c(
	                AdPoint_Id__c = '94', 
	                AdPoint_parent_order_id__c = '9473',
	                Ad_Type__c = 'Display',
                	Ad_Name__c = 'testxad12343',
	                Ad_Status__c = 'Status',
	                Ad_Size__c = 'CW - CD - 16thPH',
	                Agency_Gross__c = double.valueOf(0),
	                Ends_On__c = null,
	                Gross_Price__c = double.valueOf(102),
	                Edition__c = 'Cycling Monthly',
	                Material__c = 'testad12343',
	                Publication__c = 'test issue', 
	                Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
	                Net_Price__c = double.valueOf(102),
	                Sales_Package__c = 'Accessories',
                	Section__c = 'Accessories',
	                Starts_On__c = null,
                	Account__c = a.id
	            );
		insert ad;
		Test.startTest();
		system.assertEquals(tempOrder.Opportunity__c, [SELECT Opportunity__c FROM AdPoint_Order_Line__c WHERE ID = :ad.id][0].Opportunity__c);
		system.assertEquals(tempOrder.id, [SELECT AdPoint_Order__c FROM AdPoint_Order_Line__c WHERE ID = :ad.id][0].AdPoint_Order__c);
		Test.stopTest();
	}
	

	/**
	*	Negative test on trigger - if we create AdPoint_Order_Line ith null AdPoint_Order__c and null Opportunity
	*	But with invalid AdPoint_Order_Header
	*	We will catch the exception: REQUIRED_FIELD_MISSING (Order or Opp)
	*/
	@isTest
	static void negativeInsertTestOnAdPoint_Order_Line_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						Account__c = a.id,
						Opportunity__c = AdPoint_Canvas_Helper.CreateQuickBookOpp(a, c.id),
						AdPoint_Id__c = '9473',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		insert tempOrder;
		
		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c(
	                AdPoint_Id__c = '94', 
	                AdPoint_parent_order_id__c = '9472', // the difference, wrong parent_id
	                Ad_Type__c = 'Display',
                	Ad_Name__c = 'testxad12343',
	                Ad_Status__c = 'Status',
	                Ad_Size__c = 'CW - CD - 16thPH',
	                Agency_Gross__c = double.valueOf(0),
	                Ends_On__c = null,
	                Gross_Price__c = double.valueOf(102),
	                Edition__c = 'Cycling Monthly',
	                Material__c = 'testad12343',
	                Publication__c = 'test issue', 
	                Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
	                Net_Price__c = double.valueOf(102),
	                Sales_Package__c = 'Accessories',
                	Section__c = 'Accessories',
	                Starts_On__c = null,
                	Account__c = a.id
	            );
		
		Test.startTest();
		
		try{
			insert ad;
		}
		catch(DmlException e){
		system.assert(e.getMessage().contains('REQUIRED_FIELD_MISSING'));
		}
		Test.stopTest();
	}

	/**
	*	Negative test on trigger - if we create 202 AdPoint_Order_Line ith null AdPoint_Order__c and null Opportunity
	*	But, with valid parent_id
	*	We will insert valid 202 entities of AdPoint_Id__c with not null AdPoint_Order__c and Opportunity
	*/
	@isTest
	static void bulkTestOnAdPoint_Order_Line_trigger(){
		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						Account__c = a.id,
						Opportunity__c = AdPoint_Canvas_Helper.CreateQuickBookOpp(a, c.id),
						AdPoint_Id__c = '9473',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		insert tempOrder;

		AdPoint_Order_Line__c ad;
		List<AdPoint_Order_Line__c> ads = new List<AdPoint_Order_Line__c>();

		for(Integer i = 0; i < 202; i++){
			ad = new AdPoint_Order_Line__c(
	                AdPoint_Id__c = String.valueof(i), 
	                AdPoint_parent_order_id__c = '9473', 
	                Ad_Type__c = 'Display',
                	Ad_Name__c = 'testxad12343',
	                Ad_Status__c = 'Status',
	                Ad_Size__c = 'CW - CD - 16thPH',
	                Agency_Gross__c = double.valueOf(0),
	                Ends_On__c = null,
	                Gross_Price__c = double.valueOf(102),
	                Edition__c = 'Cycling Monthly',
	                Material__c = 'testad12343',
	                Publication__c = 'test issue', 
	                Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
	                Net_Price__c = double.valueOf(102),
	                Sales_Package__c = 'Accessories',
                	Section__c = 'Accessories',
	                Starts_On__c = null,
                	Account__c = a.id
	            );
			ads.add(ad);
		}

		Test.startTest();
		
			insert ads;
			system.assertEquals(tempOrder.Opportunity__c, [SELECT Opportunity__c FROM AdPoint_Order_Line__c WHERE AdPoint_parent_order_id__c = :tempOrder.AdPoint_Id__c LIMIT 1][0].Opportunity__c);
			system.assertEquals(tempOrder.id, [SELECT AdPoint_Order__c FROM AdPoint_Order_Line__c WHERE AdPoint_parent_order_id__c = :tempOrder.AdPoint_Id__c LIMIT 1][0].AdPoint_Order__c);
			system.assertEquals(202, [SELECT Count() FROM AdPoint_Order_Line__c WHERE AdPoint_parent_order_id__c = :tempOrder.AdPoint_Id__c]);
		Test.stopTest();
	}
		
	/** 
	*	Positive test on trigger - if we update AdPoint_Order_Line with null AdPoint_Order__c and null Opportunity
	*	But with valid AdPoint_Order_Header, that is set as a AdPoint_parent_order_id__c
	*	Trigger should set Opportunity__c and  AdPoint_Order__c to a valid values
	*/
	@isTest
	static void positiveUpdateTestOnAdPoint_Order_Line_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						Account__c = a.id,
						Opportunity__c = AdPoint_Canvas_Helper.CreateQuickBookOpp(a, c.id),
						AdPoint_Id__c = '9473',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		insert tempOrder;
		
		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c(
	                AdPoint_Id__c = '94', 
	                AdPoint_parent_order_id__c = '9473',
	                Ad_Type__c = 'Online',    // changed from Display to Online 
                	Ad_Name__c = 'testxad12343',
	                Ad_Status__c = 'Status',
	                Ad_Size__c = 'CW - CD - 16thPH',
	                Agency_Gross__c = double.valueOf(0),
	                Ends_On__c = null,
	                Gross_Price__c = double.valueOf(102),
	                Edition__c = 'Cycling Monthly',
	                Material__c = 'testad12343',
	                Publication__c = 'test issue', 
	                Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
	                Net_Price__c = double.valueOf(102),
	                Sales_Package__c = 'Accessories',
                	Section__c = 'Accessories',
	                Starts_On__c = null,
                	Account__c = a.id
	            );
		insert ad;
		Test.startTest();

		AdPoint_Order_Line__c ad1 =  [SELECT Opportunity__c FROM AdPoint_Order_Line__c WHERE ID = :ad.id][0];
		ad1.Opportunity__c = null;
		
		update ad1;

		system.assertEquals(tempOrder.Opportunity__c, [SELECT Opportunity__c FROM AdPoint_Order_Line__c WHERE ID = :ad1.id][0].Opportunity__c);
		system.assertEquals(tempOrder.id, [SELECT AdPoint_Order__c FROM AdPoint_Order_Line__c WHERE ID = :ad1.id][0].AdPoint_Order__c);
		Test.stopTest();
	}

	/** 
	*	Positive test on trigger - if we update AdPoint_Order_Line with null AdPoint_Order__c and null Opportunity
	*	But with valid AdPoint_Order_Header, that is set as a AdPoint_parent_order_id__c
	*	Trigger should set Opportunity__c and  AdPoint_Order__c to a valid values
	*/
	@isTest
	static void negativeUpdateTestOnAdPoint_Order_Line_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='666');
		insert c;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						Account__c = a.id,
						Opportunity__c = AdPoint_Canvas_Helper.CreateQuickBookOpp(a, c.id),
						AdPoint_Id__c = '9473',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		insert tempOrder;
		
		
		
		AdPoint_Order_Line__c ad = new AdPoint_Order_Line__c(
	                AdPoint_Id__c = '94', 
	                AdPoint_parent_order_id__c = '9473',
	                Ad_Type__c = 'Display',
                	Ad_Name__c = 'testxad12343',
	                Ad_Status__c = 'Status',
	                Ad_Size__c = 'CW - CD - 16thPH',
	                Agency_Gross__c = double.valueOf(0),
	                Ends_On__c = null,
	                Gross_Price__c = double.valueOf(102),
	                Edition__c = 'Cycling Monthly',
	                Material__c = 'testad12343',
	                Publication__c = 'test issue', 
	                Publication_Date__c = DateTime.valueOf('2015-07-18' + ' 00:00:00'),
	                Net_Price__c = double.valueOf(102),
	                Sales_Package__c = 'Accessories',
                	Section__c = 'Accessories',
	                Starts_On__c = null,
                	Account__c = a.id
	            );
		insert ad;
		Test.startTest();

		AdPoint_Order_Line__c ad1 =  [SELECT Opportunity__c FROM AdPoint_Order_Line__c WHERE ID = :ad.id][0];
		ad1.Opportunity__c = null;
		ad1.AdPoint_parent_order_id__c = '9472'; //wrong

		
		try{
			update ad1;
		}
		catch(DmlException e){
		system.assert(e.getMessage().contains('REQUIRED_FIELD_MISSING'));
		}

		Test.stopTest();
	}
	
	
}