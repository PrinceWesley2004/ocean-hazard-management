trigger HazardReportTrigger on Hazard_Report__c (after insert, after update) {
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            HazardReportHandler.handleAfterInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            HazardReportHandler.handleAfterUpdate(
                Trigger.new,
                Trigger.oldMap
            );
        }
    }
}