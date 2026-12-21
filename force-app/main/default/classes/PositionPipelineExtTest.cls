@isTest
private class PositionPipelineExtTest {
    @isTest
    static void groupsApplicationsByStatus() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        RecruiterTestData.createApplication(cand.Id, pos.Id);

        Test.startTest();
        PositionPipelineExt ext =
            new PositionPipelineExt(new ApexPages.StandardController(pos));
        Test.stopTest();

        System.assertEquals(4, ext.columns.size(), 'Four status columns expected');
        System.assertEquals(1, ext.totalApps);
        System.assertEquals('Review Resume', ext.columns[0].label);
        System.assertEquals(1, ext.columns[0].total);
    }

    @isTest
    static void emptyPositionHasNoApplications() {
        Position__c pos = RecruiterTestData.createPosition();

        PositionPipelineExt ext =
            new PositionPipelineExt(new ApexPages.StandardController(pos));

        System.assertEquals(0, ext.totalApps);
    }
}