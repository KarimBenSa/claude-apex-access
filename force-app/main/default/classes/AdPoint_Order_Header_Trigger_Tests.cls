@isTest
private class AdPoint_Order_Header_Trigger_Tests

{
	static Id oppRecordTypeId = AdPoint_Settings.OppRecordTypeId;
	/** 
	*	Positive test on trigger - if we create AdPoint_Order_Header with null Acount__c and null Opportunity
	*	But with valid AdPoint_OpportunityId__c and AdPoint_CustomerId 
	*	Trigger should set Opportunity__c and Account__c to a valid values
	*/
	@isTest
	static void positiveInsertTestOnAdPoint_Order_Header_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='55');
		insert c;

		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
										 AccountId = a.id,
										 Product__c = cliPr.id,
										 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',

										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						AdPoint_Customer_Id__c = '510',
						AdPoint_Opportunity_Id__c = '670',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		Test.startTest();
		insert tempOrder;

		System.assertEquals(op.id, [SELECT Opportunity__c FROM Adpoint_Order_Header__c WHERE ID = :tempOrder.id][0].Opportunity__c);
		System.assertEquals(a.id, [SELECT Account__c FROM AdPoint_Order_Header__c WHERE ID = :tempOrder.id][0].Account__c);
		
		Test.stopTest();

	}

	/** 
	*	Negative test on trigger - if we create AdPoint_Order_Header with null Acount__c and null Opportunity
	*	But with invalid AdPoint_OpportunityId__c and AdPoint_CustomerId 
	*	We will catch the exception: 'REQUIRED_FIELD_MISSING'
	*/
	@isTest
	static void negativeInsertTestOnAdPoint_Order_Header_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='55');
		insert c;

		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;

		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
										 AccountId = a.id,
										 Product__c = cliPr.id,
										 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',

										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						AdPoint_Customer_Id__c = '510',
						AdPoint_Opportunity_Id__c = '672', //negative data to insert, no opp associated with this id
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		Test.startTest();
		
		try{
			insert tempOrder;
		}
		catch(DmlException e){
		System.assert(e.getMessage().contains('REQUIRED_FIELD_MISSING'));
		}

		Test.stopTest();
	}

	/** 
	*	Bulk test on trigger - if we create 202 entities of AdPoint_Order_Header with null Acount__c and null Opportunity
	*	But with valid AdPoint_OpportunityId__c and AdPoint_CustomerId 
	*	Trigger should set on every entity Opportunity__c and Account__c to a valid values
	*/
	@isTest
	static void bulkTestOnAdPoint_Order_Header_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='55');
		insert c;

		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
										 AccountId = a.id,
										 Product__c = cliPr.id,
										 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',

										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

     	List<AdPoint_Order_Header__c> orders = new List<Adpoint_Order_Header__c>();
		Adpoint_Order_Header__c	tempOrder;

		for(Integer i = 0; i < 202; i++){
			tempOrder = new Adpoint_Order_Header__c(
							AdPoint_Customer_Id__c = '510',
							AdPoint_Opportunity_Id__c = '670',
							Name = 'Order for' + a.Name + String.valueOf(i),
							Contact__c = c.id
					);

			orders.add(tempOrder);
		}
		Test.startTest();
		insert orders;

		System.assertEquals(op.id, [SELECT Opportunity__c FROM Adpoint_Order_Header__c WHERE AdPoint_Customer_Id__c  = :a.AdPoint_Id__c][0].Opportunity__c);
		System.assertEquals(a.id, [SELECT Account__c FROM AdPoint_Order_Header__c WHERE AdPoint_Customer_Id__c  = :a.AdPoint_Id__c][0].Account__c);
		System.assertEquals(202, [SELECT Count() FROM AdPoint_Order_Header__c WHERE AdPoint_Customer_Id__c  = :a.AdPoint_Id__c]);
		
		Test.stopTest();

	}


	/** 
	*	Positive test on trigger - if we update AdPoint_Order_Header with null Acount__c and null Opportunity__c
	*	But with valid AdPoint_OpportunityId__c and AdPoint_CustomerId 
	*	Trigger should set Opportunity__c and Account__c to a valid values
	*/
	@isTest
	static void positiveUpdateTestOnAdPoint_Order_Header_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='55');
		insert c;

		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
										 AccountId = a.id,
										 Product__c = cliPr.id,
										 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',

										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						AdPoint_Customer_Id__c = '510',
						AdPoint_Opportunity_Id__c = '670',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		insert tempOrder;
		Test.startTest();

		AdPoint_Order_Header__c order1 =  [SELECT Account__c FROM AdPoint_Order_Header__c WHERE ID = :tempOrder.id][0];
		order1.Account__c = null;
		
		update order1;

		System.assertEquals(op.id, [SELECT Opportunity__c FROM Adpoint_Order_Header__c WHERE ID = :order1.id][0].Opportunity__c);
		System.assertEquals(a.id, [SELECT Account__c FROM AdPoint_Order_Header__c WHERE ID = :order1.id][0].Account__c);
		
		Test.stopTest();

	}

	/** 
	*	Negative test on trigger - if we update AdPoint_Order_Header with null Acount__c and null Opportunity__c
	*	But with invalid AdPoint_CustomerId__c
	*	We will catch the exception: 'REQUIRED_FIELD_MISSING'
	*/
	@isTest
	static void negativeUpdateTestOnAdPoint_Order_Header_trigger(){

		Account a = new Account(Name='acc', AdPoint_Id__c='510', Credit_Status__c='GOOD');
		insert a;

		Brand__c br = new Brand__c(Name='brand');
		insert br;

		Contact c = new Contact(LastName='ln', AccountID =  a.id, AdPoint_Id__c='55');
		insert c;

		Client_Product__c cliPr = new Client_Product__c(Name='cp',Brand__c=br.id, Account__c=a.id);
		insert cliPr;
		
		Opportunity op = new Opportunity(recordTypeId = oppRecordTypeId,
        								 Name = 'opp',
        								 Type = 'PC',
        								 CloseDate = system.today().addDays(5),
        								 StageName = 'Quote sent',
        								 Amount = Decimal.ValueOf('38040.00'),
        								 Probability=Integer.valueOf('100'),
        								 Account_Contact__c = c.Id,
        								 AdPoint_Id__c='670',
										 AccountId = a.id,
										 Product__c = cliPr.id,
										 PO_Reference__c = '213'
        								 );

		/*Opportunity op = new Opportunity(Name='opp', 
										StageName='Booking',
										CloseDate=Date.newInstance(2015, 2, 20), 
										Account_Contact__c=c.id,
										Probability=Integer.valueOf('100'),
										Amount=Decimal.ValueOf('38040.00'),
										AdPoint_Id__c='670',

										AccountId = a.id,
										Product__c = cliPr.id,
										PO_Reference__c = '213'
										);*/
     	insert op;

		Adpoint_Order_Header__c	tempOrder = new Adpoint_Order_Header__c(
						AdPoint_Customer_Id__c = '510',
						AdPoint_Opportunity_Id__c = '670',
						Name = 'Order for' + a.Name,
						Contact__c = c.id
				);

		insert tempOrder;
		Test.startTest();

		AdPoint_Order_Header__c order1 =  [SELECT Account__c, AdPoint_Customer_Id__c FROM AdPoint_Order_Header__c WHERE ID = :tempOrder.id][0];
		order1.Account__c = null;
		order1.AdPoint_Customer_Id__c = '511'; //wrong data for negative test
		
		
		try{
			update order1;
		}
		catch(DmlException e){
		System.assert(e.getMessage().contains('REQUIRED_FIELD_MISSING'));
		}
		Test.stopTest();

	}
}