# Quote to Approval

[![Validate](https://github.com/kayacafersadik/salesforce-quote-to-approval/actions/workflows/validate.yml/badge.svg)](https://github.com/kayacafersadik/salesforce-quote-to-approval/actions/workflows/validate.yml)

Approve a quote in Salesforce and send it to an ERP without making the approver wait. If the ERP cannot be reached, the failure is logged and the approvers are told.

A sample project, not client work. All data is made up. Version 0.2.0 · [Changelog](CHANGELOG.md)

![A failed ERP send shown on the quote, with a button to send it again](docs/images/3-erp-failed.jpg)

## Screenshots

Taken in a Developer Edition org with made-up data.

**1. A draft quote with a 20% discount.** The review panel shows the total, the four steps of the quote and a warning that the discount is over the limit.

![Draft quote with the approval panel](docs/images/1-draft-quote.jpg)

**2. Approved.** The send to the ERP runs in the background. Email PDF stays off until the quote has an email address.

![Approved quote that is being sent to the ERP](docs/images/2-approved.jpg)

**3. The ERP is not set up in this org, so all three attempts fail.** The panel shows the reason, links to the error log and offers to send again.

![Failed ERP send with the reason and a resend button](docs/images/3-erp-failed.jpg)

**4. The error log and the notification** to the approvers.

![Error log record with three attempts](docs/images/4-error-log.jpg)

![Notification: quote not sent to the ERP](docs/images/4-notification.jpg)

**5. The quote PDF** that "Email PDF" attaches.

![Quote PDF](docs/images/5-quote-pdf.jpg)

## Who it is for

- Salesforce developers looking for a worked example of "approve here, send to another system": platform event, Queueable callout, retries and error log.
- Teams who want to see how I structure Apex and Lightning web components.

## The problem

An approved quote has to reach the ERP. A direct callout keeps the user waiting, and Apex does not allow a callout after uncommitted data changes in the same transaction. A send that fails silently is worse than one that is slow.

## How it works

1. While any quote of an opportunity has a discount over the limit (15% by default), the opportunity's `Discount_Review_Needed__c` box is checked.
2. A user with the `Approve_Quotes` custom permission approves the quote, in the panel or by editing the Status field. Without the permission, both are refused.
3. The quote trigger publishes the `Quote_Approved__e` platform event.
4. The event trigger starts `ErpQuoteJob`, which calls the ERP up to three times, with a longer delay each time.
5. The quote's `ERP_Status__c` field says Pending, Sent or Failed. After the last failed attempt, `ErpFailureLog` saves an `Error_Log__c` record and notifies the approvers, and an approver can send the quote again.
6. An approver can email the customer a PDF of the quote, which is also saved on the record.

## What is inside

| Part | Where |
|---|---|
| Review panel on the quote page | `lwc/reviewWorkspace`, `QuoteReviewController` |
| Step timeline and customer portal component (no portal site yet) | `lwc/quoteTimeline`, `lwc/quotePortal` |
| Approval and PDF services | `QuoteApprovalService`, `QuotePdfService`, `QuoteDocument` page |
| ERP send, retry and failure handling | `ErpQuoteJob`, `ErpQuoteService`, `ErpQuoteFinalizer`, `ErpFailureLog`, `ErpStatus` |
| Layers | `QuoteSelector`, `OpportunitySelector`, `ErrorLogSelector`, `QuoteDomain`, `TriggerHandler` |
| Settings without code | `Quote_Setting__mdt` (discount limit, attempts) |
| Agentforce action | `QuoteStatusAction` |
| Tests | Apex tests with a callout mock, Jest tests for the review panel, pull request validation |

## Setup

You need the [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) and a [Developer Edition org](https://developer.salesforce.com/signup).

```bash
git clone https://github.com/kayacafersadik/salesforce-quote-to-approval.git
cd salesforce-quote-to-approval
sf org login web --alias quote-demo
sf project deploy start --source-dir force-app --target-org quote-demo
sf apex run test --test-level RunLocalTests --wait 20 --target-org quote-demo
sf org assign permset --name Quote_Approver --target-org quote-demo
```

Then, in Setup:

1. Create a Named Credential called `ERP` that points to your test endpoint. It is not in the source, so no URL or secret is stored here. Without it every send fails, which is a quick way to see the failure handling.
2. In Lightning App Builder, add the `reviewWorkspace` component to the Quote record page and activate the page.

Only users with the `Quote_Approver` permission set can set a quote to Approved, also through imports and integrations.

## Use

1. Create an opportunity and a quote with line items.
2. Open the quote, choose **Approve** and confirm.
3. The quote status becomes Approved and the ERP send runs in the background. If all three attempts fail, you get a notification and an `Error_Log__c` record, and the panel offers **Send to ERP again**. With the default delays this takes about six minutes or more.
4. Choose **Email PDF** to save the PDF on the record and send it to the quote's email address.

To run the component tests (needs Node.js): `npm install`, then `npm run test:unit`.

## Known limits

- The panel does not update by itself while a send is running; choose **Refresh**.
- The discount box is not on the Opportunity page layout; add it to see it.
- The ERP callout has only run against a mock; no real ERP is connected.
- No real email has been sent.
- External users do not yet have object access or sharing for the portal.
- The Jest tests do not cover emailing, resending or the timeline.

## Next

1. A better layout for the quote PDF.
2. A Lightning app with tabs for quotes and error logs.
3. A test ERP endpoint, to show a successful send.
4. A customer portal site with object access and sharing.

## Workflow note

The validation workflow needs a repository secret `SFDX_AUTH_URL` for the validation org.
