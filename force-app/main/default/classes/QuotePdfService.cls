/**
 * @description Saves the quote as a PDF file on the record and emails it to
 *              the customer.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuotePdfService {
    @AuraEnabled
    public static void sendToCustomer(Id quoteId) {
        if (!FeatureManagement.checkPermission('Approve_Quotes')) {
            throw new AuraHandledException('You cannot send quotes.');
        }
        Quote q = QuoteSelector.forEmail(quoteId);
        if (q.Status != 'Approved') {
            throw new AuraHandledException('Approve the quote first.');
        }
        if (String.isBlank(q.Email)) {
            throw new AuraHandledException('The quote has no email address.');
        }
        // Any failure rolls the file back and tells the user in plain words.
        try {
            String fileName = 'Quote-' + q.QuoteNumber + '.pdf';
            // Render before any DML: rendering counts as a callout.
            Blob pdf = render(quoteId);
            insert as user new ContentVersion(
                Title = fileName,
                PathOnClient = fileName,
                VersionData = pdf,
                FirstPublishLocationId = quoteId
            );
            Messaging.EmailFileAttachment file = new Messaging.EmailFileAttachment();
            file.setFileName(fileName);
            file.setBody(pdf);
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{ q.Email });
            email.setSubject('Your quote ' + q.QuoteNumber);
            email.setPlainTextBody('Please find your quote attached.');
            email.setFileAttachments(new List<Messaging.EmailFileAttachment>{ file });
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
            update as system new Quote(
                Id = quoteId, PDF_Emailed_On__c = System.now()
            );
        } catch (Exception e) {
            throw new AuraHandledException('The quote could not be sent.');
        }
    }

    public static Blob render(Id quoteId) {
        // Apex tests cannot render a page.
        if (Test.isRunningTest()) {
            return Blob.valueOf('test pdf');
        }
        PageReference page = Page.QuoteDocument;
        page.getParameters().put('id', quoteId);
        return page.getContentAsPDF();
    }
}
