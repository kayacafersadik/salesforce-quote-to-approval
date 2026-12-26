/**
 * @description Quote rules on records in memory: no queries, no DML.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteDomain {
    public static final String STATUS_APPROVED = 'Approved';

    /** Quotes that become Approved in this change, by any route. */
    public static List<Quote> newlyApproved(
        List<Quote> quotes, Map<Id, SObject> oldById
    ) {
        List<Quote> approved = new List<Quote>();
        for (Quote q : quotes) {
            Quote before = (Quote) oldById?.get(q.Id);
            if (q.Status == STATUS_APPROVED && before?.Status != STATUS_APPROVED) {
                approved.add(q);
            }
        }
        return approved;
    }

    /** Quotes whose discount is new or different. */
    public static List<Quote> withChangedDiscount(
        List<Quote> quotes, Map<Id, SObject> oldById
    ) {
        List<Quote> changed = new List<Quote>();
        for (Quote q : quotes) {
            Quote before = (Quote) oldById?.get(q.Id);
            if (q.Discount != before?.Discount) {
                changed.add(q);
            }
        }
        return changed;
    }
}
