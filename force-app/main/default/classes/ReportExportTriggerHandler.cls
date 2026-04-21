/*********************************************************************************************************
 * Description      : Trigger to schedule the Report Export
 * @author          : Thibault Jacobs
 * @since           : April, 2015
 * Copyright 2015 ABSI. All rights reserved. 
 *********************************************************************************************************/
public class ReportExportTriggerHandler {
    public static void OnAfterInsert(List<Report_Export__c> TriggerNew, Map<Id, Report_Export__c> TriggerNewMap) {
        scheduleReportExport(TriggerNew, TriggerNewMap);
    }
    
    public static void OnAfterUpdate(List<Report_Export__c> TriggerOld, List<Report_Export__c> TriggerNew, Map<Id, Report_Export__c> TriggerNewMap) {
        
    }
    
    public static void OnBeforeDelete(List<Report_Export__c> TriggerOld, Map<Id, Report_Export__c> TriggerOldMap) {
        for (Report_Export__c reportExport : TriggerOld) {
            try {
                System.abortJob(reportExport.CronTriggerId__c);
            } catch (System.StringException e) {
                // Job has already been cancelled
            }   
        }
    }    
    
    public static void scheduleReportExport(List<Report_Export__c> TriggerNew, Map<Id,Report_Export__c> TriggerNewMap){
        Map<String,String> weekDays = new Map<String,String>();
        weekDays.put('Sunday','1');
        weekDays.put('Monday','2');
        weekDays.put('Tuesday','3');
        weekDays.put('Wednesday','4');
        weekDays.put('Thursday','5');
        weekDays.put('Friday','6');
        weekDays.put('Saturday','7');
        
        Map<String,String> weeks = new Map<String,String>();
        weeks.put('the 1st','1');
        weeks.put('the 2nd','2');
        weeks.put('the 3rd','3');
        weeks.put('the 4th','4');
        
        Map<id,Report> reports = new  Map<id,Report>([SELECT Id, Name FROM Report]);
        
        Map<Id,Report_Export__c> mapReportExports = new Map<Id,Report_Export__c>([SELECT Id, Name, CronTriggerId__c, Report_Id__c, Report_Name__c FROM Report_Export__c WHERE Id IN :TriggerNewMap.keySet()]);
        for (Report_Export__c reportExport : TriggerNew) {
            String hour = String.valueOf(reportExport.Start__c.hour());
            String minute = String.valueOf(reportExport.Start__c.minute());
            String second = String.valueOf(reportExport.Start__c.second());
            
            String sch = second + ' ' + minute + ' ' + hour;
            // System.debug(reportExport.Frequency__c); 
            // System.debug(reportExport.Day_of_week__c); 
            if (reportExport.Frequency__c == 'Weekly') {
                List<String> days = reportExport.Day_of_week__c.split(';');
                List<String> daysIndex = new List<String>();
                for (String day : days) {
                    daysIndex.add(weekDays.get(day));
                }
                sch = sch + ' ? * ' +  String.join(daysIndex, ','); 
            } else if (reportExport.Frequency__c == 'Monthly') {
                if (reportExport.Day_of_month__c != null) {
                    if (reportExport.Day_of_month__c == 'last') {
                        sch = sch + ' L * ?';
                    } else {
                        sch = sch + ' ' + reportExport.Day_of_month__c + ' * ?';
                    }              
                } else if (reportExport.Week_month__c != null) {
                    if (reportExport.Week_month__c == 'the last') {
                        sch = sch + ' ? * ' + weekDays.get(reportExport.Day_of_week_month__c) + 'L';
                    } else {
                        sch = sch + ' ? * ' + weekDays.get(reportExport.Day_of_week_month__c) + '#' + weeks.get(reportExport.Week_month__c);
                    }
                }
            }
            System.debug(sch);
            
            SchedulableReportExport sre = new SchedulableReportExport(reportExport.Id);
            String jobId = system.schedule('Report Export ' + reportExport.Name, sch, sre); 
            CronTrigger ct = [SELECT Id, NextFireTime FROM CronTrigger WHERE Id=:jobId];
            
            Report_Export__c re = mapReportExports.get(reportExport.Id);
            re.CronTriggerId__c = jobId;
            re.NextFireTime__c = ct.NextFireTime;
            re.Report_Name__c = reports.get(re.Report_Id__c).Name;
        }
        update mapReportExports.values();
    }
}