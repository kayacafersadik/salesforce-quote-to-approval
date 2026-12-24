/**
 * @description Bulk safe: one query and one update for any batch size.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteBulkHandler {
    public static void flagLargeDiscounts(List<Quote> quotes) {
        Set<Id> oppIds = QuoteDomain.opportunitiesOverLimit(
            quotes, QuoteConfig.discountLimit()
        );
        if (oppIds.isEmpty()) {
            return;
        }
        List<Opportunity> opps = OpportunitySelector.byIds(oppIds);
        for (Opportunity opp : opps) {
            opp.Description = 'Discount review needed';
        }
        update as user opps;
    }
}
