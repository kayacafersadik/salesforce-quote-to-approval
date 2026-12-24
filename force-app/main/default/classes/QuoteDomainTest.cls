/**
 * @description Tests for the quote rules and the configurable limits.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
private class QuoteDomainTest {
    @IsTest
    static void picksOnlyDiscountsOverTheLimit() {
        Id oppId = TestDataFactory.opportunity().Id;
        Quote empty = new Quote(OpportunityId = oppId);

        Set<Id> found = QuoteDomain.opportunitiesOverLimit(
            new List<Quote>{ empty }, 15
        );

        Assert.isTrue(found.isEmpty(), 'No discount, nothing to review');
    }

    @IsTest
    static void fallsBackToDefaultsWithoutASetting() {
        QuoteConfig.setting = null;

        Assert.areEqual(15, QuoteConfig.discountLimit());
        Assert.areEqual(3, QuoteConfig.maxAttempts());
    }

    @IsTest
    static void usesTheValuesAnAdminSet() {
        QuoteConfig.setting = new Quote_Setting__mdt(
            Discount_Limit__c = 20, Max_Attempts__c = 5
        );

        Assert.areEqual(20, QuoteConfig.discountLimit());
        Assert.areEqual(5, QuoteConfig.maxAttempts());
    }
}
