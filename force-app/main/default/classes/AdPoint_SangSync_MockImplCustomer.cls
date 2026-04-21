/**
 * This class contains the implementation of the WebServiceMock interface.
 * This class implements doInvoke method, which returns the response related to customer.
 * The @isTest class annotation indicates this class will be used only in test context.
 * Classes defined with the @isTest annotation do not count against the organization size limit of 3 MB for all Apex scripts.
 *
 * @autor Maros Sitko (maros.sitko@lineup.com)
 * Created: February 10, 2015
 */

@isTest global class AdPoint_SangSync_MockImplCustomer implements WebServiceMock {
	
	/**
    	@see        				AdPoint_SangSync_MockImplCustomer.cls
    	@param		null
    	@return     response_x		The response related to customer.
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
	       		Adpoint_SangSync.SyncCustomerRecord newCustom = new Adpoint_SangSync.SyncCustomerRecord();
		        newCustom.CustomerID = 123456;
		        newCustom.Name = 'ad';
		        newCustom.TaxNo = 'vgggg';
				       
		       Adpoint_SangSync.UpdateCustomersResponse_element response_x = new Adpoint_SangSync.UpdateCustomersResponse_element();
		       Adpoint_SangSync.ArrayOfSyncCustomerRecord arrSyncCus = new Adpoint_SangSync.ArrayOfSyncCustomerRecord();
		       arrSyncCus.SyncCustomerRecord = new list<Adpoint_SangSync.SyncCustomerRecord>();
		       response_x.UpdateCustomersResult = arrSyncCus; 
		       arrSyncCus.SyncCustomerRecord.add(newCustom);
		      
		       response.put('response_x', response_x); 
	       	}
	}