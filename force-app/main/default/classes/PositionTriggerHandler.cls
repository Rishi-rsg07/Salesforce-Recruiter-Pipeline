public with sharing class PositionTriggerHandler {

    //[Delete se phle]
    public static void beforeDelete(List<Position__c> oldList) {
        Set<Id> positionIds = new Set<Id>();
        for (Position__c pos : oldList) {
            positionIds.add(pos.Id);
        }

        // Find positions that have Job Applications
        Map<Id, AggregateResult> jobAppCounts = new Map<Id, AggregateResult>();
        for (AggregateResult ar : [
            SELECT Position__c, COUNT(Id) total
            FROM Job_Application__c
            WHERE Position__c IN :positionIds
            GROUP BY Position__c
        ]) {
            jobAppCounts.put((Id)ar.get('Position__c'), ar);
        }

        for (Position__c pos : oldList) {
            if (jobAppCounts.containsKey(pos.Id)) {
                pos.addError('You cannot delete this Position because it has related Job Applications.');
            }
        }
    }

    // [After updt]
    public static void afterUpdate(List<Position__c> newList, Map<Id, Position__c> oldMap) {
        Set<Id> closedPositionIds = new Set<Id>();
        Map<Id, Position__c> closedPositions = new Map<Id, Position__c>();

        for (Position__c pos : newList) {
            Position__c oldPos = oldMap.get(pos.Id);

            Boolean isNowClosed = pos.Status__c != null && pos.Status__c.startsWith('Closed');
            Boolean wasClosed = oldPos.Status__c != null && oldPos.Status__c.startsWith('Closed');

            if (isNowClosed && !wasClosed) {
                closedPositionIds.add(pos.Id);
                closedPositions.put(pos.Id, pos);
            }
        }

        if (closedPositionIds.isEmpty()) return;

        // [updt rel. jobs]
        List<Job_Application__c> appsToUpdate = [
            SELECT Id, Status__c, Position__c
            FROM Job_Application__c
            WHERE Position__c IN :closedPositionIds
            AND Status__c != 'Closed (Filled)'
        ];

        for (Job_Application__c app : appsToUpdate) {
            app.Status__c = 'Closed (Filled)';
        }
        if (!appsToUpdate.isEmpty()) {
            update appsToUpdate;
        }

        // [email send]
        sendClosedPositionEmails(closedPositions);
    }

    private static void sendClosedPositionEmails(Map<Id, Position__c> closedPositions) {
        // Get Hiring Manager emails
        Set<Id> userIds = new Set<Id>();
        for (Position__c pos : closedPositions.values()) {
            if (pos.Hiring_Manager__c != null) {
                userIds.add(pos.Hiring_Manager__c);
            }
        }

        Map<Id, User> users = new Map<Id, User>([
            SELECT Id, Email, Name FROM User WHERE Id IN :userIds AND Email != null
        ]);

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Position__c pos : closedPositions.values()) {
            if (pos.Hiring_Manager__c == null || !users.containsKey(pos.Hiring_Manager__c)) continue;

            User hm = users.get(pos.Hiring_Manager__c);

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[]{ hm.Email });
            mail.setSubject('Position Closed: ' + pos.Name);
            mail.setPlainTextBody(
                'Hello ' + hm.Name + ',\n\n' +
                'The position "' + pos.Name + '" has been closed.\n' +
                'Status: ' + pos.Status__c + '\n\n' +
                'Please review the related Job Applications.\n\n' +
                'Regards,\nRecruiter App'
            );
            mail.setSaveAsActivity(false);
            emails.add(mail);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}