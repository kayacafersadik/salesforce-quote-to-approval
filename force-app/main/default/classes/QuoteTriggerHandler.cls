/**
 * @description Says what happens on Quote changes. The work itself is in the
 *              bulk handler.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteTriggerHandler extends TriggerHandler {
    protected override void afterInsert() {
        QuoteBulkHandler.flagLargeDiscounts((List<Quote>) Trigger.new);
    }
}
