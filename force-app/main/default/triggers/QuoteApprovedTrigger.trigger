/**
 * @description Hands approval events to their handler. No logic here.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
trigger QuoteApprovedTrigger on Quote_Approved__e (after insert) {
    new QuoteApprovedTriggerHandler().run();
}
