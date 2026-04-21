//##################################################################
//# Adpoint Custom controller / Extensions for Adpoint UI integration 
//# specified using describes.
//# 
//# Lineup Systems , June 2013
//#
//#
//# Version			Date 		Author			Comments
//#
//#	initial			2/7/13		Craig Steen		Initial version.
//#

public with sharing class Adpoint_VF_Controller {


	public boolean syncCalled {get;set;}
	public  Account acc; 
	private id accId;
	
	
	//# CTORs
    public Adpoint_VF_Controller() {

		string Id =System.currentPageReference().getParameters().get('AdPointId');
		//this.syncCalled = System.currentPageReference().getParameters().containsKey('syncCalled');
		if ( Id != null)
		{
				this.acc = AdPoint_Navigator.getAccountSyncStatus( new string[]{Id}, false)[0];
					
				/*this.acc  = [Select 
							Id, 
							Name, 
							AdPoint_Id__c,
							AdPoint_Sync_Due__c
							From Account where AdPoint_id__c = :Id]; */ 
			
				accId = this.acc.Id;
		}			

    }

    public Adpoint_VF_Controller(ApexPages.StandardController controller) {
	
		this.accId =Controller.getId();
		
		this.acc = AdPoint_Navigator.getAccountSyncStatus( new string[]{this.accId}, true)[0];
		
		/*this.acc  = 		[Select 
							Id, 
							Name, 
							AdPoint_Id__c,
							AdPoint_Sync_Due__c
							From Account where id = :this.accId]; 
		*/
		
		
		
		//this.syncCalled =System.currentPageReference().getParameters().containsKey('syncCalled');

    }


	public pagereference pollAccount()
	{
				this.acc  = AdPoint_Navigator.getAccountSyncStatus( new string[]{this.accId}, true)[0]; 
				
				/*[Select 
							Id, 
							Name, 
							AdPoint_Id__c,
							AdPoint_Sync_Due__c
							From Account where id = :this.accId]; 
				*/
	
				this.syncCalled = true;
	
		
				return null;
	}    



	//#
	//# Accessors
	//#
    public String getPageBaseURL() {
        return AdPoint_Settings.getUIBaseUrl();
    }


    public String getServiceBaseURL() {
        return AdPoint_Settings.getServiceBaseUrl();
    }
 

	public PageReference SyncAccount()
	{
		
		this.syncCalled = true;
		//#
		//# create the batch
		//#
		id batchId = AdPoint_ServiceHelper.generateOutboundBatch(1, acc.Id);

		//#
		//# trigger Adpoint to pick up the batch and process it via 
		//# web services
		//#
		AdPoint_ServiceHelper.startSyncForBatch(batchId);



		//#
		//# reload the page
		//#
		
		PageReference pr = System.currentPageReference();
		pr.setRedirect(true);		
		return pr;
		
	}
}