/**
 * @description Sends one quote per run, then chains the rest. Three attempts
 *              each.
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
        try {
            ErpQuoteService.send(quoteIds[0]);
        } catch (Exception e) {
            if (attempt < 3) {
                // Wait a little longer each time (minutes).
                System.enqueueJob(
                    new ErpQuoteJob(quoteIds, attempt + 1), attempt * 2
                );
                return;
            }
            System.debug(LoggingLevel.ERROR, quoteIds[0] + ' ' + e.getMessage());
        }
        List<Id> rest = quoteIds.clone();
        rest.remove(0);
        if (!rest.isEmpty()) {
            System.enqueueJob(new ErpQuoteJob(rest, 1));
        }
    }
}
