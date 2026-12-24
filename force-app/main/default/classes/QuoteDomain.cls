/**
 * @description Quote rules on records in memory: no queries, no DML.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteDomain {
    public static Set<Id> opportunitiesOverLimit(
        List<Quote> quotes, Decimal limitPercent
    ) {
        Set<Id> opportunityIds = new Set<Id>();
        for (Quote q : quotes) {
            // Empty until the quote has lines with a discount.
            if (q.Discount != null && q.Discount > limitPercent) {
                opportunityIds.add(q.OpportunityId);
            }
        }
        return opportunityIds;
    }

    public static List<Quote> withChangedDiscount(
        List<Quote> quotes, Map<Id, SObject> oldById
    ) {
        List<Quote> changed = new List<Quote>();
        for (Quote q : quotes) {
            if (q.Discount != ((Quote) oldById.get(q.Id)).Discount) {
                changed.add(q);
            }
        }
        return changed;
    }
}
