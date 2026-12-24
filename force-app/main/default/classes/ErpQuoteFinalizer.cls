/**
 * @description Runs if the ERP job dies with an exception it could not
 *              catch, such as a governor limit.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public without sharing class ErpQuoteFinalizer implements Finalizer {
    private final List<Id> quoteIds;
    private final Integer attempt;

    public ErpQuoteFinalizer(List<Id> quoteIds, Integer attempt) {
        this.quoteIds = quoteIds;
        this.attempt = attempt;
    }

    public void execute(FinalizerContext context) {
        if (context.getResult() == ParentJobResult.UNHANDLED_EXCEPTION) {
            recover(context.getException().getMessage());
        }
    }

    @TestVisible
    private void recover(String message) {
        ErpFailureLog.report(quoteIds[0], message, attempt);
        ErpQuoteJob.sendRest(quoteIds);
    }
}
