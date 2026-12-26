/**
 * @description Sends one quote per run, then chains the rest. Retries with a
 *              growing delay.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public without sharing class ErpQuoteJob
        implements Queueable, Database.AllowsCallouts {
    private final List<Id> quoteIds;
    private final Integer attempt;

    public ErpQuoteJob(List<Id> quoteIds, Integer attempt) {
        this.quoteIds = quoteIds;
        this.attempt = attempt;
    }

    public void execute(QueueableContext context) {
        // No context when a test calls execute directly.
        if (context != null) {
            System.attachFinalizer(new ErpQuoteFinalizer(quoteIds, attempt));
        }
        try {
            ErpQuoteService.send(quoteIds[0]);
            ErpStatus.record(quoteIds[0], 'Sent');
        } catch (Exception e) {
            if (attempt < QuoteConfig.maxAttempts()) {
                // Minutes; the platform allows ten at most.
                System.enqueueJob(
                    new ErpQuoteJob(quoteIds, attempt + 1),
                    Math.min(attempt * 2, 10)
                );
                return;
            }
            ErpFailureLog.report(quoteIds[0], e.getMessage(), attempt);
        }
        sendRest(quoteIds);
    }

    public static void sendRest(List<Id> quoteIds) {
        List<Id> rest = quoteIds.clone();
        rest.remove(0);
        if (!rest.isEmpty()) {
            System.enqueueJob(new ErpQuoteJob(rest, 1));
        }
    }
}
