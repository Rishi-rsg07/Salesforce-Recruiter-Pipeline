public class StalePositionBatch implements Database.Batchable<SObject>, Database.Stateful {

    private Integer thresholdDays;
    private Integer tasksCreated = 0;
    private Integer positionsChecked = 0;

    public StalePositionBatch() {
        this(30);
    }

    public StalePositionBatch(Integer thresholdDays) {
        this.thresholdDays = thresholdDays;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Date cutoff = Date.today().addDays(-thresholdDays);
        return Database.getQueryLocator([
            SELECT Id, Name, OwnerId, Open_Date__c
            FROM Position__c
            WHERE Status__c = 'Open (Approved)'
              AND Open_Date__c <= :cutoff
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Position__c> scope) {
        positionsChecked += scope.size();

        // One query finds positions that already have an open follow-up task
        Set<Id> alreadyFlagged = new Set<Id>();
        for (Task t : [SELECT WhatId FROM Task
                       WHERE WhatId IN :scope
                         AND Subject = 'Stale position follow-up'
                         AND IsClosed = false]) {
            alreadyFlagged.add(t.WhatId);
        }

        List<Task> newTasks = new List<Task>();
        for (Position__c p : scope) {
            if (alreadyFlagged.contains(p.Id)) {
                continue;
            }
            // Tasks can only be assigned to users, not queues (user Ids start with 005)
            if (!String.valueOf(p.OwnerId).startsWith('005')) {
                continue;
            }
            Integer daysOpen = p.Open_Date__c.daysBetween(Date.today());
            newTasks.add(new Task(
                Subject = 'Stale position follow-up',
                Description = p.Name + ' has been open for ' + daysOpen
                    + ' days. Review the applications or close the position.',
                WhatId = p.Id,
                OwnerId = p.OwnerId,
                ActivityDate = Date.today().addDays(2),
                Status = 'Not Started',
                Priority = 'Normal'
            ));
        }

        if (!newTasks.isEmpty()) {
            insert newTasks;
            tasksCreated += newTasks.size();
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('StalePositionBatch finished. Positions checked: '
            + positionsChecked + ', tasks created: ' + tasksCreated);
    }
}