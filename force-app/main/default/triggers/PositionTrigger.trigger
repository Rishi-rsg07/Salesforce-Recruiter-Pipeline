trigger PositionTrigger on Position__c (before delete, after update) {
    if (Trigger.isBefore && Trigger.isDelete) {
        PositionTriggerHandler.beforeDelete(Trigger.old);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        PositionTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
    }
}