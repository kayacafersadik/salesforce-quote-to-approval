/**
 * @description Every Quote query in one place. Each method says whose access
 *              applies.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public inherited sharing class QuoteSelector {
    /** For the ERP job, which runs as the Automated Process user. */
    public static Quote forSync(Id quoteId) {
        return [
            SELECT Id, QuoteNumber, GrandTotal
            FROM Quote WHERE Id = :quoteId
            WITH SYSTEM_MODE
        ];
    }

    public static Set<Id> opportunitiesOverDiscount(
        Set<Id> opportunityIds, Decimal limitPercent
    ) {
        Set<Id> found = new Set<Id>();
        for (Quote q : [
            SELECT OpportunityId FROM Quote
            WHERE OpportunityId IN :opportunityIds AND Discount > :limitPercent
            WITH SYSTEM_MODE
        ]) {
            found.add(q.OpportunityId);
        }
        return found;
    }

    /** What the reviewer may see of the quote. */
    public static Quote forReview(Id quoteId) {
        return [
            SELECT Id, QuoteNumber, Name, Status, GrandTotal, Discount, Email,
                Opportunity.Account.Name
            FROM Quote WHERE Id = :quoteId
            WITH USER_MODE
        ];
    }

    /** Fields the automation writes. Call only after a user mode read. */
    public static Quote tracking(Id quoteId) {
        return [
            SELECT Id, Status, ERP_Status__c, PDF_Emailed_On__c
            FROM Quote WHERE Id = :quoteId
            WITH SYSTEM_MODE
        ];
    }

    public static Quote forEmail(Id quoteId) {
        return [
            SELECT Id, QuoteNumber, Status, Email
            FROM Quote WHERE Id = :quoteId
            WITH USER_MODE
        ];
    }

    public static List<Quote> forContact(Id contactId) {
        return [
            SELECT Id, QuoteNumber, Name, Status, GrandTotal, ExpirationDate
            FROM Quote WHERE ContactId = :contactId
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];
    }

    public static List<Quote> byNumbers(Set<String> quoteNumbers) {
        return [
            SELECT QuoteNumber, Status
            FROM Quote WHERE QuoteNumber IN :quoteNumbers
            WITH USER_MODE
        ];
    }
}
