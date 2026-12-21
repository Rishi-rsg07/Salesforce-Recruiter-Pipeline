trigger JobApplicationTrigger on Job_Application__c (before insert, before update, after update) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            JobApplicationTriggerHandler.onBeforeInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            JobApplicationTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    } else if (Trigger.isAfter && Trigger.isUpdate) {
        JobApplicationTriggerHandler.onAfterUpdate(Trigger.new, Trigger.oldMap);
    }
}