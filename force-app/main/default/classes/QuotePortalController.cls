/**
 * @description What a customer sees in the portal: their own quotes only.
 *              Price and PDF appear once a quote is approved.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuotePortalController {
    private static final Set<String> APPROVED = new Set<String>{
        'Approved', 'Presented', 'Accepted'
    };

    @TestVisible private static Id testContactId;

    public class Step {
        @AuraEnabled public String label;
        @AuraEnabled public String state;
        Step(String label, String state) {
            this.label = label;
            this.state = state;
        }
    }

    public class PortalQuote {
        @AuraEnabled public Id id;
        @AuraEnabled public String quoteNumber;
        @AuraEnabled public String name;
        @AuraEnabled public Decimal total;
        @AuraEnabled public Date expires;
        @AuraEnabled public Boolean canDownload;
        @AuraEnabled public List<Step> steps;
    }

    @AuraEnabled(cacheable=true)
    public static List<PortalQuote> getMyQuotes() {
        List<PortalQuote> result = new List<PortalQuote>();
        Id contactId = contactId();
        if (contactId == null) {
            return result;
        }
        for (Quote q : QuoteSelector.forContact(contactId)) {
            PortalQuote row = new PortalQuote();
            row.id = q.Id;
            row.quoteNumber = q.QuoteNumber;
            row.name = q.Name;
            row.canDownload = APPROVED.contains(q.Status);
            row.total = row.canDownload ? q.GrandTotal : null;
            row.expires = q.ExpirationDate;
            row.steps = steps(q.Status);
            result.add(row);
        }
        return result;
    }

    /** @return the PDF as base64, only for the caller's approved quote */
    @AuraEnabled
    public static String downloadPdf(Id quoteId) {
        for (PortalQuote row : getMyQuotes()) {
            if (row.id == quoteId && row.canDownload) {
                return EncodingUtil.base64Encode(
                    QuotePdfService.render(quoteId)
                );
            }
        }
        throw new AuraHandledException('This quote is not available.');
    }

    @TestVisible
    private static List<Step> steps(String status) {
        Boolean rejected = status == 'Rejected' || status == 'Denied';
        Boolean approved = APPROVED.contains(status);
        Boolean accepted = status == 'Accepted';
        return new List<Step>{
            new Step('Prepared', 'done'),
            new Step(
                'Approval',
                rejected ? 'stopped' : approved ? 'done' : 'current'
            ),
            new Step(
                'Accepted',
                accepted ? 'done' : approved ? 'current' : 'waiting'
            )
        };
    }

    private static Id contactId() {
        if (testContactId != null) {
            return testContactId;
        }
        return [
            SELECT ContactId FROM User
            WHERE Id = :UserInfo.getUserId()
            WITH USER_MODE
        ].ContactId;
    }
}
