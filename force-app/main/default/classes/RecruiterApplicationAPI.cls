@RestResource(urlMapping='/recruiter/applications/*')
global with sharing class RecruiterApplicationAPI {

    private static void respond(Integer code, Map<String, Object> body) {
        RestContext.response.statusCode = code;
        RestContext.response.addHeader('Content-Type', 'application/json');
        RestContext.response.responseBody = Blob.valueOf(JSON.serialize(body));
    }

    @HttpPost
    global static void createApplication(
            String positionId, String fullName, String email, String phone,
            String city, String state, String pinCode, String country,
            Decimal experience, String education, String coverLetter) {

        Map<String, Object> result = new Map<String, Object>();
        Savepoint sp = Database.setSavepoint();
        try {
            Candidate__c cand = new Candidate__c(
                Candidate_Name__c = fullName,
                Email__c = email,
                Phone__c = phone,
                City__c = city,
                State__c = state,
                Pinl_Code__c = pinCode,
                Country__c = country,
                Experience_In_Years__c = experience,
                Education__c = education
            );
            insert cand;

            Job_Application__c app = new Job_Application__c(
                Candidate__c = cand.Id,
                Position__c = positionId,
                Status__c = 'Review Resume',
                Cover_Letter__c = coverLetter
            );
            insert app;

            result.put('candidateId', cand.Id);
            result.put('applicationId', app.Id);
            respond(201, result);
        } catch (DmlException e) {
            Database.rollback(sp);
            result.put('error', e.getDmlMessage(0));
            respond(400, result);
        } catch (Exception e) {
            Database.rollback(sp);
            result.put('error', e.getMessage());
            respond(400, result);
        }
    }

    @HttpPatch
    global static void updateStatus(String applicationId, String status) {
        Map<String, Object> result = new Map<String, Object>();
        try {
            Job_Application__c app = [SELECT Id FROM Job_Application__c WHERE Id = :applicationId LIMIT 1];
            app.Status__c = status;
            update app;
            result.put('applicationId', app.Id);
            result.put('status', status);
            respond(200, result);
        } catch (Exception e) {
            result.put('error', e.getMessage());
            respond(400, result);
        }
    }

    @HttpGet
    global static void getScorecard() {
        Map<String, Object> result = new Map<String, Object>();
        String appId = RestContext.request.requestURI.substringAfterLast('/');
        List<Job_Application__c> apps = [
            SELECT Id, Name, Status__c, No_of_Reviews__c, Avg_Rating_Number__c,
                   Candidate__r.Candidate_Name__c
            FROM Job_Application__c WHERE Id = :appId LIMIT 1];
        if (apps.isEmpty()) {
            result.put('error', 'Application not found');
            respond(404, result);
            return;
        }
        result.put('application', apps[0].Name);
        result.put('candidate', apps[0].Candidate__r.Candidate_Name__c);
        result.put('status', apps[0].Status__c);
        result.put('reviews', apps[0].No_of_Reviews__c);
        result.put('averageRating', apps[0].Avg_Rating_Number__c);
        respond(200, result);
    }
}