/**
 * @description Bulk safe: the same number of queries for any batch size.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteBulkHandler {
    /** Blocks approval without the permission, on the button or by edit. */
    public static void guardApproval(
        List<Quote> quotes, Map<Id, SObject> oldById
    ) {
        List<Quote> approved = QuoteDomain.newlyApproved(quotes, oldById);
        if (approved.isEmpty()) {
            return;
        }
        Boolean allowed = FeatureManagement.checkPermission('Approve_Quotes');
        for (Quote q : approved) {
            if (allowed) {
                q.ERP_Status__c = 'Pending';
            } else {
                q.addError('You cannot approve quotes.');
            }
        }
    }

    /** The ERP is told through an event, so the user does not wait. */
    public static void publishApproved(
        List<Quote> quotes, Map<Id, SObject> oldById
    ) {
        publish(QuoteDomain.newlyApproved(quotes, oldById));
    }

    public static void publish(List<Quote> quotes) {
        List<Quote_Approved__e> events = new List<Quote_Approved__e>();
        for (Quote q : quotes) {
            events.add(new Quote_Approved__e(Quote_Id__c = q.Id));
        }
        if (events.isEmpty()) {
            return;
        }
        for (Database.SaveResult result : EventBus.publish(events)) {
            if (!result.isSuccess()) {
                ErrorLogger.error(
                    'QuoteApproved', result.getErrors()[0].getMessage(), null, 0
                );
            }
        }
    }

    /**
     * Sets or clears the flag on each affected opportunity, from all of its
     * quotes. The flag is derived, so it is written in system mode.
     */
    public static void reviewDiscounts(List<Quote> quotes) {
        Set<Id> opportunityIds = new Set<Id>();
        for (Quote q : quotes) {
            opportunityIds.add(q.OpportunityId);
        }
        opportunityIds.remove(null);
        if (opportunityIds.isEmpty()) {
            return;
        }
        Set<Id> overLimit = QuoteSelector.opportunitiesOverDiscount(
            opportunityIds, QuoteConfig.discountLimit()
        );
        List<Opportunity> changed = new List<Opportunity>();
        for (Opportunity opp : OpportunitySelector.byIds(opportunityIds)) {
            Boolean needed = overLimit.contains(opp.Id);
            if (opp.Discount_Review_Needed__c != needed) {
                opp.Discount_Review_Needed__c = needed;
                changed.add(opp);
            }
        }
        update as system changed;
    }
}
