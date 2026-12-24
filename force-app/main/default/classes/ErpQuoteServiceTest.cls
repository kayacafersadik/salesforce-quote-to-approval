/**
 * @description Tests for the ERP call, the retry limit, approval and the
 *              agent action.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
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
        Test.startTest();
        try {
            ErpQuoteService.send(quoteId);
            Assert.fail('Expected ErpException');
        } catch (ErpQuoteService.ErpException e) {
            Assert.isTrue(e.getMessage().contains('500'));
        }
        Test.stopTest();
    }

    @IsTest
    static void givesUpAfterTheThirdAttempt() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.setMock(HttpCalloutMock.class, new Mock(500));
        Test.startTest();
        new ErpQuoteJob(new List<Id>{ quoteId }, 3).execute(null);
        Assert.areEqual(0, Limits.getQueueableJobs());
        Test.stopTest();
    }

    @IsTest
    static void refusesApprovalWithoutThePermission() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        try {
            QuoteApprovalService.approve(quoteId);
            Assert.fail('Expected a refusal');
        } catch (AuraHandledException e) {
            Assert.areNotEqual(
                'Approved', [SELECT Status FROM Quote].Status
            );
        }
    }

    @IsTest
    static void approvesAndTellsTheErp() {
        Id permissionSet = [
            SELECT Id FROM PermissionSet WHERE Name = 'Quote_Approver'
        ].Id;
        // Setup objects and records cannot mix without runAs.
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert new PermissionSetAssignment(
                AssigneeId = UserInfo.getUserId(),
                PermissionSetId = permissionSet
            );
        }
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.setMock(HttpCalloutMock.class, new Mock(201));
        Test.startTest();
        // A fresh context sees the permission assigned above.
        System.runAs(new User(Id = UserInfo.getUserId())) {
            QuoteApprovalService.approve(quoteId);
        }
        Test.stopTest();
        Assert.areEqual('Approved', [SELECT Status FROM Quote].Status);
    }

    @IsTest
    static void tellsTheAgentTheStatus() {
        QuoteStatusAction.Request request = new QuoteStatusAction.Request();
        request.quoteNumber = [SELECT QuoteNumber FROM Quote].QuoteNumber;
        List<QuoteStatusAction.Response> answers = QuoteStatusAction.run(
            new List<QuoteStatusAction.Request>{ request }
        );
        Assert.areEqual(
            [SELECT Status FROM Quote].Status, answers[0].status
        );
    }

    @IsTest
    static void handlesTwoHundredQuotes() {
        Id oppId = [SELECT Id FROM Opportunity].Id;
        List<Quote> quotes = new List<Quote>();
        for (Integer i = 0; i < 200; i++) {
            quotes.add(new Quote(Name = 'Bulk ' + i, OpportunityId = oppId));
        }
        Test.startTest();
        insert quotes;
        Assert.isTrue(Limits.getQueries() < 5);
        Test.stopTest();
    }
}
