/**
 * This class contains the implementation of the WebServiceMock interface.
 * This class implements doInvoke method, which returns the response related to opportunity.
 * The @isTest class annotation indicates this class will be used only in test context.
 * Classes defined with the @isTest annotation do not count against the organization size limit of 3 MB for all Apex scripts.
 *
 * @autor Maros Sitko (maros.sitko@lineup.com)
 * Created: February 10, 2015
 */

@isTest global class AdPoint_SangSync_MockImplOpp implements WebServiceMock {
	
	/**
    	@see  						AdPoint_SangSync_MockImplOpp.cls
    	@param		null      		
    	@return     response_x		The response related to opportunity.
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
	       		Adpoint_SangSync.SyncOpportunityRecord newOpp = new Adpoint_SangSync.SyncOpportunityRecord();
		               newOpp.OpportunityID = 1223;
		               newOpp.GeneralUserID = 123456;
		               newOpp.OpportunityName = 'test';
	        			
	       		
		       	//docSample.EchoStringResponse_element respElement = new docSample.EchoStringResponse_element();
		       Adpoint_SangSync.UpdateOpportunitiesResponse_element response_x = new Adpoint_SangSync.UpdateOpportunitiesResponse_element();
		       Adpoint_SangSync.ArrayOfSyncOpportunityRecord arrSyncOpp = new Adpoint_SangSync.ArrayOfSyncOpportunityRecord();
		       arrSyncOpp.SyncOpportunityRecord = new list<Adpoint_SangSync.SyncOpportunityRecord>();
		       response_x.UpdateOpportunitiesResult = arrSyncOpp; 
		       arrSyncOpp.SyncOpportunityRecord.add(newOpp);
		      
		       //response.put('response_x', respElement); 
		       						
		      Map<String, Adpoint_SangSync.UpdateOpportunitiesResponse_element> response_map_x = new Map<String, Adpoint_SangSync.UpdateOpportunitiesResponse_element>();
	            response.put('response_x', response_x); 
	      }
	}