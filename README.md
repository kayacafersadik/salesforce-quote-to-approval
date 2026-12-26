# Quote to Approval

[![Validate](https://github.com/kayacafersadik/salesforce-quote-to-approval/actions/workflows/validate.yml/badge.svg)](https://github.com/kayacafersadik/salesforce-quote-to-approval/actions/workflows/validate.yml)

Approve a quote in Salesforce and send it to an ERP without making the approver wait. If the ERP cannot be reached, the failure is logged and the approvers are told.

A sample project, not client work. All data is made up. Version 0.1.0 · [Changelog](CHANGELOG.md)

![An approved quote with the review component and a confirmation message](docs/images/2-approved.jpg)

## Screenshots

Taken in a Developer Edition org with made-up data.

**1. A draft quote with a 20% discount.** The review component offers Approve.

![Draft quote record page](docs/images/1-draft-quote.jpg)

**2. The discount is over the limit, so the opportunity is flagged** (see Description).

![Opportunity with "Discount review needed"](docs/images/3-opportunity-flag.jpg)

**3. The ERP is not set up in this org, so all three attempts fail and are logged.**

![Error log record with three attempts](docs/images/4-error-log.jpg)

The approvers are also notified:

![Notification: quote not sent to the ERP](docs/images/4-notification.jpg)

**4. The quote PDF** that "Email PDF" attaches.

![Quote PDF](docs/images/5-quote-pdf.jpg)

## Who it is for

- Salesforce developers looking for a worked example of "approve here, send to another system": platform event, Queueable callout, retries and error log.
- Teams who want to see how I structure Apex and Lightning web components.

## The problem

An approved quote has to reach the ERP. A direct callout keeps the user waiting, and Apex does not allow a callout after uncommitted data changes in the same transaction. A send that fails silently is worse than one that is slow.

## How it works

1. A quote discount over the limit (15% by default) flags the opportunity for review, also in bulk.
2. A user with the `Approve_Quotes` custom permission approves the quote in the `reviewWorkspace` component.
3. `QuoteApprovalService` publishes the `Quote_Approved__e` platform event.
4. The event trigger starts `ErpQuoteJob`, which calls the ERP up to three times, with a longer delay each time.
5. If all attempts fail, `ErpFailureLog` saves an `Error_Log__c` record and notifies the approvers.
6. An approver can email the customer a PDF of the quote, which is also saved on the record.

## What is inside

| Part | Where |
|---|---|
| Record page component | `lwc/reviewWorkspace` |
| Customer portal component and timeline (no portal site yet) | `lwc/quotePortal`, `lwc/quoteTimeline` |
| Approval and PDF services | `QuoteApprovalService`, `QuotePdfService`, `QuoteDocument` page |
| ERP send, retry and failure handling | `ErpQuoteJob`, `ErpQuoteService`, `ErpQuoteFinalizer`, `ErpFailureLog` |
| Layers | `QuoteSelector`, `OpportunitySelector`, `QuoteDomain`, `TriggerHandler` |
| Settings without code | `Quote_Setting__mdt` (discount limit, attempts) |
| Agentforce action | `QuoteStatusAction` |
| Tests | Apex tests with a callout mock, one Jest test, pull request validation |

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

## Use

1. Create an opportunity and a quote with line items.
2. Open the quote and choose **Approve**.
3. The quote status becomes Approved and the ERP send runs in the background. If all three attempts fail, you get a notification and an `Error_Log__c` record. With the default delays this takes about six minutes or more.
4. Choose **Email PDF** to save the PDF on the record and send it to the quote's email address.

To run the component test (needs Node.js): `npm install`, then `npm run test:unit`.

## Known limits

- Nothing sends a failed quote again yet.
- The ERP callout has only run against a mock; no real ERP is connected.
- No real email has been sent.
- External users do not yet have object access or sharing for the portal.
- The Jest test only covers the loading state of one component.

## Next

1. Send a failed quote again from the error log.
2. A test ERP endpoint, to show a successful send.
3. A customer portal site with object access and sharing.
4. Jest tests for approve, email and the timeline.

## Workflow note

The validation workflow needs a repository secret `SFDX_AUTH_URL` for the validation org.
