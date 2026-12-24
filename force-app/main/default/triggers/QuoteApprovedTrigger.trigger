trigger QuoteApprovedTrigger on Quote_Approved__e (after insert) {
    List<Id> quoteIds = new List<Id>();
    for (Quote_Approved__e approved : Trigger.new) {
        quoteIds.add((Id) approved.Quote_Id__c);
    }
    // One job for the whole batch: never enqueue inside a loop.
    System.enqueueJob(new ErpQuoteJob(quoteIds, 1));
}
