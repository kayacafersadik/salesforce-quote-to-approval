/**
 * @description The one place that writes Error_Log records. System mode: the
 *              caller may be the Automated Process user.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public without sharing class ErrorLogger {
    public static void error(
        String source, String message, Id quoteId, Integer attempts
    ) {
        Database.SaveResult saved = Database.insert(
            new Error_Log__c(
                Source__c = source,
                Quote__c = quoteId,
                Message__c = message?.abbreviate(255),
                Attempts__c = attempts
            ),
            false, AccessLevel.SYSTEM_MODE
        );
        if (!saved.isSuccess()) {
            // Last resort: the log itself could not be saved.
            System.debug(LoggingLevel.ERROR, saved.getErrors()[0].getMessage());
        }
    }
}
