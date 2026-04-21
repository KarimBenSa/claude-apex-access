/**
	Schedule class, which call webservice from adpoint, which inicialize recompiling code on adpoint server.
	User will not need to wait while code will be recompiled every day at the morning.
	Please set schedule time to 6am each day.
	Also it delete old log of syncronization which were success.
	Also it delete correct move data from AdPoint_Stage_Ad to OpportunityLineItem or AdPoint_Order_Line__c.
	Created: February 22, 2016
	@autor Pavol Pilc
	@co-author Maros Sitko
	
	
*/
global class AdPoint_JobsSched implements Schedulable {
	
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
		delete [SELECT id FROM Adpoint_Stage_Batch__c WHERE LastModifiedDate < LAST_N_DAYS:30 AND Contains_Errors__c = false];
		
		AdPoint_Booking_Settings__c adpBookSettings =  AdPoint_Booking_Settings__c.getInstance();
		delete [Select id FROM Adpoint_Stage_Ad__c WHERE (LastModifiedDate < :(System.Now().addMinutes(Integer.valueOf(-adpBookSettings.DeleteSuccessCopyDate__c))) AND Unsuccessfully_copied_data__c = FALSE) OR ((LastModifiedDate < :(System.now().addMinutes(Integer.valueOf(-adpBookSettings.DeleteUnssuccesCopyDate__c))) AND Unsuccessfully_copied_data__c = TRUE))];
		
		System.abortJob(SC.getTriggerId()); // abord job, becuase we want create new one which run is less time interval as 1 day - what is allowed by salesforce
		// Set current time
		Datetime RightNow = datetime.now();
		// Set current time, when was run schedule class
		string UniqueStr = string.valueof(date.today().year())+'-'+string.valueof(date.today().month())+'-'+string.valueof(date.today().day())+'_'+string.valueof(RightNow.hour())+':'+string.valueof(RightNow.minute())+':'+string.valueof(RightNow.second());
		// Setting time when was running schedule class
		system.schedule('AdPoint_JobsSched '+UniqueStr, GetCron(), new AdPoint_JobsSched());
		
		// now run in Aol_CaseTeamEmailNotificationSched.runMe();
		//AdPoint_JobsSched batch = new AdPoint_JobsSched(); 
		//database.executebatch(batch);
	}
	
	/**
     *	@describe	Method for create cron command. In this method we set how often this class should run.
     *	@param	null
     *  @return sch
     */	
    public static string GetCron(){
        Datetime RightNow = datetime.now();
        RightNow = RightNow.addMinutes(5);
        String strSec = string.valueof(RightNow.second());
        String strMin = string.valueof(RightNow.minute());
        String strHour = string.valueof(RightNow.hour());

        String strDay = string.valueof(date.today().day());
        String strMonth = string.valueof(date.today().month());
        String strYear = string.valueof(date.today().year());

        String sch = strSec+' '+strMin+' '+strHour+' * * ? *';
        return sch;
    }
    
	/**
     *	@describe	Inicialization method for create first schedule job.
     *	@param	null
     */	
    public static void runMe(){
        AdPoint_JobsSched MyAdPoint_JobsSchedSched = new AdPoint_JobsSched();
        // Set current time
        Datetime RightNow = datetime.now();
        // Set current time, when was run schedule class
        string UniqueStr = string.valueof(date.today().year())+'-'+string.valueof(date.today().month())+'-'+string.valueof(date.today().day())+'_'+string.valueof(RightNow.hour())+':'+string.valueof(RightNow.minute())+':'+string.valueof(RightNow.second());
        // Setting time when will be running schedule class
        system.schedule('AdPoint_JobsSched '+UniqueStr, GetCron(), new AdPoint_JobsSched());
    }
}