@IsTest
private class ErpQuoteServiceTest {
    private class Mock implements HttpCalloutMock {
        private Integer status;
        public Mock(Integer status) {
            this.status = status;
        }
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(status);
            return res;
        }
    }

    @TestSetup
    static void data() {
        Opportunity opp = new Opportunity(
            Name = 'Test', StageName = 'Proposal',
            CloseDate = Date.today()
        );
        insert opp;
        insert new Quote(Name = 'Test', OpportunityId = opp.Id);
    }

    @IsTest
    static void sendsTheQuote() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.setMock(HttpCalloutMock.class, new Mock(201));
        Test.startTest();
        ErpQuoteService.send(quoteId);
        Assert.areEqual(1, Limits.getCallouts());
        Test.stopTest();
    }

    @IsTest
    static void throwsWhenTheErpFails() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.setMock(HttpCalloutMock.class, new Mock(500));
        try {
            ErpQuoteService.send(quoteId);
            Assert.fail('Expected ErpException');
        } catch (ErpQuoteService.ErpException e) {
            Assert.isTrue(e.getMessage().contains('500'));
        }
    }
}
