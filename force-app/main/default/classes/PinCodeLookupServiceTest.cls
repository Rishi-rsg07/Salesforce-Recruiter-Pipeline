@isTest
private class PinCodeLookupServiceTest {

    private class PinMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;
        PinMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            return res;
        }
    }

    private static final String HARYANA_BODY =
        '{"post code":"122001","country":"India","country abbreviation":"IN",'
        + '"places":[{"place name":"Gurgaon","longitude":"77.0","state":"Haryana",'
        + '"state abbreviation":"HR","latitude":"28.4"}]}';

    private static Candidate__c candidate() {
        return RecruiterTestData.createCandidate(); // pin 122001, Haryana, India
    }

    @isTest
    static void matchingStateIsReported() {
        Candidate__c c = candidate();
        Test.setMock(HttpCalloutMock.class, new PinMock(200, HARYANA_BODY));

        Test.startTest();
        PinCodeLookupService.LookupResult r = PinCodeLookupService.verifyCandidate(c.Id);
        Test.stopTest();

        System.assert(r.found);
        System.assert(r.stateMatches);
        System.assertEquals('Gurgaon', r.placeName);
    }

    @isTest
    static void differentStateIsFlagged() {
        Candidate__c c = candidate();
        c.State__c = 'Delhi';
        update c;
        Test.setMock(HttpCalloutMock.class, new PinMock(200, HARYANA_BODY));

        Test.startTest();
        PinCodeLookupService.LookupResult r = PinCodeLookupService.verifyCandidate(c.Id);
        Test.stopTest();

        System.assert(r.found);
        System.assert(!r.stateMatches);
    }

    @isTest
    static void unknownPinCodeReturnsNotFound() {
        Candidate__c c = candidate();
        Test.setMock(HttpCalloutMock.class, new PinMock(404, '{}'));

        Test.startTest();
        PinCodeLookupService.LookupResult r = PinCodeLookupService.verifyCandidate(c.Id);
        Test.stopTest();

        System.assert(!r.found);
        System.assertEquals('No place found for this pin code.', r.message);
    }

    @isTest
    static void badPinFormatSkipsTheCallout() {
        Candidate__c c = candidate();
        c.Pinl_Code__c = '12AB';
        update c;

        PinCodeLookupService.LookupResult r = PinCodeLookupService.verifyCandidate(c.Id);

        System.assert(!r.found);
        System.assertEquals('Pin code must be exactly 6 digits.', r.message);
    }
}