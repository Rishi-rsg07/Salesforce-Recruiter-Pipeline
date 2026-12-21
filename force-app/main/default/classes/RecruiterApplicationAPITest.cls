@isTest
private class RecruiterApplicationAPITest {

    private static void setUpRequest(String method, String uri) {
        RestRequest req = new RestRequest();
        req.requestURI = uri;
        req.httpMethod = method;
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    private static Map<String, Object> responseBody() {
        return (Map<String, Object>) JSON.deserializeUntyped(
            RestContext.response.responseBody.toString());
    }

    @isTest
    static void postCreatesCandidateAndApplication() {
        Position__c pos = RecruiterTestData.createPosition();
        setUpRequest('POST', '/services/apexrest/recruiter/applications/');

        Test.startTest();
        RecruiterApplicationAPI.createApplication(pos.Id, 'API Candidate',
            'api.candidate@example.com', '9000099001', 'Gurugram', 'Haryana',
            '122001', 'India', 2, 'B.Tech', 'Created via API');
        Test.stopTest();

        System.assertEquals(201, RestContext.response.statusCode);
        System.assertNotEquals(null, responseBody().get('applicationId'));
        System.assertEquals(1, [SELECT COUNT() FROM Candidate__c
                                WHERE Email__c = 'api.candidate@example.com']);
    }

    @isTest
    static void postWithBadPositionRollsBack() {
        setUpRequest('POST', '/services/apexrest/recruiter/applications/');

        Test.startTest();
        RecruiterApplicationAPI.createApplication('not-an-id', 'Bad Request',
            'bad.request@example.com', '9000099002', 'Gurugram', 'Haryana',
            '122001', 'India', 2, 'B.Tech', 'Should fail');
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals(0, [SELECT COUNT() FROM Candidate__c
                                WHERE Email__c = 'bad.request@example.com'],
                            'The savepoint should have rolled the candidate back');
    }

    @isTest
    static void getReturnsScorecard() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);
        setUpRequest('GET', '/services/apexrest/recruiter/applications/' + app.Id);

        RecruiterApplicationAPI.getScorecard();

        System.assertEquals(200, RestContext.response.statusCode);
        System.assertEquals('Review Resume', responseBody().get('status'));
    }

    @isTest
    static void getUnknownApplicationReturns404() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);
        String deletedId = app.Id;
        delete app;
        setUpRequest('GET', '/services/apexrest/recruiter/applications/' + deletedId);

        RecruiterApplicationAPI.getScorecard();

        System.assertEquals(404, RestContext.response.statusCode);
    }

    @isTest
    static void patchUpdatesStatus() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = RecruiterTestData.createApplication(cand.Id, pos.Id);
        setUpRequest('PATCH', '/services/apexrest/recruiter/applications/');

        RecruiterApplicationAPI.updateStatus(app.Id, 'Schedule Interview');

        System.assertEquals(200, RestContext.response.statusCode);
        System.assertEquals('Schedule Interview',
            [SELECT Status__c FROM Job_Application__c WHERE Id = :app.Id].Status__c);
    }

    @isTest
    static void patchWithBadIdReturns400() {
        setUpRequest('PATCH', '/services/apexrest/recruiter/applications/');

        RecruiterApplicationAPI.updateStatus('not-an-id', 'Schedule Interview');

        System.assertEquals(400, RestContext.response.statusCode);
    }
}