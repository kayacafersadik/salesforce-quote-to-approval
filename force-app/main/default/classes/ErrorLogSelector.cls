/**
 * @description Error log queries. System mode: the caller checks access to
 *              the quote and the permission first.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-26
 */
public inherited sharing class ErrorLogSelector {
    public static List<Error_Log__c> latest(Id quoteId) {
        return [
            SELECT Id, Message__c FROM Error_Log__c
            WHERE Quote__c = :quoteId
            WITH SYSTEM_MODE
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
    }
}
