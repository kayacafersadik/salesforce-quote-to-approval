/**
 * @description Approves a quote for a permitted user and publishes the
 *              event.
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
        // The ERP is told through an event, so the user does not wait.
        Database.SaveResult result = EventBus.publish(
            new Quote_Approved__e(Quote_Id__c = quoteId)
        );
        if (!result.isSuccess()) {
            throw new AuraHandledException('Approval was not published.');
        }
    }
}
