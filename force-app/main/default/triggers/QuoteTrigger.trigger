/**
 * @description Hands Quote events to their handler. No logic here.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
trigger QuoteTrigger on Quote (
    before insert, before update, after insert, after update, after delete
) {
    new QuoteTriggerHandler().run();
}
