public with sharing class PositionPipelineExt {

    public class StatusColumn {
        public String label { get; set; }
        public String cssClass { get; set; }
        public List<Job_Application__c> apps { get; set; }
        public Integer total { get { return apps.size(); } }

        public StatusColumn(String label, String cssClass) {
            this.label = label;
            this.cssClass = cssClass;
            this.apps = new List<Job_Application__c>();
        }
    }

    public List<StatusColumn> columns { get; private set; }
    public Integer totalApps { get; private set; }

    public PositionPipelineExt(ApexPages.StandardController stdController) {
        Id positionId = stdController.getId();

        StatusColumn review = new StatusColumn('Review Resume', 'review');
        StatusColumn interview = new StatusColumn('Schedule Interview', 'interview');
        StatusColumn offer = new StatusColumn('Extend Offer', 'offer');
        StatusColumn rejected = new StatusColumn('Rejected', 'rejected');

        Map<String, StatusColumn> byStatus = new Map<String, StatusColumn>{
            'Review Resume' => review,
            'Schedule Interview' => interview,
            'Extend Offer' => offer,
            'Rejected' => rejected
        };

        totalApps = 0;
        for (Job_Application__c a : [
                SELECT Id, Name, Status__c, Candidate__r.Candidate_Name__c,
                       No_of_Reviews__c, Avg_Rating_Number__c
                FROM Job_Application__c
                WHERE Position__c = :positionId
                ORDER BY CreatedDate DESC]) {
            if (byStatus.containsKey(a.Status__c)) {
                byStatus.get(a.Status__c).apps.add(a);
                totalApps++;
            }
        }

        columns = new List<StatusColumn>{ review, interview, offer, rejected };
    }
}