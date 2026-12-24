/**
 * @description Tests for saving and emailing the quote PDF.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
private class QuotePdfServiceTest {
    @TestSetup
    static void data() {
        Opportunity opp = new Opportunity(
            Name = 'PDF', StageName = 'Proposal', CloseDate = Date.today()
        );
        insert opp;
        insert new Quote(Name = 'PDF quote', OpportunityId = opp.Id);
    }

    @IsTest
    static void savesTheFileAndEmailsIt() {
        allowSending();
        Id quoteId = prepare('Approved', 'buyer@example.com');
        System.runAs(new User(Id = UserInfo.getUserId())) {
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
        allowSending();
        assertRefused(prepare('Draft', 'buyer@example.com'));
    }

    @IsTest
    static void refusesWithoutAnAddress() {
        allowSending();
        assertRefused(prepare('Approved', null));
    }

    @IsTest
    static void refusesWithoutThePermission() {
        assertRefused(prepare('Approved', 'buyer@example.com'));
    }

    static void allowSending() {
        Id permissionSet = [
            SELECT Id FROM PermissionSet WHERE Name = 'Quote_Approver'
        ].Id;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert new PermissionSetAssignment(
                AssigneeId = UserInfo.getUserId(),
                PermissionSetId = permissionSet
            );
        }
    }

    static Id prepare(String status, String email) {
        Quote q = [SELECT Id FROM Quote];
        q.Status = status;
        q.Email = email;
        update q;
        return q.Id;
    }

    static void assertRefused(Id quoteId) {
        System.runAs(new User(Id = UserInfo.getUserId())) {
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
