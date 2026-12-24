# Quote to approval

[![Validate](https://github.com/kayacafersadik/salesforce-quote-to-approval/actions/workflows/validate.yml/badge.svg)](https://github.com/kayacafersadik/salesforce-quote-to-approval/actions/workflows/validate.yml)

A sample Salesforce DX project: a quote with a large discount is approved in Salesforce, then sent to an ERP.
Made-up data only.

**Status (2026-12-25):** deployed to a Developer Edition org, where the Apex tests pass. The Jest test has not been run, the ERP callout has only run against a mock, and no real email has been sent.

## Flow

1. A quote is created; `QuoteTrigger` flags it through a bulk safe handler.
2. A user with the `Approve_Quotes` custom permission approves it in the `reviewWorkspace` component.
3. `QuoteApprovalService` publishes the `Quote_Approved__e` platform event.
4. The event trigger starts `ErpQuoteJob`, which calls the ERP and tries up to three times. If all three fail, `ErpFailureLog` saves an `Error_Log__c` record and notifies the approvers.
5. `QuotePdfService` renders the quote as a PDF, saves it on the record and emails it to the customer.

## Also in the project

- `TriggerHandler`: one handler per trigger, with a bypass switch.
- Layers: selectors for queries, `QuoteDomain` for rules, services and jobs for the work.
- `ErrorLogger` writes every `Error_Log__c`; a Queueable Finalizer covers crashes the job cannot catch.
- Discount limit and retry count in Custom Metadata (`Quote_Setting__mdt`).
- `TestDataFactory` builds the test records.
- `QuoteStatusAction`: an invocable action for an Agentforce agent.
- `QuoteDocument`: a Visualforce page rendered as PDF.
- Apex tests with a callout mock, a Jest test, and a pull request validation workflow.

## Set up

1. Deploy `force-app` to a Developer Edition org with Quotes enabled.
2. Run all local Apex tests in that org.
3. Assign the `Quote_Approver` permission set.
4. Create a Named Credential called `ERP` in Setup, pointing to a test endpoint. It is not in the source, so no URL or secret is stored here.
5. Add the component to the Quote record page.

The workflow needs a repository secret `SFDX_AUTH_URL` for the validation org.
