@isTest
private class ApplicationListControllerTest {

    @TestSetup
    static void setup() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        RecruiterTestData.createApplication(cand.Id, pos.Id);
    }

    @isTest
    static void returnsAllApplicationsWithNoFilters() {
        List<ApplicationListController.ApplicationRow> rows =
            ApplicationListController.getApplications('ALL', '', 0);
        System.assertEquals(1, rows.size());
        System.assertEquals('Review Resume', rows[0].status);
    }

    @isTest
    static void filtersByStatus() {
        System.assertEquals(1, ApplicationListController.getApplications('Review Resume', '', 0).size());
        System.assertEquals(0, ApplicationListController.getApplications('Rejected', '', 0).size());
    }

    @isTest
    static void filtersByCandidateName() {
        System.assertEquals(1, ApplicationListController.getApplications('ALL', 'Test Candidate', 0).size());
        System.assertEquals(0, ApplicationListController.getApplications('ALL', 'zzz-no-match', 0).size());
    }

    @isTest
    static void ratingFilterExcludesApplicationsWithoutReviews() {
        System.assertEquals(0, ApplicationListController.getApplications('ALL', '', 3).size());
    }
}