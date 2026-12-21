public with sharing class JobApplicationTriggerHandler {

    public static void onBeforeInsert(List<Job_Application__c> newList) {
        preventDuplicates(newList, new Set<Id>());
    }

    public static void onBeforeUpdate(List<Job_Application__c> newList,
                                      Map<Id, Job_Application__c> oldMap) {
        List<Job_Application__c> changed = new List<Job_Application__c>();
        for (Job_Application__c app : newList) {
            Job_Application__c old = oldMap.get(app.Id);
            if (app.Candidate__c != old.Candidate__c || app.Position__c != old.Position__c) {
                changed.add(app);
            }
        }
        if (!changed.isEmpty()) {
            preventDuplicates(changed, oldMap.keySet());
        }
    }

public static void onAfterUpdate(List<Job_Application__c> newList,
                                 Map<Id, Job_Application__c> oldMap) {
    List<Id> offerIds = new List<Id>();
    for (Job_Application__c app : newList) {
        if (app.Status__c == 'Extend Offer'
                && oldMap.get(app.Id).Status__c != 'Extend Offer') {
            offerIds.add(app.Id);
        }
    }
    if (!offerIds.isEmpty()) {
        System.enqueueJob(new OfferTaskQueueable(offerIds));
        System.enqueueJob(new OfferLetterQueueable(offerIds));
    }
}

    private static String keyOf(Job_Application__c app) {
        return app.Candidate__c + '|' + app.Position__c;
    }

    private static void preventDuplicates(List<Job_Application__c> apps, Set<Id> ignoreIds) {
        Set<Id> candidateIds = new Set<Id>();
        Set<Id> positionIds = new Set<Id>();
        for (Job_Application__c app : apps) {
            if (app.Candidate__c != null && app.Position__c != null) {
                candidateIds.add(app.Candidate__c);
                positionIds.add(app.Position__c);
            }
        }
        if (candidateIds.isEmpty()) {
            return;
        }

        Set<String> existingKeys = new Set<String>();
        for (Job_Application__c existing : [
                SELECT Candidate__c, Position__c
                FROM Job_Application__c
                WHERE Candidate__c IN :candidateIds
                  AND Position__c IN :positionIds
                  AND Id NOT IN :ignoreIds]) {
            existingKeys.add(keyOf(existing));
        }

        Set<String> seenInBatch = new Set<String>();
        for (Job_Application__c app : apps) {
            if (app.Candidate__c == null || app.Position__c == null) {
                continue;
            }
            String key = keyOf(app);
            if (existingKeys.contains(key) || seenInBatch.contains(key)) {
                app.Candidate__c.addError('This candidate has already applied for this position.');
            } else {
                seenInBatch.add(key);
            }
        }
    }
}