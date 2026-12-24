// One trigger per object, logic in a handler.
trigger QuoteTrigger on Quote (after insert) {
    QuoteBulkHandler.flagLargeDiscounts(Trigger.new);
}
