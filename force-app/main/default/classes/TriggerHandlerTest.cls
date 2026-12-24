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
        Assert.isNull(descriptionAfterDiscount(20), 'Bypassed');
        TriggerHandler.clearBypass('QuoteTriggerHandler');
        Assert.areEqual('Discount review needed', descriptionAfterDiscount(20));
    }

    @IsTest
    static void flagsOnlyADiscountOverTheLimit() {
        Assert.isNull(descriptionAfterDiscount(10), '10% is within the limit');
        Assert.areEqual('Discount review needed', descriptionAfterDiscount(20));
    }

    static String descriptionAfterDiscount(Decimal percent) {
        Opportunity opp = TestDataFactory.opportunity();
        Quote q = TestDataFactory.quotes(opp.Id, 1)[0];
        TestDataFactory.discountedLine(q.Id, percent);
        return [SELECT Description FROM Opportunity WHERE Id = :opp.Id]
            .Description;
    }
}
