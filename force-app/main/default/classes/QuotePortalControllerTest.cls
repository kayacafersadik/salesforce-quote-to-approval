/**
 * @description Tests for the customer portal service.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
private class QuotePortalControllerTest {
    @TestSetup
    static void data() {
        Contact customer = TestDataFactory.contact();
        Opportunity opp = TestDataFactory.opportunity();
        List<Quote> quotes = TestDataFactory.quotes(opp.Id, 2);
        quotes[0].ContactId = customer.Id;
        quotes[0].Status = 'Approved';
        TriggerHandler.bypass('QuoteTriggerHandler');
        update quotes;
        TriggerHandler.clearBypass('QuoteTriggerHandler');
    }

    @IsTest
    static void listsOnlyTheCustomersQuotes() {
        QuotePortalController.testContactId = [SELECT Id FROM Contact].Id;

        List<QuotePortalController.PortalQuote> rows =
            QuotePortalController.getMyQuotes();

        Assert.areEqual(1, rows.size());
        Assert.isTrue(rows[0].canDownload);
    }

    @IsTest
    static void showsNothingToAUserWithoutAContact() {
        Assert.isTrue(QuotePortalController.getMyQuotes().isEmpty());
    }

    @IsTest
    static void givesThePdfOfAnApprovedQuote() {
        QuotePortalController.testContactId = [SELECT Id FROM Contact].Id;
        Id quoteId = [SELECT Id FROM Quote WHERE Status = 'Approved'].Id;

        String pdf = QuotePortalController.downloadPdf(quoteId);

        Assert.areEqual(
            'test pdf', EncodingUtil.base64Decode(pdf).toString()
        );
    }

    @IsTest
    static void refusesSomeoneElsesQuote() {
        QuotePortalController.testContactId = [SELECT Id FROM Contact].Id;
        Id other = [SELECT Id FROM Quote WHERE ContactId = null].Id;
        try {
            QuotePortalController.downloadPdf(other);
            Assert.fail('Expected a refusal');
        } catch (AuraHandledException e) {
            Assert.isNotNull(e);
        }
    }

    @IsTest
    static void marksTheTimelineByStatus() {
        Assert.areEqual('current', QuotePortalController.steps('Draft')[1].state);
        Assert.areEqual('done', QuotePortalController.steps('Accepted')[2].state);
        Assert.areEqual('stopped', QuotePortalController.steps('Denied')[1].state);
    }
}
