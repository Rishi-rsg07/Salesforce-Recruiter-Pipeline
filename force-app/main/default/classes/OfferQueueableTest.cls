@isTest
private class OfferQueueableTest {

    private static Job_Application__c offerApplication() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        // Inserted directly as Extend Offer, so the update trigger does not fire yet
        Job_Application__c app = new Job_Application__c(
            Candidate__c = cand.Id, Position__c = pos.Id, Status__c = 'Extend Offer');
        insert app;
        return app;
    }

    @isTest
    static void movingToExtendOfferQueuesTheOfferTask() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);

        Test.startTest();
        app.Status__c = 'Extend Offer';
        update app;
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Task
                                WHERE WhatId = :app.Id AND Subject LIKE 'Send offer letter%']);
    }

    @isTest
    static void otherEditsDoNotQueueAnything() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);

        Test.startTest();
        app.Status__c = 'Schedule Interview';
        update app;
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Task WHERE WhatId = :app.Id]);
    }

    @isTest
    static void offerTaskJobDoesNotCreateDuplicates() {
        Job_Application__c app = offerApplication();
        OfferTaskQueueable job = new OfferTaskQueueable(new List<Id>{ app.Id });

        job.execute(null);
        job.execute(null);

        System.assertEquals(1, [SELECT COUNT() FROM Task
                                WHERE WhatId = :app.Id AND Subject LIKE 'Send offer letter%']);
    }

    @isTest
    static void followUpJobCreatesTheSecondTask() {
        Job_Application__c app = offerApplication();

        Test.startTest();
        System.enqueueJob(new OfferFollowUpQueueable(new List<Id>{ app.Id }));
        Test.stopTest();

        List<Task> tasks = [SELECT ActivityDate FROM Task
                            WHERE WhatId = :app.Id AND Subject LIKE 'Follow up on offer%'];
        System.assertEquals(1, tasks.size());
        System.assertEquals(Date.today().addDays(7), tasks[0].ActivityDate);
    }

    @isTest
    static void jobSkipsApplicationsNoLongerInExtendOffer() {
        Job_Application__c app = offerApplication();
        app.Status__c = 'Rejected';
        update app;

        new OfferTaskQueueable(new List<Id>{ app.Id }).execute(null);

        System.assertEquals(0, [SELECT COUNT() FROM Task WHERE WhatId = :app.Id]);
    }
}