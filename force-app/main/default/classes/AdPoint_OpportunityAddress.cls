/**
 * Controller for AdPoint_OpportunityAddress.page.
 * 
 * Class to handle AdPoint WebService call and fill up list 
 * <lstAdPointAddress> - list of all AdPoint addresses related to 
 * Account which can be displayed on page.
 * 
 * User can select one address from list, which will be updated
 * to Opportunity field AdPoint_Invoicing_Address_ID__c.
 * This selected address ID will be used as Invoicing address 
 * for newly created AdPoint_Order in process of booking.
 *  
 */
public with sharing class AdPoint_OpportunityAddress {
    /**
     * Nested class to hold AdPoint Address record data
     */
    public class AdPointAddress {
      public String AddressID { get; set; }
      public String City { get; set; }
      public String Country { get; set; }
      public String CustomerID { get; set; }
      public String Fax { get; set; }
      public boolean IsInvoicingAddress { get; set; }
      public boolean IsMailAddress { get; set; }
      public boolean IsVisitingAddress { get; set; }
      public String	Mail { get; set; }
      public String Name { get; set; }
      public String Phone { get; set; }
      public String State { get; set; }
      public String	Street { get; set; }
      public String Street2 { get; set; }
      public String Street3 { get; set; }
      public String Street4 { get; set; }
      public String ZIP { get; set; }
    } // AdPointAddress

    // constants
    public static final Integer responseStatusCodeSuccess = 200;
    // Page params
    public String oppId {get; set;}
    public String AdPointAccID {get; set;}
    public String SelectedAddressId {get; set;}
    // list of addresses returned from AdPoint
    public List<AdPointAddress> lstAdPointAddress { get; set; }
    
    /**
     * Constructor which get values from URL and load data according to params
     */
    public AdPoint_OpportunityAddress() {
        // populate 'oppId'
        if(ApexPages.currentPage().getParameters().get('oppId') != null && ApexPages.currentPage().getParameters().get('oppId') != ''){
            oppId = ApexPages.currentPage().getParameters().get('oppId');
        } else {
            // oppId is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Opportunity ID parameter is missing.'));
            return;
        } // else
   
        // populate 'AdPointAccID'
        if (ApexPages.currentPage().getParameters().get('AdPointAccID') != null) {
            // Obtain Contract record, which we're going to use
            AdPointAccID = ApexPages.currentPage().getParameters().get('AdPointAccID');
        } else {
            // AdPointAccID is missing
            ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'AccountAdpoint ID is missing.')); 
            return;
        } // else
    
        lstAdPointAddress = new List<AdPointAddress>();
        loadData(oppId);
    }
    
    /**
     * Method to call AdPoint REST webService and handle response  
     */
    public void loadData(String aOppId) {
    	try {
			// prepare request
			HttpRequest request = new HttpRequest();
			request.setMethod('GET');
			
			request.setEndPoint(Adpoint_Settings.getFullUiUrl() + 'WebAPI/v1/Customer/' + AdPointAccID + '/Addresses');
			Blob headerValue = Blob.valueOf(Adpoint_Settings.getSFBookingUser() + ':' + Adpoint_Settings.getSFBookingPassword());
			request.setHeader('Authorization', 'BASIC ' + EncodingUtil.base64Encode(headerValue)); //accessToken
			HttpResponse response;
			
			// send request and get response
			Http httpProtocol = new Http();
			response = httpProtocol.send(request);
			
			system.debug(response);
        
			// handle response
			if ((response != null) && 
			    (response.getStatusCode() == responseStatusCodeSuccess)) {
				try {
					list<map<String, Object>>  jsonListOfAddresses = Adpoint_Canvas_Helper.deserializeJSON(response.getBody()); // map contains lower case keys!!!!

		            if (jsonListOfAddresses != null) {
		                // Loop thru JSON list with records from AdPoint
		                for (map<String, Object> obj : jsonListOfAddresses) {
							AdPointAddress  tmpAddress 		= new AdPointAddress();
							tmpAddress.AddressID			= String.valueOf(obj.get('AddressID'.toLowerCase()));
							tmpAddress.Country				= String.valueOf(obj.get('Country'.toLowerCase()));
							tmpAddress.City    				= String.valueOf(obj.get('City'.toLowerCase()));
							tmpAddress.CustomerID			= (obj.get('CustomerID'.toLowerCase()) != null) ? String.valueOf(String.valueOf(obj.get('CustomerID'.toLowerCase()))) : null;
							tmpAddress.Fax					= String.valueOf(obj.get('Fax'.toLowerCase()));
							tmpAddress.IsInvoicingAddress	= boolean.valueOf(obj.get('IsInvoicingAddress'.toLowerCase()));
							tmpAddress.IsMailAddress		= boolean.valueOf(obj.get('IsMailAddress'.toLowerCase()));
							tmpAddress.IsVisitingAddress	= boolean.valueOf(obj.get('IsVisitingAddress'.toLowerCase()));
							tmpAddress.Mail    				= String.valueOf(obj.get('Mail'.toLowerCase()));
							tmpAddress.Name  				= String.valueOf(obj.get('Name'.toLowerCase()));
							tmpAddress.Phone 				= String.valueOf(obj.get('Phone'.toLowerCase()));
							tmpAddress.State				= String.valueOf(obj.get('State'.toLowerCase()));
							tmpAddress.Street				= String.valueOf(obj.get('Street'.toLowerCase()));
							tmpAddress.Street2				= String.valueOf(obj.get('Street2'.toLowerCase()));
							tmpAddress.Street3				= String.valueOf(obj.get('Street3'.toLowerCase()));
							tmpAddress.Street4				= String.valueOf(obj.get('Street4'.toLowerCase()));
							tmpAddress.ZIP					= String.valueOf(obj.get('ZIP'.toLowerCase()));
		                    // add to list to show on page
		                    lstAdPointAddress.add(tmpAddress);
		                } // for
		            } // if
		        } catch (Exception ex) {
			        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Problem with deserialize JSON response. Please contact your SalesForce administrator.'));
			        ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Error message: ' + ex.getMessage()));
			        return;
		        } // catch
			} // if
	    } catch (Exception ex) {
		      ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Problem connecting to AdPoint WebAPI. Please contact your SalesForce administrator.'));
		      ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Error message: ' + ex.getMessage()));
	    } // catch
    }
   
    /**
     * Method to call after click "Select" link. 
     * 
     * Will do:
     * - InvoicingAddress setup on Opportunity
     * - redirect back to Opportunity
     */
    public PageReference SelectAddress() {
    	String TextAddress;
    	
    	// find selected address
    	for (AdPointAddress  tmpAddress : lstAdPointAddress) {
    		if (tmpAddress.AddressID == SelectedAddressId) {
    			// build address string to display in Opp field
    			TextAddress = 
    				((tmpAddress.name == null) ? '' : tmpAddress.name) + '\n' +
    				((tmpAddress.Street == null) ? '' : tmpAddress.Street) + '\n' +
    				((tmpAddress.Zip == null) ? '' : tmpAddress.Zip) + '\n' +
    				((tmpAddress.City == null) ? '' : tmpAddress.City) + '\n' +
    				((tmpAddress.Country == null) ? '' : tmpAddress.Country);
    		} // if
    	} // for
    	
    	// update opp with selected values
    	update (new Opportunity(Id = oppId, AdPoint_Invoicing_Address_ID__c = SelectedAddressId, AdPoint_Invoicing_Address__c = TextAddress));
    	// redirect back to opp page
    	return (new PageReference('/' + oppId)).setRedirect(true);
    }
    
    /**
     * Method to call after click "Back" button - just redirect back to Opp 
     */
    public PageReference Back() {
    	// redirect back to opp page
    	return (new PageReference('/' + oppId)).setRedirect(true);
    }
} // class