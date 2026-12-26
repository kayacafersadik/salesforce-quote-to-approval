/**
 * @description Tests for saving and emailing the quote PDF.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
private class QuotePdfServiceTest {
    @TestSetup
    static void data() {
        TestDataFactory.quotes(TestDataFactory.opportunity().Id, 1);
    }

    @IsTest
    static void savesTheFileAndEmailsIt() {
        User approver = TestDataFactory.approver();
        Id quoteId = prepare('Approved', 'buyer@example.com');
        System.runAs(approver) {
            Test.startTest();
            QuotePdfService.sendToCustomer(quoteId);
            Assert.areEqual(1, Limits.getEmailInvocations());
            Test.stopTest();
        }
        Assert.areEqual(1, [
            SELECT COUNT() FROM ContentDocumentLink
            WHERE LinkedEntityId = :quoteId
        ]);
    }

    @IsTest
    static void refusesADraft() {
        assertRefused(
            TestDataFactory.approver(), prepare('Draft', 'buyer@example.com')
        );
    }

    @IsTest
    static void refusesWithoutAnAddress() {
        assertRefused(
            TestDataFactory.approver(), prepare('Approved', null)
        );
    }

    @IsTest
    static void refusesWithoutThePermission() {
        assertRefused(
            TestDataFactory.user(), prepare('Approved', 'buyer@example.com')
        );
    }

    static Id prepare(String status, String email) {
        Quote q = [SELECT Id FROM Quote];
        q.Status = status;
        q.Email = email;
        // Set up the state without the approval guard.
        TriggerHandler.bypass('QuoteTriggerHandler');
        update q;
        TriggerHandler.clearBypass('QuoteTriggerHandler');
        return q.Id;
    }

    static void assertRefused(User who, Id quoteId) {
        System.runAs(who) {
            try {
                QuotePdfService.sendToCustomer(quoteId);
                Assert.fail('Expected a refusal');
            } catch (AuraHandledException e) {
                Assert.areEqual(0, [
                    SELECT COUNT() FROM ContentDocumentLink
                    WHERE LinkedEntityId = :quoteId
                ]);
            }
        }
    }
}
