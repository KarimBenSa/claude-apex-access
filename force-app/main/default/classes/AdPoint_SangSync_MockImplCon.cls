/**
 * This class contains the implementation of the WebServiceMock interface.
 * This class implements doInvoke method, which returns the response related to contact.
 * The @isTest class annotation indicates this class will be used only in test context.
 * Classes defined with the @isTest annotation do not count against the organization size limit of 3 MB for all Apex scripts.
 *
 * @autor Maros Sitko (maros.sitko@lineup.com)
 * Created: February 10, 2015
 */

@isTest global class AdPoint_SangSync_MockImplCon implements WebServiceMock {
	/**	
		@see						AdPoint_SangSync_MockImplCon.cls
		@param		null
    	@return		response_x		returns the response related to contact   			
 	*/
	
		global void doInvoke(Object stub,
	       						Object request,
	       						Map<String, Object> response,
	       						String endpoint,
	       						String soapAction,
	       						String requestName,
	       						String responseNS,
	       						String responseName,
	       						String responseType)
	       	{
	       		Adpoint_SangSync.SyncContactRecord newContact = new Adpoint_SangSync.SyncContactRecord();
				        newContact.FirstName = '';
				        newContact.LastName = '';
				        newContact.CustomerID = 123;
				        newContact.ContactID = 1234;
				        newContact.MiddleName = '';
				        newContact.Position = '';
				        newContact.Role = '';
				        newContact.Phone = '';
				        newContact.Fax = '';
				        newContact.Mobile = '';
				        newContact.Mail = '';
				        newContact.ContactTitle = '';
				        newContact.OptIn = false;
				        newContact.DoNotCall = false;
				        newContact.DoNotFax = false;
				        newContact.Active = true;
				        newContact.ContactCategory = '';
		        			
		       Adpoint_SangSync.UpdateContactsResponse_element response_x = new Adpoint_SangSync.UpdateContactsResponse_element();
		       Adpoint_SangSync.ArrayOfSyncContactRecord arrSyncCon = new Adpoint_SangSync.ArrayOfSyncContactRecord();
		       arrSyncCon.SyncContactRecord = new list<Adpoint_SangSync.SyncContactRecord>();
		       response_x.UpdateContactsResult = arrSyncCon; 
		       arrSyncCon.SyncContactRecord.add(newContact);
		      
		       response.put('response_x', response_x); 
	       	}
	}