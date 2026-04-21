@isTest (seeAllData=true)
private class TestReportExportTriggerHandler {
        
    static testmethod void testInsertWeekly() {
        Test.startTest();
        
        Report r = [SELECT Id, Name FROM Report LIMIT 1];
        
        Date d = Date.today();
        Datetime sd = Datetime.newinstance(d.year()-1, d.month(), d.day(), 1, 0, 0);
        Date ed = Date.newinstance(d.year()+1, d.month(), d.day());
        
        Date scheduledDate = d.addDays(2);
        DateTime scheduledDateTime = (DateTime)scheduledDate;
        Report_Export__c re = new Report_Export__c(Report_Id__c=r.Id, Start__c=sd, End__c=ed, Frequency__c='Weekly', Day_of_week__c=scheduledDateTime.format('EEEE'));
        insert re;        

        re =  [SELECT Id, LastExecutedDate__c, CronTriggerId__c FROM Report_Export__c WHERE Id= :re.Id];

        String dayWeek = String.valueOf(Integer.valueOf(scheduledDateTime.format('u'))+1);
        if(dayWeek == '8') {
            dayWeek = '1';
        }        
        String CRON_EXP = '0 0 1 ? * '+dayWeek;       
        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :re.CronTriggerId__c];
        
        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, ct.CronExpression); 
        
        // Verify the next time the job will run
        System.assertEquals(String.valueOf(Datetime.newinstance(scheduledDate.year(), scheduledDate.month(), scheduledDate.day(), 1, 0, 0)), String.valueOf(ct.NextFireTime));
        // Verify the scheduled job hasn't run yet.
        System.assertEquals(re.LastExecutedDate__c, null);
        Test.stopTest();       
        
        // The scheduled job has executed after Test.stopTest(),
        re =  [SELECT Id, LastExecutedDate__c FROM Report_Export__c WHERE Id= :re.Id];
        System.assertNotEquals(re.LastExecutedDate__c, null);
    }
    
    static testmethod void testInsertMonthly() {
        Test.startTest();
        
        Report r = [SELECT Id, Name FROM Report LIMIT 1];
        
        Date d = Date.today();
        Datetime sd = Datetime.newinstance(d.year()-1, d.month(), d.day(), 1, 0, 0);
        
        Date scheduledDate = d.addDays(2);
        Report_Export__c re = new Report_Export__c(Report_Id__c=r.Id, Start__c=sd, Frequency__c='Monthly', Day_of_month__c=String.valueOf(scheduledDate.day()));
        insert re;        

        re =  [SELECT Id, LastExecutedDate__c, CronTriggerId__c FROM Report_Export__c WHERE Id= :re.Id];

        String CRON_EXP = '0 0 1 '+String.valueOf(scheduledDate.day())+' * ?';       
        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :re.CronTriggerId__c];
        
        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, ct.CronExpression); 
        
        // Verify the next time the job will run
        System.assertEquals(String.valueOf(Datetime.newinstance(scheduledDate.year(), scheduledDate.month(), scheduledDate.day(), 1, 0, 0)), String.valueOf(ct.NextFireTime));
        // Verify the scheduled job hasn't run yet.
        System.assertEquals(re.LastExecutedDate__c, null);
        Test.stopTest();       
        
        // The scheduled job has executed after Test.stopTest(),
        re =  [SELECT Id, LastExecutedDate__c FROM Report_Export__c WHERE Id= :re.Id];
        System.assertNotEquals(re.LastExecutedDate__c, null);

        System.abortJob(ct.Id);
        delete re;
    }    
}