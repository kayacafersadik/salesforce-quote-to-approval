/**
 * @description Records on the quote how the ERP send went. System mode: the
 *              caller may be the Automated Process user.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-26
 */
public without sharing class ErpStatus {
    public static void record(Id quoteId, String status) {
        // Partial success: a status that cannot be saved must not stop
        // the quotes still waiting.
        Database.SaveResult saved = Database.update(
            new Quote(Id = quoteId, ERP_Status__c = status),
            false, AccessLevel.SYSTEM_MODE
        );
        if (!saved.isSuccess()) {
            ErrorLogger.error(
                'ErpStatus', saved.getErrors()[0].getMessage(), quoteId, 0
            );
        }
    }
}
