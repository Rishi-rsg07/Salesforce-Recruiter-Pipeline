public with sharing class ApplicationListController {

        public class ApplicationRow {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String candidateName;
        @AuraEnabled public String positionName;
        @AuraEnabled public String status;
        @AuraEnabled public Decimal reviews;
        @AuraEnabled public Decimal avgRating;
    }

    @AuraEnabled(cacheable=true)
    public static List<ApplicationRow> getApplications(String status, String searchTerm, Decimal minRating) {
        String term = '%' + searchTerm + '%';

        String soql = 'SELECT Id, Name, Status__c, No_of_Reviews__c, Avg_Rating_Number__c, '
            + 'Candidate__r.Candidate_Name__c, Position__r.Name '
            + 'FROM Job_Application__c WHERE Id != null';
        if (String.isNotBlank(searchTerm)) {
            soql += ' AND Candidate__r.Candidate_Name__c LIKE :term';
        }
        if (String.isNotBlank(status) && status != 'ALL') {
            soql += ' AND Status__c = :status';
        }
        soql += ' ORDER BY CreatedDate DESC LIMIT 200';

        List<ApplicationRow> rows = new List<ApplicationRow>();
        for (Job_Application__c a : Database.query(soql)) {
            if (minRating != null && minRating > 0
                    && (a.Avg_Rating_Number__c == null || a.Avg_Rating_Number__c < minRating)) {
                continue;
            }
            ApplicationRow row = new ApplicationRow();
            row.id = a.Id;
            row.name = a.Name;
            row.candidateName = a.Candidate__r.Candidate_Name__c;
            row.positionName = a.Position__r.Name;
            row.status = a.Status__c;
            row.reviews = a.No_of_Reviews__c;
            row.avgRating = a.Avg_Rating_Number__c;
            rows.add(row);
        }
        return rows;
    }
}