/**
 * @description Tests for the ERP call, the retry limit, approval and the
 *              agent action.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
private class ErpQuoteServiceTest {
    private class Mock implements HttpCalloutMock {
        private List<Integer> statuses;
        public Mock(Integer status) {
            this.statuses = new List<Integer>{ status };
        }
        // One status per call; the last one repeats.
        public Mock(List<Integer> statuses) {
            this.statuses = statuses;
        }
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(
                statuses.size() > 1 ? statuses.remove(0) : statuses[0]
            );
            return res;
        }
    }

    @TestSetup
    static void data() {
        TestDataFactory.quotes(TestDataFactory.opportunity().Id, 1);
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
        User approver = TestDataFactory.approver();
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.setMock(HttpCalloutMock.class, new Mock(500));
        Test.startTest();
        new ErpQuoteJob(new List<Id>{ quoteId }, 3).execute(null);
        Assert.areEqual(0, Limits.getQueueableJobs());
        Test.stopTest();
        Error_Log__c log = [
            SELECT Quote__c, Message__c, Attempts__c
            FROM Error_Log__c WITH SYSTEM_MODE
        ];
        Assert.areEqual(quoteId, log.Quote__c);
        Assert.areEqual('ERP answered 500', log.Message__c);
        Assert.areEqual(3, log.Attempts__c);
        Assert.isTrue(ErpFailureLog.notified.contains(approver.Id));
    }

    @IsTest
    static void doesNotLogWhileARetryIsLeft() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.setMock(
            HttpCalloutMock.class, new Mock(new List<Integer>{ 500, 201 })
        );
        Test.startTest();
        new ErpQuoteJob(new List<Id>{ quoteId }, 1).execute(null);
        Test.stopTest();
        Assert.areEqual(
            0, [SELECT COUNT() FROM Error_Log__c WITH SYSTEM_MODE]
        );
    }

    @IsTest
    static void refusesApprovalWithoutThePermission() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        System.runAs(TestDataFactory.user()) {
            try {
                QuoteApprovalService.approve(quoteId);
                Assert.fail('Expected a refusal');
            } catch (AuraHandledException e) {
                Assert.areNotEqual(
                    'Approved', [SELECT Status FROM Quote].Status
                );
            }
        }
    }

    @IsTest
    static void approvesAndTellsTheErp() {
        User approver = TestDataFactory.approver();
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.setMock(HttpCalloutMock.class, new Mock(201));
        Test.startTest();
        System.runAs(approver) {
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
        Test.startTest();
        TestDataFactory.quotes(oppId, 200);
        Assert.isTrue(Limits.getQueries() < 5);
        Test.stopTest();
    }

    @IsTest
    static void logsAndMovesOnWhenTheJobDies() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        Test.startTest();
        new ErpQuoteFinalizer(new List<Id>{ quoteId }, 1).recover('Limit hit');
        Test.stopTest();
        Error_Log__c log = [
            SELECT Source__c, Message__c FROM Error_Log__c WITH SYSTEM_MODE
        ];
        Assert.areEqual('ErpQuoteJob', log.Source__c);
        Assert.areEqual('Limit hit', log.Message__c);
    }
}
