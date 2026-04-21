trigger ReportExportTrigger on Report_Export__c (after insert, after update, before delete) {
    if(Trigger.isInsert && Trigger.isAfter){
        ReportExportTriggerHandler.OnAfterInsert(Trigger.new, Trigger.newMap);
    }
    else if(Trigger.isUpdate && Trigger.isAfter){
        ReportExportTriggerHandler.OnAfterUpdate(Trigger.old, Trigger.new, Trigger.newMap);
    }
    else if(Trigger.isDelete && Trigger.isBefore){
        ReportExportTriggerHandler.OnBeforeDelete(Trigger.old, Trigger.oldMap);
    }   
}