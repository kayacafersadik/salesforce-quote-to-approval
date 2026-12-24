/**
 * @description Collects the approved quotes of one event batch and starts
 *              one job.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public without sharing class QuoteApprovedTriggerHandler extends TriggerHandler {
    protected override void afterInsert() {
        List<Id> quoteIds = new List<Id>();
        for (Quote_Approved__e approved : (List<Quote_Approved__e>) Trigger.new) {
            quoteIds.add((Id) approved.Quote_Id__c);
        }
        System.enqueueJob(new ErpQuoteJob(quoteIds, 1));
    }
}
