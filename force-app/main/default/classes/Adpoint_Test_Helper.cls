public with sharing class Adpoint_Test_Helper {
	@TestVisible public static integer myTestrun {get; set;}
	@TestVisible public static list<Messaging.SingleEmailMessage> notifyEmails {get; set;}

	/**
	*	The purpose of this method is to create unique test AdPointId, as the AdPoint_Id__c field
	*	is Text(50) (External ID) (Unique Case Insensitive) on Contact/Opportunity/OLI sObject.
	*/
	public static string getUniqueId(){
		string uniqueId;
    	uniqueId = '';
		final String chars = '123456789';
	    while (uniqueId.length() < 7) {
			integer charIdx = Math.mod(Math.abs(Crypto.getRandomInteger()), 9);
			uniqueId += chars.substring(charIdx, charIdx+1);
	    }
    	return uniqueId;

	}

	public static Account CreateAccount(string accName)
	{

	    	Account acc = new Account(
    								Name = accName,
    								AdPoint_Sync_Due__c = true,
                                    Validated_Account__c = true,
    								BillingCountry = 'Slovakia',
                                    BillingStreet = 'Sturova 27',
                                    BillingCity = 'Kosice',
                                    BillingPostalCode = '04001',
                                    Phone = '+421556804111',
                                    Segment__c = 'Assurance',
                                    Action_Calligram__c = 'Mise à jour'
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
									Salutation = 'jasnost',
                                    MailingCountry = 'Slovakia',
                                    REF_Function_MKT__c = 'Owner',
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
									//AdPoint_Test_Helper	= con.id,
									Enterprise_Contact_Quote__c = con.Id, //added September 8,2016
									AdPoint_Sync_Due__c = true
									//CW_Reason_for_Lost__c = 'Idea',
    								//Loss_To__c = 'ITV'
    								);

    		//opp.RecordTypeId = CWRecordTypeUtil.getRecordTypeId('Opportunity', CWRecordTypeNames.RT_OPPORTUNITY_NIC);

			return opp;
	}

	public static User buildAdminUser() {
        User user = buildUser('System Administrator');
        insert user;
        return user;
    }

    public static User buildAdminUser(String className) {

        if(className == 'AdpointINtegrationServices_Tests') {
            return buildUser('System Administrator');
        }
        return null;
    }

    public static User buildUser(String profile) {
    	Double randomNumber = Math.random();
        return new User(
			Email             = 'dummy'+ randomNumber +'dd@AutomationUnitTesting.com',
            LastName          = 'Automated unit testing',
            Alias             = 'dummy',
            Username          = 'dummy'+ randomNumber +'dd@dummy.com',
            CommunityNickname = 'dummy' + String.valueOf(System.currentTimeMillis()),
            ProfileId         = [select Id from Profile where profile.Name = :profile LIMIT 1].Id,
            EmailEncodingKey  = 'ISO-8859-1',
            LocaleSidKey      = 'en_GB',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey    = 'Europe/London'
        );
    }

    public static User buildSyncUser() {
    	User user = buildUser('Adpoint Integration');
        insert user;
        return user;
    }

    public static User buildSyncUserAndSetting() {
        return buildSyncUserAndSetting(10);
    }
    public static User buildSyncUserAndSetting(Integer bulkSize) {

        User objUser = buildSyncUser();
        insert new AdPoint_Configuration__c(
            Name = 'AdpointConfiguration',
            Service_Account_Name__c = objUser.Username,
            SF_org_name_sync_field__c = 'apExternalID2__c',
            Accounts_Per_Batch__c = bulkSize
        );
        return objUser;
    }

    public static void CreateFieldMappingData() {
        insert new List<AdPoint_Field_Mapping__c>{
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apExternalID1__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apID__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'AdPoint_id__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apAccountName__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingCity__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCity',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingCountry__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCountry',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingZip__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingPostalCode',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingStreet__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingStreet',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'SF_Contact_Id__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apExternalId1__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apId__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Adpoint_Id__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apLastname__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'LastName',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apFirstname__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'FirstName',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apEmail__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Email',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apPhone__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Phone',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'SF_Opportunity_id__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'apExternalId1__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'Id',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'apId__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AdPoint_Id__c',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'apClosingDate__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'CloseDate',
                Direction__c = 'Outbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'SF_Contact_ID__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AdPoint_SalesForce_Contact_Id__c',
                Direction__c = 'Outbound'
            ),
            // inbound
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apLastname__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'LastName',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apFirstname__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'FirstName',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apEmail__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Email',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Contact__c',
                AdPoint_Stage_Object_Field__c = 'apId__c',
                SalesForce_Object__c = 'Contact',
                SalesForce_Object_Field__c = 'Adpoint_Id__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apAccountName__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingCity__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCity',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingCountry__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingCountry',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingZip__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingPostalCode',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apBillingStreet__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'BillingStreet',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'Adpoint_Stage_Account__c',
                AdPoint_Stage_Object_Field__c = 'apID__c',
                SalesForce_Object__c = 'Account',
                SalesForce_Object_Field__c = 'AdPoint_id__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'apId__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AdPoint_Id__c',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'SF_Account_Id__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'AccountId',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'apClosingDate__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'CloseDate',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'apName__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'Name',
                Direction__c = 'Inbound'
            ),
            new AdPoint_Field_Mapping__c(
                AdPoint_Stage_Object__c = 'AdPoint_Stage_Opportunity__c',
                AdPoint_Stage_Object_Field__c = 'apStageName__c',
                SalesForce_Object__c = 'Opportunity',
                SalesForce_Object_Field__c = 'StageName',
                Direction__c = 'Inbound'
            )
        };

        //list<AdPoint_Field_Mapping__c> AdPointField = Test.loadData(AdPoint_Field_Mapping__c.sObjectType, 'Adpoint_Field_Mapping_test_Data');
        //system.assertEquals(99,AdPointField.size(),'File Adpoint_Field_Mapping_test_Data was changed'); //AS changed 176 to 172
    }

    /**
    * Create map with default values for create JSON.
    */
    static Map<String, Object> mapDefualtValuesByObejct = new Map<String,  Object>{
        'AdName'                    => 'testad12343',
        'AdSize'                    => 'Banner (468x60)',
        'AdStatus'                  => 'Confirmed',
        'Currency'                  => '£',
        'EditLink'                  => 'AdOnline2.aspx?OrderID=2546&OrderItemID=9443',
        'Edition'                   => 'IPC Media',
        'EndDate'                   => '/Date(1601589600000+0200)/', //old: 2015-03-31
        'ExternalProductName'       => 'Not specified',
        'IssueName'                 => '',
        'MaterialName'              => 'testad12343',
        'PublDate'                  => '/Date(1601589600000+0200)/', /*'2015-03-10',*/
        'Section'                   => 'All Adults - Home',
        'StartDate'                 => '/Date(1601589600000+0200)/', // '2015-03-09',
        'AdPattern'                 => 2,
        'AdType_ID'                 => 2,
        'Ad_Size_ID'                => 21,
        'AgencyCommission'          => 0,
        'AgencyGross'               => 0,
        'DiscountPrice'             => 0,
        'EditionID'                 => 0,
        'ExternalProductID'         => 0,
        'ExtraPrice'                => 0,
        'GrossPrice'                => 1000,
        'InvoiceableNetPrice'       => 10,
        'ItemNumber'                => 9443,
        'MaterialID'                => 11476,
        'NetPrice'                  => 1000,
        'OrderID'                   => 2546,
        'orderitemid'               => 9443,
        'QuantityOrdered'           => 1000,
        'Sp_Place_ID'               => 3708,
        'VAT'                       => 0
    };

    /**
    * This method contains "exclude" which is used for storing values that should not create.
    * If "exclude" does not contain no key values, then will be created all records which have been defined above in "mapDefualtValuesByObejct".
    */
    public static void addDefault(JSONGenerator generateNewJSONobejcts, set<String> exclude) {
        if(exclude == null) {
            exclude = new Set<String>();
        }
        for(String myKey : mapDefualtValuesByObejct.keySet()) {
            if(!exclude.contains(myKey)){
                if( mapDefualtValuesByObejct.get(myKey) instanceOf String) { // for String
                    generateNewJSONobejcts.writeStringField(myKey, (String)mapDefualtValuesByObejct.get(myKey));
                }else  if(mapDefualtValuesByObejct.get(myKey) instanceOf Integer) { // for Integer
                    generateNewJSONobejcts.writeNumberField(myKey, (Integer)mapDefualtValuesByObejct.get(myKey));
                }
            }
        }
    }
}