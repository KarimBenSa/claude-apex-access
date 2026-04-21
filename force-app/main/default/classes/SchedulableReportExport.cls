/*********************************************************************************************************
 * Description      : Class scheduled to update the Report Export to fire Workflow Rule to Send Report Export
 * @author          : Thibault Jacobs
 * @since           : April, 2015
 * Copyright 2015 ABSI. All rights reserved. 
 *********************************************************************************************************/
global class SchedulableReportExport implements Schedulable {
    @TestVisible private String reportExportId;
    
    public SchedulableReportExport(String reportExportId) {
        this.reportExportId = reportExportId;
    }
    
    global void execute(SchedulableContext ctx) {
        List<Report_Export__c> reStart = [SELECT Id, Name, Start__c, End__c FROM Report_Export__c WHERE Id = :reportExportId AND Start__c <= TODAY];
        Id cronTriggerId = ctx.getTriggerID();
        if (reStart.size() > 0) {
            if (reStart.get(0).End__c != null) {
                List<Report_Export__c> reEnd = [SELECT Id, Name, Start__c, End__c FROM Report_Export__c WHERE Id = :reportExportId AND End__c >= TODAY];
                if (reEnd.size()  > 0) {
                    reEnd.get(0).LastExecutedDate__c = Datetime.now();
                    CronTrigger ct = [SELECT Id, NextFireTime FROM CronTrigger WHERE Id=:cronTriggerId];
                    reEnd.get(0).NextFireTime__c = ct.NextFireTime;
                    update reEnd;
                } else {
                    System.abortJob(cronTriggerId);
                }
            } else {
                reStart.get(0).LastExecutedDate__c = Datetime.now();
                CronTrigger ct = [SELECT Id, NextFireTime FROM CronTrigger WHERE Id=:cronTriggerId];
                reStart.get(0).NextFireTime__c = ct.NextFireTime;
                update reStart;
            }
        }
     }
}