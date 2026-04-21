public class AdPoint_TestHelper {


	public static Account CreateAccount(string accName)
	{
	
	    	Account acc = new Account(Non_Profit_Making__c = true,  
    								Name = accName,
    								AdPoint_Sync_Due__c = true,
                                    Validated_Account__c = true,
    								//CW_Account_Relationship__c = 'Good Terms',
    								//Status__c = 'New',
    								//CW_Billing_Method__c = 'Invoice',
    								//CW_Reporting_Country__c = 'United Kingdom',
    								//CW_Category__c = 'Entertainment & Media',
    								//CW_Sub_Category__c = 'Entertainment & Leisure',
    								BillingStreet = '10, The Street',
    								BillingCity = 'London',
    								//BillingState = 'London',
    								BillingPostalCode = 'E14 8AX'
    								);
		//#
		//# NI SPECIFIC
		//#
		//acc.RecordTypeId = CWBookingLib.getAdAgencyAccountRecordTypeID;
    																						
		
		return acc;
		
	}

	public static Contact CreateContact(string surname, Account acc)
	{
	
	       	Contact con = new Contact (
    								FirstName = 'test',
    								LastName = surname,
									Title = 'Mr.',
									AccountId = Acc.Id,
									Email = 'test@test.com',
									//CW_Contact_Type__c = 'Media Agency',
									//CW_Role__c = 'Account Director',					    								
    								AdPoint_Sync_Due__c = true
    								);
    	//con.RecordTypeId = CWBookingLib.getMediaContactRecordTypeID;
	
		return con;
	
	}

	public static Opportunity CreateOpportunity (string oppName, Account acc, Contact con)
	{
		
		
			Opportunity  opp = new Opportunity (
    								AccountId = acc.id,
    								Name = 'test Opp',
    								Type = 'PC', //added September 8,2016
									StageName = 'New',
									CloseDate = Date.Today(),
									//Account_Contact__c	= con.id,
									Enterprise_Contact_Quote__c = con.Id, //added September 8,2016
									AdPoint_Sync_Due__c = true
									//CW_Reason_for_Lost__c = 'Idea',
    								//Loss_To__c = 'ITV'
    								); 
    								
    		//opp.RecordTypeId = CWRecordTypeUtil.getRecordTypeId('Opportunity', CWRecordTypeNames.RT_OPPORTUNITY_NIC);

			return opp;
	}
	
	public static User buildAdminUser() {
    	
        Double randomNumber    =  Math.random();
        User user              = new User();
        user.Email             = 'dummy'+ randomNumber +'dd@AutomationUnitTesting.com';
        user.LastName          = 'Automated unit testing';
        user.Alias             = 'dummy';
        user.Username          = 'dummy'+ randomNumber +'dd@dummy.com';
        user.CommunityNickname = 'dummy';
        user.ProfileId         = [select Id from Profile where profile.Name = 'System Administrator' LIMIT 1].Id;
        user.EmailEncodingKey  = 'ISO-8859-1';
        user.LocaleSidKey      = 'en_GB';
        user.LanguageLocaleKey = 'en_US';
        user.TimeZoneSidKey    = 'Europe/London';
        insert user;
        return user;
    }

    public static User buildSyncUserAndSetting() {
        return buildSyncUserAndSetting(10);
    }
    public static User buildSyncUserAndSetting(Integer bulkSize) {

        User objUser = [Select Id, Username FROM User WHERE Name like 'adpoint.sync' limit 1][0];
        insert new AdPoint_Configuration__c(
            Name = 'AdpointConfiguration',
            Service_Account_Name__c = objUser.Username, 
            SF_org_name_sync_field__c = 'apExternalID2__c',
            Accounts_Per_Batch__c = bulkSize
        );
        return objUser;
    }

    public static void CreateFieldMappingData() {

        list<AdPoint_Field_Mapping__c> AdPointField = Test.loadData(AdPoint_Field_Mapping__c.sObjectType, 'Adpoint_Field_Mapping_test_Data');
        system.assertEquals(102,AdPointField.size(),'File Adpoint_Field_Mapping_test_Data was changed'); //AS changed 176 to 172
    }

	
	
}