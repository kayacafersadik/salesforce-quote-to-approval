# Changelog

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
