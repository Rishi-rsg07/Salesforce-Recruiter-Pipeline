public class OfferTaskQueueable implements Queueable {

    private List<Id> applicationIds;

    public OfferTaskQueueable(List<Id> applicationIds) {
        this.applicationIds = applicationIds;
    }

    public void execute(QueueableContext context) {
        List<Job_Application__c> apps = [
            SELECT Id, OwnerId, Candidate__r.Candidate_Name__c, Position__r.Name
            FROM Job_Application__c
            WHERE Id IN :applicationIds AND Status__c = 'Extend Offer'];

        Set<Id> alreadyHasTask = new Set<Id>();
        for (Task t : [SELECT WhatId FROM Task
                       WHERE WhatId IN :applicationIds
                         AND Subject LIKE 'Send offer letter%']) {
            alreadyHasTask.add(t.WhatId);
        }

        List<Task> tasks = new List<Task>();
        for (Job_Application__c app : apps) {
            if (alreadyHasTask.contains(app.Id)
                    || !String.valueOf(app.OwnerId).startsWith('005')) {
                continue;
            }
            tasks.add(new Task(
                Subject = 'Send offer letter - ' + app.Candidate__r.Candidate_Name__c,
                Description = 'Prepare and send the offer for ' + app.Position__r.Name + '.',
                WhatId = app.Id,
                OwnerId = app.OwnerId,
                ActivityDate = Date.today().addDays(2),
                Status = 'Not Started',
                Priority = 'High'
            ));
        }
        if (!tasks.isEmpty()) {
            insert tasks;
        }
        if (!apps.isEmpty() && !Test.isRunningTest()) {
            System.enqueueJob(new OfferFollowUpQueueable(
                new List<Id>(new Map<Id, Job_Application__c>(apps).keySet())));
        }
    }
}