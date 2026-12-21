public with sharing class ApplyFormController {
    public Candidate__c candidate { get; set; }
    public Job_Application__c application { get; set; }
    public Position__c position { get; private set; }

    public ApplyFormController() {
        candidate = new Candidate__c();
        application = new Job_Application__c();
        try {
            String rawId = ApexPages.currentPage().getParameters().get('id');
            position = [SELECT Id, Name FROM Position__c WHERE Id = :rawId LIMIT 1];
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,
                'We could not find that position.'));
        }
    }

    public PageReference submit() {
        if (position == null) {
            return null;
        }
        if (String.isBlank(candidate.Email__c)) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,
                'Please enter your email address.'));
            return null;
        }
        application.Position__c = position.Id;
        application.Status__c = 'Review Resume';
        try {
            ApplicationSaver.save(candidate, application);
        } catch (DmlException e) {
            ApexPages.addMessages(e);
            return null;
        }
        return Page.ThankYou;
    }
}