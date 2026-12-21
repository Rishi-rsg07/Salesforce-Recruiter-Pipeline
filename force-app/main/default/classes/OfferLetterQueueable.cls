public class OfferLetterQueueable implements Queueable, Database.AllowsCallouts {

    private List<Id> applicationIds;

    public OfferLetterQueueable(List<Id> applicationIds) {
        this.applicationIds = applicationIds;
    }

    public void execute(QueueableContext context) {
        List<Job_Application__c> apps = [
            SELECT Id, Name, Candidate__r.Candidate_Name__c, Candidate__r.Email__c, Position__r.Name
            FROM Job_Application__c
            WHERE Id IN :applicationIds AND Status__c = 'Extend Offer'];
        Set<Id> alreadySent = new Set<Id>();
        for (ContentDocumentLink link : [
                SELECT LinkedEntityId FROM ContentDocumentLink
                WHERE LinkedEntityId IN :applicationIds
                  AND ContentDocument.Title LIKE 'Offer Letter%']) {
            alreadySent.add(link.LinkedEntityId);
        }
        List<Job_Application__c> candidatesToMail = new List<Job_Application__c>();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        Map<Id, Blob> pdfByApplication = new Map<Id, Blob>();

        for (Job_Application__c app : apps) {
            if (alreadySent.contains(app.Id) || String.isBlank(app.Candidate__r.Email__c)) {
                continue;
            }

            Blob pdf;
            if (Test.isRunningTest()) {
                pdf = Blob.valueOf('Unit.Test');
            } else {
                PageReference letter = Page.OfferLetterPdf;
                letter.getParameters().put('id', app.Id);
                pdf = letter.getContentAsPDF();
            }

            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
            attachment.setFileName('Offer Letter - ' + app.Candidate__r.Candidate_Name__c + '.pdf');
            attachment.setBody(pdf);
            attachment.setContentType('application/pdf');

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new List<String>{ app.Candidate__r.Email__c });
            mail.setSubject('Your offer for ' + app.Position__r.Name);
            mail.setPlainTextBody('Dear ' + app.Candidate__r.Candidate_Name__c + ',\n\n'
                + 'Congratulations! Please find your offer letter attached.\n\n'
                + 'Regards,\nRecruitment Team');
            mail.setFileAttachments(new List<Messaging.EmailFileAttachment>{ attachment });

            candidatesToMail.add(app);
            emails.add(mail);
            pdfByApplication.put(app.Id, pdf);
        }

        if (emails.isEmpty()) {
            return;
        }

        List<Messaging.SendEmailResult> results;
        try {
            results = Messaging.sendEmail(emails, false);
        } catch (Exception e) {
            System.debug('Offer letter email failed: ' + e.getMessage());
            return;
        }
        List<ContentVersion> files = new List<ContentVersion>();
        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                System.debug('Offer letter email failed for '
                    + candidatesToMail[i].Name + ': ' + results[i].getErrors());
                continue;
            }
            Job_Application__c app = candidatesToMail[i];
            files.add(new ContentVersion(
                Title = 'Offer Letter - ' + app.Name,
                PathOnClient = 'Offer Letter - ' + app.Name + '.pdf',
                VersionData = pdfByApplication.get(app.Id),
                FirstPublishLocationId = app.Id));
        }
        if (!files.isEmpty()) {
            insert files;
        }
    }
}