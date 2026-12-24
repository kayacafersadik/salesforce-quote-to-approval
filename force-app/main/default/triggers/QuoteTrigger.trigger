/**
 * @description Hands Quote events to their handler. No logic here.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
trigger QuoteTrigger on Quote (after insert, after update) {
    new QuoteTriggerHandler().run();
}
