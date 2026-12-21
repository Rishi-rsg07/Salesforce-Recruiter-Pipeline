@isTest
private class ApplicationScorecardExtTest {

    @isTest
    static void applicationWithoutReviewsShowsPlaceholder() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);

        ApplicationScorecardExt ext =
            new ApplicationScorecardExt(new ApexPages.StandardController(app));

        System.assertEquals('No reviews yet', ext.verdict);
        System.assertEquals(0, ext.reviews.size());
        System.assertNotEquals(null, ext.generatedOn);
    }

    @isTest
    static void highRatingMeetsTheThreshold() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);

        Test.startTest();
        insert new Review__c(Job_Application__c = app.Id, Rating__c = 5);
        Test.stopTest();

        ApplicationScorecardExt ext =
            new ApplicationScorecardExt(new ApexPages.StandardController(app));

        System.assertEquals(1, ext.reviews.size());
        System.assert(ext.verdict.startsWith('Meets'));
    }
}