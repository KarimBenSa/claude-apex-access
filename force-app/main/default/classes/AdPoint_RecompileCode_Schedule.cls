/**
	Schedule class, which call webservice from adpoint, which inicialize recompiling code on adpoint server.
	User will not need to wait while code will be recompiled every day at the morning.
	Please set schedule time to 6am each day.
	Also it delete old log of syncronization which were success.
	Created: July 8, 2014
	Changes: April 16, 2015	- Maros Sitko: changed from AdPoint_Booking_Service  to Adpoint_SangSync
	@autor Maros Sitko
*/
global class AdPoint_RecompileCode_Schedule implements Schedulable {
	
	/**
		@see					AdPoint_RecompileCode_Schedule.cls, AdPoint_Settings.cls, TestCoverage.cls
		@param		sc			execute(SchedulableContext sc)
    	@return   		
    */
	global void execute(SchedulableContext sc) {
		Adpoint_SangSync.SangSyncServicesSoap svc = new Adpoint_SangSync.SangSyncServicesSoap();
        svc.endpoint_x          = AdPoint_Settings.getBookingServiceUrl();
        string userPassWordHash = AdPoint_Settings.getBookingServiceUserPasswordHash();
        svc.inputHttpHeaders_x = new map<string,string>();
        svc.inputHttpHeaders_x.put('Authorization', userPassWordHash);
		
		try{
			svc.UpdateCustomers(null,null);
		} catch(Exception ex) {
			
		}
		// Maros Sitko we want delete batch with no data for sync
		delete [SELECT id FROM Adpoint_Stage_Batch__c WHERE LastModifiedDate < LAST_N_DAYS:14 AND Contains_Errors__c = false];
	}

}