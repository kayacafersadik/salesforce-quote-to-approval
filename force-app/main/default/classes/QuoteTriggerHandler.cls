/**
 * @description Says what happens on Quote changes. Approval is guarded here,
 *              so an inline edit follows the same rules as the button.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteTriggerHandler extends TriggerHandler {
    protected override void beforeInsert() {
        QuoteBulkHandler.guardApproval((List<Quote>) Trigger.new, null);
    }

    protected override void beforeUpdate() {
        QuoteBulkHandler.guardApproval(
            (List<Quote>) Trigger.new, Trigger.oldMap
        );
    }

    protected override void afterInsert() {
        QuoteBulkHandler.publishApproved((List<Quote>) Trigger.new, null);
        QuoteBulkHandler.reviewDiscounts(
            QuoteDomain.withChangedDiscount((List<Quote>) Trigger.new, null)
        );
    }

    protected override void afterUpdate() {
        QuoteBulkHandler.publishApproved(
            (List<Quote>) Trigger.new, Trigger.oldMap
        );
        QuoteBulkHandler.reviewDiscounts(
            QuoteDomain.withChangedDiscount(
                (List<Quote>) Trigger.new, Trigger.oldMap
            )
        );
    }

    protected override void afterDelete() {
        QuoteBulkHandler.reviewDiscounts((List<Quote>) Trigger.old);
    }
}
