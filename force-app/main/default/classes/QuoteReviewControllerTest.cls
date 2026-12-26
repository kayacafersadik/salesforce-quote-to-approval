/**
 * @description Tests for the review panel, the approval guard and resending.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-26
 */
@IsTest
private class QuoteReviewControllerTest {
    @TestSetup
    static void data() {
        TestDataFactory.quotes(TestDataFactory.opportunity().Id, 1);
    }

    @IsTest
    static void blocksAnApprovalByDirectEditWithoutThePermission() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        System.runAs(TestDataFactory.user()) {
            Database.SaveResult result = Database.update(
                new Quote(Id = quoteId, Status = 'Approved'),
                false, AccessLevel.SYSTEM_MODE
            );
            Assert.isFalse(result.isSuccess(), 'The edit must be refused');
            Assert.areEqual(
                'You cannot approve quotes.', result.getErrors()[0].getMessage()
            );
        }
    }

    @IsTest
    static void tellsTheErpAboutAnApprovalByDirectEdit() {
        User approver = TestDataFactory.approver();
        Id quoteId = [SELECT Id FROM Quote].Id;
        System.runAs(approver) {
            update as system new Quote(Id = quoteId, Status = 'Approved');
        }
        Assert.areEqual('Pending', QuoteSelector.tracking(quoteId).ERP_Status__c);
    }

    @IsTest
    static void offersApprovalOnlyToAnApproverOfAnOpenQuote() {
        User approver = TestDataFactory.approver();
        Id quoteId = [SELECT Id FROM Quote].Id;
        System.runAs(approver) {
            Assert.isTrue(QuoteReviewController.getReview(quoteId).canApprove);
        }
        update as system new Quote(Id = quoteId, Status = 'Denied');
        System.runAs(approver) {
            Assert.isFalse(QuoteReviewController.getReview(quoteId).canApprove);
        }
    }

    @IsTest
    static void showsTheFailureAndResends() {
        User approver = TestDataFactory.approver();
        Id quoteId = [SELECT Id FROM Quote].Id;
        approveWithoutSending(quoteId);
        ErpFailureLog.report(quoteId, 'ERP answered 500', 3);

        System.runAs(approver) {
            QuoteReviewController.Review view =
                QuoteReviewController.getReview(quoteId);
            Assert.isTrue(view.canRetry);
            Assert.areEqual('ERP answered 500', view.errorMessage);
            Assert.areEqual('stopped', view.steps[2].state);

            QuoteApprovalService.retry(quoteId);
        }
        Assert.areEqual('Pending', QuoteSelector.tracking(quoteId).ERP_Status__c);
    }

    @IsTest
    static void refusesToResendWhenNothingFailed() {
        User approver = TestDataFactory.approver();
        Id quoteId = [SELECT Id FROM Quote].Id;
        System.runAs(approver) {
            try {
                QuoteApprovalService.retry(quoteId);
                Assert.fail('Expected a refusal');
            } catch (AuraHandledException e) {
                Assert.isNotNull(e);
            }
        }
    }

    @IsTest
    static void marksTheErpStepByWhatHappened() {
        Assert.areEqual(
            'done',
            QuoteReviewController.steps(
                'Approved', new Quote(ERP_Status__c = 'Sent')
            )[2].state
        );
        Assert.areEqual(
            'waiting',
            QuoteReviewController.steps('Draft', new Quote())[2].state
        );
    }

    @IsTest
    static void clearsTheFlagWhenTheDiscountedQuoteGoes() {
        Id quoteId = [SELECT Id FROM Quote].Id;
        TestDataFactory.discountedLine(quoteId, 20);
        Assert.isTrue(flag(), 'Over the limit');
        delete as system new Quote(Id = quoteId);
        Assert.isFalse(flag(), 'No quote is over the limit any more');
    }

    static Boolean flag() {
        return [
            SELECT Discount_Review_Needed__c FROM Opportunity
            WITH SYSTEM_MODE
        ].Discount_Review_Needed__c;
    }

    static void approveWithoutSending(Id quoteId) {
        TriggerHandler.bypass('QuoteTriggerHandler');
        update as system new Quote(Id = quoteId, Status = 'Approved');
        TriggerHandler.clearBypass('QuoteTriggerHandler');
    }
}
