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
        Product2 product = new Product2(Name = 'Item', IsActive = true);
        insert product;
        PricebookEntry price = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id, UnitPrice = 100, IsActive = true
        );
        insert price;
        Opportunity opp = new Opportunity(
            Name = 'Deal', StageName = 'Proposal', CloseDate = Date.today(),
            Pricebook2Id = price.Pricebook2Id
        );
        insert opp;
        Quote q = new Quote(
            Name = 'Quote', OpportunityId = opp.Id,
            Pricebook2Id = price.Pricebook2Id
        );
        insert q;
        insert new QuoteLineItem(
            QuoteId = q.Id, PricebookEntryId = price.Id,
            Quantity = 1, UnitPrice = 100, Discount = percent
        );
        return [SELECT Description FROM Opportunity WHERE Id = :opp.Id]
            .Description;
    }
}
