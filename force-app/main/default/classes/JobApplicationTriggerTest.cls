@isTest
private class JobApplicationTriggerTest {

    @isTest
    static void secondApplicationForSamePositionIsBlocked() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        RecruiterTestData.createApplication(cand.Id, pos.Id);

        Job_Application__c duplicate = new Job_Application__c(
            Candidate__c = cand.Id, Position__c = pos.Id, Status__c = 'Review Resume');
        Database.SaveResult result = Database.insert(duplicate, false);

        System.assert(!result.isSuccess());
        System.assert(result.getErrors()[0].getMessage().contains('already applied'));
    }

    @isTest
    static void sameCandidateCanApplyToADifferentPosition() {
        Position__c pos1 = RecruiterTestData.createPosition();
        Position__c pos2 = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        RecruiterTestData.createApplication(cand.Id, pos1.Id);

        Job_Application__c other = new Job_Application__c(
            Candidate__c = cand.Id, Position__c = pos2.Id, Status__c = 'Review Resume');
        Database.SaveResult result = Database.insert(other, false);

        System.assert(result.isSuccess());
    }

    @isTest
    static void duplicatesInsideOneBulkInsertAreCaught() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();

        List<Job_Application__c> apps = new List<Job_Application__c>{
            new Job_Application__c(Candidate__c = cand.Id, Position__c = pos.Id, Status__c = 'Review Resume'),
            new Job_Application__c(Candidate__c = cand.Id, Position__c = pos.Id, Status__c = 'Review Resume')
        };
        List<Database.SaveResult> results = Database.insert(apps, false);

        System.assert(results[0].isSuccess(), 'The first one should pass');
        System.assert(!results[1].isSuccess(), 'The second one should be rejected');
    }

    @isTest
    static void bulkInsertOfDistinctApplicationsSucceeds() {
        Position__c pos = RecruiterTestData.createPosition();

        List<Candidate__c> cands = new List<Candidate__c>();
        for (Integer i = 0; i < 50; i++) {
            cands.add(new Candidate__c(
                Candidate_Name__c = 'Bulk Candidate ' + i,
                Email__c = 'bulk.candidate' + i + '@example.com',
                Phone__c = '91000' + (10000 + i),
                City__c = 'Gurugram', State__c = 'Haryana', Pinl_Code__c = '122001',
                Country__c = 'India', Experience_In_Years__c = 2, Education__c = 'B.Tech'));
        }
        insert cands;

        List<Job_Application__c> apps = new List<Job_Application__c>();
        for (Candidate__c c : cands) {
            apps.add(new Job_Application__c(
                Candidate__c = c.Id, Position__c = pos.Id, Status__c = 'Review Resume'));
        }

        Test.startTest();
        List<Database.SaveResult> results = Database.insert(apps, false);
        Test.stopTest();

        for (Database.SaveResult r : results) {
            System.assert(r.isSuccess());
        }
    }

    @isTest
    static void movingAnApplicationOntoAnExistingPairIsBlocked() {
        Position__c pos1 = RecruiterTestData.createPosition();
        Position__c pos2 = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        RecruiterTestData.createApplication(cand.Id, pos1.Id);
        Job_Application__c second = RecruiterTestData.createApplication(cand.Id, pos2.Id);

        second.Position__c = pos1.Id;
        Database.SaveResult result = Database.update(second, false);

        System.assert(!result.isSuccess());
    }

    @isTest
    static void editingOtherFieldsDoesNotTriggerTheGuard() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);

        app.Status__c = 'Schedule Interview';
        Database.SaveResult result = Database.update(app, false);

        System.assert(result.isSuccess());
    }
}