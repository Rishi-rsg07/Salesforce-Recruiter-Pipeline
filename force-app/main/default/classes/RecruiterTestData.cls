@isTest
public class RecruiterTestData {
    private static Integer counter = 0;

    public static Position__c createPosition() {
        Position__c p = new Position__c(
            Name = 'Test Apex Developer',
            Open_Date__c = Date.today(),
            Close_Date__c = Date.today().addMonths(3),
            Functional_Area__c = 'IT',
            Job_Level__c = 'Experienced (2-5 yrs)',
            Job_Type__c = 'Full-Time',
            Status__c = 'Open (Approved)',
            working_Days__c = 'Full Week (5 Days)'
        );
        insert p;
        return p;
    }

    public static Candidate__c createCandidate() {
        counter++;
        Candidate__c c = new Candidate__c(
            Candidate_Name__c = 'Test Candidate ' + counter,
            Email__c = 'recruiter.test' + counter + '@example.com',
            Phone__c = '900000' + (1000 + counter),
            City__c = 'Gurugram',
            State__c = 'Haryana',
            Pinl_Code__c = '122001',
            Country__c = 'India',
            Experience_In_Years__c = 2,
            Education__c = 'B.Tech'
        );
        insert c;
        return c;
    }

    public static Job_Application__c createApplication(Id candidateId, Id positionId) {
        Job_Application__c a = new Job_Application__c(
            Candidate__c = candidateId,
            Position__c = positionId,
            Status__c = 'Review Resume',
            Cover_Letter__c = 'Test cover letter'
        );
        insert a;
        return a;
    }
}