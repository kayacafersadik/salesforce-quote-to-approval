/**
 * @description Bulk safe: one query and one update for any batch size.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteBulkHandler {
    public static final Decimal LIMIT_PERCENT = 15;

    public static void flagLargeDiscounts(List<Quote> quotes) {
        Set<Id> oppIds = new Set<Id>();
        for (Quote q : quotes) {
            // Empty until the quote has lines with a discount.
            if (q.Discount != null && q.Discount > LIMIT_PERCENT) {
                oppIds.add(q.OpportunityId);
            }
        }
        if (oppIds.isEmpty()) {
            return;
        }
        Map<Id, Opportunity> opps = new Map<Id, Opportunity>(
            [SELECT Id, Description FROM Opportunity
             WHERE Id IN :oppIds WITH USER_MODE]
        );
        for (Opportunity opp : opps.values()) {
            opp.Description = 'Discount review needed';
        }
        update as user opps.values();
    }
}
