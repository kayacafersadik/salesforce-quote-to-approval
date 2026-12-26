# Changelog

## 0.2.0 — 2026-12-26

- New review panel on the quote page: total, discount warning, four steps from draft to emailed, and a confirmation before approving or emailing.
- Approval is guarded in the trigger. Editing the Status field now needs the `Approve_Quotes` permission and reaches the ERP like the button does.
- A failed ERP send shows on the quote with its reason and can be sent again (`ERP_Status__c`).
- The discount flag is now the `Discount_Review_Needed__c` checkbox, set and cleared from the opportunity's quotes. It no longer overwrites the opportunity description.
- The last email time is kept on the quote (`PDF_Emailed_On__c`).

## 0.1.0 — 2026-12-26

First release.

- Approve a quote on its record page; the ERP is told through a platform event.
- ERP send in a Queueable job: three attempts, then an error log and a notification to approvers.
- Quote PDF saved on the record and emailed to the customer.
- Discount flag on the opportunity, with limit and attempts in Custom Metadata.
- Customer portal component and timeline (no portal site yet).
- Invocable action that returns a quote's status for an Agentforce agent.
- Apex tests, one Jest test and a validation workflow. The tests create their own users, so they pass whatever is assigned in the org.
- Error log page layout showing the quote, source, attempts and message.
