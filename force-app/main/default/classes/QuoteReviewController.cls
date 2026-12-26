/**
 * @description Everything the review panel shows about one quote.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-26
 */
public with sharing class QuoteReviewController {
    private static final Set<String> CLOSED = new Set<String>{
        'Approved', 'Rejected', 'Denied', 'Accepted'
    };

    public class Step {
        @AuraEnabled public String label;
        @AuraEnabled public String state;
        @AuraEnabled public String words;
        Step(String label, String state, String words) {
            this.label = label;
            this.state = state;
            this.words = words;
        }
    }

    public class Review {
        @AuraEnabled public String quoteNumber;
        @AuraEnabled public String accountName;
        @AuraEnabled public String email;
        @AuraEnabled public Decimal total;
        @AuraEnabled public Decimal discount;
        @AuraEnabled public Decimal discountLimit;
        @AuraEnabled public Boolean overLimit;
        @AuraEnabled public Boolean canApprove;
        @AuraEnabled public Boolean canSend;
        @AuraEnabled public Boolean canRetry;
        @AuraEnabled public Boolean sending;
        @AuraEnabled public Boolean failed;
        @AuraEnabled public String errorMessage;
        @AuraEnabled public Id errorLogId;
        @AuraEnabled public List<Step> steps;
    }

    @AuraEnabled(cacheable=true)
    public static Review getReview(Id quoteId) {
        Quote q = QuoteSelector.forReview(quoteId);
        Quote sent = QuoteSelector.tracking(quoteId);
        Boolean approver = FeatureManagement.checkPermission('Approve_Quotes');
        Boolean approved = q.Status == QuoteDomain.STATUS_APPROVED;

        Review view = new Review();
        view.quoteNumber = q.QuoteNumber;
        view.accountName = q.Opportunity?.Account?.Name;
        view.email = q.Email;
        view.total = q.GrandTotal;
        view.discount = q.Discount ?? 0;
        view.discountLimit = QuoteConfig.discountLimit();
        view.overLimit = view.discount > view.discountLimit;
        view.canApprove = approver && !CLOSED.contains(q.Status);
        view.canSend = approver && approved;
        view.failed = approved && sent.ERP_Status__c == 'Failed';
        view.sending = approved && sent.ERP_Status__c == 'Pending';
        view.canRetry = approver && view.failed;
        if (view.failed && approver) {
            for (Error_Log__c log : ErrorLogSelector.latest(quoteId)) {
                view.errorLogId = log.Id;
                view.errorMessage = log.Message__c;
            }
        }
        view.steps = steps(q.Status, sent);
        return view;
    }

    @TestVisible
    private static List<Step> steps(String status, Quote sent) {
        Boolean rejected = status == 'Rejected' || status == 'Denied';
        Boolean approved = status == QuoteDomain.STATUS_APPROVED;
        Step approval = rejected
            ? new Step('Approval', 'stopped', 'rejected')
            : approved
                ? new Step('Approval', 'done', 'approved')
                : new Step('Approval', 'current', 'waiting for review');
        Step erp = new Step('Sent to ERP', 'waiting', 'not started');
        if (approved && sent.ERP_Status__c == 'Sent') {
            erp = new Step('Sent to ERP', 'done', 'sent');
        } else if (approved && sent.ERP_Status__c == 'Failed') {
            erp = new Step('Sent to ERP', 'stopped', 'failed');
        } else if (approved && sent.ERP_Status__c == 'Pending') {
            erp = new Step('Sent to ERP', 'current', 'sending');
        }
        Step email = sent.PDF_Emailed_On__c == null
            ? new Step('Emailed', 'waiting', 'not sent')
            : new Step('Emailed', 'done', 'sent');
        return new List<Step>{
            new Step('Prepared', 'done', 'done'), approval, erp, email
        };
    }
}
