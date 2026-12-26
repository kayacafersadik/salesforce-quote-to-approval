/**
 * @description Checks that a bypassed handler does nothing and runs again
 *              afterwards.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
private class TriggerHandlerTest {
    @IsTest
    static void skipsABypassedHandler() {
        TriggerHandler.bypass('QuoteTriggerHandler');
        Assert.isFalse(flagAfterDiscount(20), 'Bypassed');
        TriggerHandler.clearBypass('QuoteTriggerHandler');
        Assert.isTrue(flagAfterDiscount(20), '20% needs a review');
    }

    @IsTest
    static void flagsOnlyADiscountOverTheLimit() {
        Assert.isFalse(flagAfterDiscount(10), '10% is within the limit');
        Assert.isTrue(flagAfterDiscount(20), '20% needs a review');
    }

    static Boolean flagAfterDiscount(Decimal percent) {
        Opportunity opp = TestDataFactory.opportunity();
        Quote q = TestDataFactory.quotes(opp.Id, 1)[0];
        TestDataFactory.discountedLine(q.Id, percent);
        return [
            SELECT Discount_Review_Needed__c FROM Opportunity
            WHERE Id = :opp.Id
            WITH SYSTEM_MODE
        ].Discount_Review_Needed__c;
    }
}
