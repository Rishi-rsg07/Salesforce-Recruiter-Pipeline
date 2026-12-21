public with sharing class JobBoardController {
    public String searchTerm { get; set; }
    public List<Position__c> positions { get; private set; }

    public JobBoardController() {
        search();
    }

    public void search() {
        String term = String.isBlank(searchTerm) ? '%' : '%' + searchTerm + '%';
        positions = [SELECT Id, Name, Functional_Area__c, Job_Level__c, Job_Type__c
                     FROM Position__c
                     WHERE Status__c = 'Open (Approved)'
                       AND Name LIKE :term
                     ORDER BY CreatedDate DESC
                     LIMIT 50];
    }
}