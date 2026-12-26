/**
 * @description Approves a quote and resends a failed one. The trigger
 *              publishes the approval event.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteApprovalService {
    @AuraEnabled
    public static void approve(Id quoteId) {
        if (!FeatureManagement.checkPermission('Approve_Quotes')) {
            throw new AuraHandledException('You cannot approve quotes.');
        }
        try {
            update as user new Quote(Id = quoteId, Status = 'Approved');
        } catch (DmlException e) {
            throw new AuraHandledException('The quote could not be approved.');
        }
    }

    /** Sends a quote to the ERP again after every attempt failed. */
    @AuraEnabled
    public static void retry(Id quoteId) {
        if (!FeatureManagement.checkPermission('Approve_Quotes')) {
            throw new AuraHandledException('You cannot resend quotes.');
        }
        // Record access first; the status fields are read in system mode.
        QuoteSelector.forReview(quoteId);
        Quote q = QuoteSelector.tracking(quoteId);
        if (q.Status != QuoteDomain.STATUS_APPROVED || q.ERP_Status__c != 'Failed') {
            throw new AuraHandledException('There is nothing to resend.');
        }
        update as system new Quote(Id = quoteId, ERP_Status__c = 'Pending');
        QuoteBulkHandler.publish(new List<Quote>{ q });
    }
}
