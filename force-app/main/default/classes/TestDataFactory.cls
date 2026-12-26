/**
 * @description Test records for every test class.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
public class TestDataFactory {
    public static Opportunity opportunity() {
        Opportunity opp = new Opportunity(
            Name = 'Test deal', StageName = 'Proposal',
            CloseDate = Date.today(),
            Pricebook2Id = Test.getStandardPricebookId()
        );
        insert opp;
        return opp;
    }

    public static List<Quote> quotes(Id opportunityId, Integer count) {
        List<Quote> quotes = new List<Quote>();
        for (Integer i = 0; i < count; i++) {
            quotes.add(new Quote(
                Name = 'Test quote ' + i, OpportunityId = opportunityId,
                Pricebook2Id = Test.getStandardPricebookId()
            ));
        }
        insert quotes;
        return quotes;
    }

    public static void discountedLine(Id quoteId, Decimal percent) {
        Product2 product = new Product2(Name = 'Item', IsActive = true);
        insert product;
        PricebookEntry price = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id, UnitPrice = 100, IsActive = true
        );
        insert price;
        insert new QuoteLineItem(
            QuoteId = quoteId, PricebookEntryId = price.Id,
            Quantity = 1, UnitPrice = 100, Discount = percent
        );
    }

    public static Contact contact() {
        Contact person = new Contact(LastName = 'Test customer');
        insert person;
        return person;
    }

    /**
     * A new user with the running user's profile and no permission sets, so
     * tests do not depend on what is assigned in the org.
     */
    public static User user() {
        String unique = UserInfo.getOrganizationId() +
            System.currentTimeMillis() + '' + Crypto.getRandomInteger();
        User person = new User(
            LastName = 'Test user', Alias = 'tuser',
            Email = 'test.user@example.com',
            Username = unique + '@example.com',
            ProfileId = UserInfo.getProfileId(),
            TimeZoneSidKey = 'GMT', LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US', EmailEncodingKey = 'UTF-8'
        );
        // Setup objects and records cannot mix without runAs.
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert person;
        }
        return person;
    }

    /** A new user who may approve quotes. */
    public static User approver() {
        User person = user();
        Id permissionSet = [
            SELECT Id FROM PermissionSet WHERE Name = 'Quote_Approver'
        ].Id;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert new PermissionSetAssignment(
                AssigneeId = person.Id, PermissionSetId = permissionSet
            );
        }
        return person;
    }
}
