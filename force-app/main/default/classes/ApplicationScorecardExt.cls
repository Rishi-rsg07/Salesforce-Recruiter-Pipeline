public with sharing class ApplicationScorecardExt {

    public Job_Application__c app { get; private set; }
    public List<Review__c> reviews { get; private set; }
    public String generatedOn { get; private set; }
    public String verdict { get; private set; }

    public ApplicationScorecardExt(ApexPages.StandardController stdController) {
        Id appId = stdController.getId();

        app = [SELECT Id, Name, Status__c, No_of_Reviews__c, Avg_Rating_Number__c,
                      Highest_Rating__c, Lowest_Rating__c,
                      Candidate__r.Candidate_Name__c, Candidate__r.Email__c,
                      Position__r.Name
               FROM Job_Application__c WHERE Id = :appId LIMIT 1];

        reviews = [SELECT Name, Rating__c, CreatedDate
                   FROM Review__c
                   WHERE Job_Application__c = :appId
                   ORDER BY CreatedDate];

        generatedOn = DateTime.now().format('dd MMM yyyy, HH:mm');

        if (app.No_of_Reviews__c == null || app.No_of_Reviews__c == 0
                || app.Avg_Rating_Number__c == null) {
            verdict = 'No reviews yet';
        } else if (app.Avg_Rating_Number__c > 3) {
            verdict = 'Meets the offer threshold (average above 3)';
        } else {
            verdict = 'Below the offer threshold (average 3 or lower)';
        }
    }
}