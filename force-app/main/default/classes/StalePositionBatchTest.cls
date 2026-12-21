@isTest
private class StalePositionBatchTest {

    private static Position__c createStalePosition() {
        Position__c pos = RecruiterTestData.createPosition();
        pos.Open_Date__c = Date.today().addDays(-40);
        update pos;
        return pos;
    }

    @isTest
    static void createsOneTaskForStalePosition() {
        Position__c pos = createStalePosition();

        Test.startTest();
        Database.executeBatch(new StalePositionBatch(30));
        Test.stopTest();

        List<Task> tasks = [SELECT Subject, OwnerId FROM Task WHERE WhatId = :pos.Id];
        System.assertEquals(1, tasks.size());
        System.assertEquals('Stale position follow-up', tasks[0].Subject);
    }

   @isTest
static void doesNotCreateDuplicateTasks() {
    Position__c pos = createStalePosition();
    List<Position__c> scope = [SELECT Id, Name, OwnerId, Open_Date__c
                               FROM Position__c WHERE Id = :pos.Id];

    StalePositionBatch batch = new StalePositionBatch(30);
    batch.execute(null, scope);
    batch.execute(null, scope);

    System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :pos.Id]);
}

    @isTest
    static void ignoresRecentPositions() {
        Position__c pos = RecruiterTestData.createPosition();

        Test.startTest();
        Database.executeBatch(new StalePositionBatch(30));
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Task WHERE WhatId = :pos.Id]);
    }

    @isTest
    static void schedulerRegistersTheJob() {
        Test.startTest();
        String jobId = System.schedule('Test Stale Positions',
            '0 0 9 * * ?', new StalePositionScheduler());
        Test.stopTest();

        CronTrigger ct = [SELECT CronExpression, TimesTriggered
                          FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals('0 0 9 * * ?', ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
    }
}