/**
 * This class contains unit tests for validating the behavior of Apex classes Adpoint_SangSync.cls.
 * @autor Maros Sitko (maros.sitko@lineup.com)
 * Created: February 10, 2015
 */
	@isTest private class Adpoint_SangSync_Test {
		
		@testSetup 
		static void customSettings() {
			insert new AdPoint_Configuration__c(
	            Name = 'AdpointConfiguration',
	            Full_UI_URL__c = 'https://test.com/',
	            Service_Account_Name__c = UserInfo.getUserName()
	        );
		}

    	static testMethod void myUnitTest() {
	    	Adpoint_SangSync.ArrayOfSyncOpportunityRecord newOpps = new Adpoint_SangSync.ArrayOfSyncOpportunityRecord();
	        newOpps.SyncOpportunityRecord = new list<Adpoint_SangSync.SyncOpportunityRecord>();
	        Adpoint_SangSync.SangSyncServicesSoap newSangSyncServicesSoap = new Adpoint_SangSync.SangSyncServicesSoap();
	        Test.setMock(WebServiceMock.class, new AdPoint_SangSync_MockImplOpp());
	        test.startTest();
		        newSangSyncServicesSoap.UpdateOpportunities(1, newOpps);
		       						
		        Adpoint_SangSync.SyncAddressRecord newSyncAddress = new Adpoint_SangSync.SyncAddressRecord();
		        newSyncAddress.AddressID = 123;
		        newSyncAddress.Name = 'Name';
		        newSyncAddress.Street = 'Street1';
		        newSyncAddress.Street2 = 'Street2';
		        newSyncAddress.City = 'City';
		        newSyncAddress.ZIP = 'ZipAddress';
		        newSyncAddress.Country = 'Country';
		        newSyncAddress.Phone = 'phone2345';
		        newSyncAddress.Fax = 'fax2345';
		        newSyncAddress.Mail = 'j.j@example.com';
		        newSyncAddress.Street3 = 'street3';
		        newSyncAddress.State = 'state';
	        
		        Adpoint_SangSync.SyncPriceItemRecord newSyncPriceItemRecord = new Adpoint_SangSync.SyncPriceItemRecord();
		        newSyncPriceItemRecord.Name = 'PriceItemRecordName';
		        newSyncPriceItemRecord.Setting = 1.2;
		        
		        Adpoint_SangSync.ArrayOfString newArrayOfString = new Adpoint_SangSync.ArrayOfString();
		       	newArrayOfString.string_x = new list<string>{'d'};
	       
		        Adpoint_SangSync.UpdateCustomersResponse_element newUpdateCustomersResponse_element = new Adpoint_SangSync.UpdateCustomersResponse_element();
		      	Adpoint_SangSync.UpdateContacts_element newAdpoint_SangSync = new Adpoint_SangSync.UpdateContacts_element();
		      	Adpoint_SangSync.UpdateOpportunitiesResponse_element newUpdateOpportunitiesResponse_element = new Adpoint_SangSync.UpdateOpportunitiesResponse_element();
		      	Adpoint_SangSync.SyncResult newSyncResult = new Adpoint_SangSync.SyncResult();
		      	Adpoint_SangSync.UpdateOpportunities_element newUpdateOpportunities_element = new Adpoint_SangSync.UpdateOpportunities_element();
		      	Adpoint_SangSync.ArrayOfSyncCustomerRecord newArrayOfSyncCustomerRecord = new Adpoint_SangSync.ArrayOfSyncCustomerRecord();
		      	Adpoint_SangSync.SyncCustomerRecord newSyncCustomerRecord = new Adpoint_SangSync.SyncCustomerRecord();
		      	Adpoint_SangSync.ArrayOfSyncPriceItemRecord newArrayOfSyncPriceItemRecord = new Adpoint_SangSync.ArrayOfSyncPriceItemRecord();
		      	Adpoint_SangSync.ArrayOfSyncContactRecord newArrayOfSyncContactRecord = new Adpoint_SangSync.ArrayOfSyncContactRecord();
		      	Adpoint_SangSync.SyncOpportunityRecord newSyncOpportunityRecord = new Adpoint_SangSync.SyncOpportunityRecord();
		      	Adpoint_SangSync.UpdateContactsResponse_element newUpdateContactsResponse_element = new Adpoint_SangSync.UpdateContactsResponse_element();
		      	Adpoint_SangSync.UpdateCustomers_element newUpdateCustomers_element = new Adpoint_SangSync.UpdateCustomers_element();
	      	test.stopTest();
    	}
    	
    	static testMethod void Testcontact() {
    		Adpoint_SangSync.SyncContactRecord newContact = new Adpoint_SangSync.SyncContactRecord();
		        newContact.FirstName = 'FirstNameCon';
		        newContact.LastName = 'LastNameCon';
		        newContact.CustomerID = 123;
		        newContact.ContactID = 1234;
		        newContact.MiddleName = 'MiddleNameCon';
		        newContact.Position = 'PositionCon';
		        newContact.Role = 'RoleCon';
		        newContact.Phone = '123456789';
		        newContact.Fax = '12345678980';
		        newContact.Mobile = '00132456';
		        newContact.Mail = 'o.p@example.com';
		        newContact.ContactTitle = 'ContactTitleCon';
		        newContact.OptIn = false;
		        newContact.DoNotCall = false;
		        newContact.DoNotFax = false;
		        newContact.Active = true;
		        newContact.ContactCategory = 'ContactCategory1';
	        
	     	Adpoint_SangSync.ArrayOfSyncContactRecord newContacts = new Adpoint_SangSync.ArrayOfSyncContactRecord();
	        newContacts.SyncContactRecord = new list<Adpoint_SangSync.SyncContactRecord>();
	        newContacts.SyncContactRecord.add(newContact);
	        Adpoint_SangSync.SangSyncServicesSoap newSangSyncServicesSoap1 = new Adpoint_SangSync.SangSyncServicesSoap();
	        Test.setMock(WebServiceMock.class, new AdPoint_SangSync_MockImplCon());
	        test.startTest();
	        	newSangSyncServicesSoap1.UpdateContacts(1338,newContacts);
        	test.stopTest();
    	}
    	
    	static testMethod void TestCustomer() {
	    	Adpoint_SangSync.SyncCustomerRecord newCustomer = new Adpoint_SangSync.SyncCustomerRecord();
				        newCustomer.CustomerID = 123456;
				        newCustomer.Name = 'ad';
				        newCustomer.TaxNo = 'vgggg';
	     	Adpoint_SangSync.ArrayOfSyncCustomerRecord newCustom = new Adpoint_SangSync.ArrayOfSyncCustomerRecord();
	        newCustom.SyncCustomerRecord = new list<Adpoint_SangSync.SyncCustomerRecord>();
	        newCustom.SyncCustomerRecord.add(newCustomer);
	        Adpoint_SangSync.SangSyncServicesSoap newSangSyncServicesSoap1 = new Adpoint_SangSync.SangSyncServicesSoap();
	        Test.setMock(WebServiceMock.class, new AdPoint_SangSync_MockImplCustomer());
	        test.startTest();
	        	newSangSyncServicesSoap1.UpdateCustomers(1338,newCustom);
	        test.stopTest();
   	 	}
	}