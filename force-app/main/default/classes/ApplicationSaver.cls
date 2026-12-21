public without sharing class ApplicationSaver {
    public static void save(Candidate__c cand, Job_Application__c app) {
        Savepoint sp = Database.setSavepoint();
        try {
            insert cand;
            app.Candidate__c = cand.Id;
            insert app;
        } catch (DmlException e) {
            Database.rollback(sp);
            cand.Id = null;
            throw e;
        }
    }
}