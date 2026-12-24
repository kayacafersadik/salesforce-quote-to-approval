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
