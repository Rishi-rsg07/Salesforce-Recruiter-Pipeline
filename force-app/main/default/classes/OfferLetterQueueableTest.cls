@isTest
private class OfferLetterQueueableTest {

    private static Job_Application__c offerApplication() {
        Position__c pos = RecruiterTestData.createPosition();
        Candidate__c cand = RecruiterTestData.createCandidate();
        Job_Application__c app = new Job_Application__c(
            Candidate__c = cand.Id, Position__c = pos.Id, Status__c = 'Extend Offer');
        insert app;
        return app;
    }

    private static Integer storedLetters(Id appId) {
        return [SELECT COUNT() FROM ContentDocumentLink
                WHERE LinkedEntityId = :appId AND ContentDocument.Title LIKE 'Offer Letter%'];
    }

    @isTest
    static void sendsTheLetterAndStoresIt() {
        Job_Application__c app = offerApplication();

        new OfferLetterQueueable(new List<Id>{ app.Id }).execute(null);

        System.assertEquals(1, Limits.getEmailInvocations());
        System.assertEquals(1, storedLetters(app.Id));
    }

    @isTest
    static void doesNotSendTheLetterTwice() {
        Job_Application__c app = offerApplication();
        OfferLetterQueueable job = new OfferLetterQueueable(new List<Id>{ app.Id });

        job.execute(null);
        job.execute(null);

        System.assertEquals(1, Limits.getEmailInvocations());
        System.assertEquals(1, storedLetters(app.Id));
    }

    @isTest
    static void ignoresApplicationsNoLongerInExtendOffer() {
        Job_Application__c app = offerApplication();
        app.Status__c = 'Rejected';
        update app;

        new OfferLetterQueueable(new List<Id>{ app.Id }).execute(null);

        System.assertEquals(0, Limits.getEmailInvocations());
        System.assertEquals(0, storedLetters(app.Id));
    }
}