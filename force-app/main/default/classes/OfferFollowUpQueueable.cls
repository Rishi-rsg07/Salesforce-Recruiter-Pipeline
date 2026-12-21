public class OfferFollowUpQueueable implements Queueable {

    private List<Id> applicationIds;

    public OfferFollowUpQueueable(List<Id> applicationIds) {
        this.applicationIds = applicationIds;
    }

    public void execute(QueueableContext context) {
        List<Job_Application__c> apps = [
            SELECT Id, OwnerId, Candidate__r.Candidate_Name__c
            FROM Job_Application__c
            WHERE Id IN :applicationIds AND Status__c = 'Extend Offer'];

        Set<Id> alreadyHasTask = new Set<Id>();
        for (Task t : [SELECT WhatId FROM Task
                       WHERE WhatId IN :applicationIds
                         AND Subject LIKE 'Follow up on offer%']) {
            alreadyHasTask.add(t.WhatId);
        }

        List<Task> tasks = new List<Task>();
        for (Job_Application__c app : apps) {
            if (alreadyHasTask.contains(app.Id)
                    || !String.valueOf(app.OwnerId).startsWith('005')) {
                continue;
            }
            tasks.add(new Task(
                Subject = 'Follow up on offer - ' + app.Candidate__r.Candidate_Name__c,
                Description = 'Check whether the candidate has responded to the offer.',
                WhatId = app.Id,
                OwnerId = app.OwnerId,
                ActivityDate = Date.today().addDays(7),
                Status = 'Not Started',
                Priority = 'Normal'
            ));
        }
        if (!tasks.isEmpty()) {
            insert tasks;
        }
    }
}