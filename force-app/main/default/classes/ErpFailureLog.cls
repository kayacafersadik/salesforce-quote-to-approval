/**
 * @description Logs a quote that could not be sent and notifies the
 *              approvers.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public without sharing class ErpFailureLog {
    @TestVisible private static Set<String> notified = new Set<String>();

    /**
     * @param quoteId  the quote that was not sent
     * @param message  what went wrong on the last attempt
     * @param attempts how many times it was tried
     */
    public static void report(Id quoteId, String message, Integer attempts) {
        ErrorLogger.error('ErpQuoteJob', message, quoteId, attempts);
        ErpStatus.record(quoteId, 'Failed');
        // A failed alert must not stop the quotes still waiting.
        try {
            alertApprovers(quoteId, attempts);
        } catch (Exception e) {
            ErrorLogger.error('ErpFailureLog', e.getMessage(), quoteId, attempts);
        }
    }

    private static void alertApprovers(Id quoteId, Integer attempts) {
        Set<String> approvers = new Set<String>();
        for (PermissionSetAssignment assignment : [
            SELECT AssigneeId FROM PermissionSetAssignment
            WHERE PermissionSet.Name = 'Quote_Approver'
                AND Assignee.IsActive = TRUE
            WITH SYSTEM_MODE
        ]) {
            approvers.add(assignment.AssigneeId);
        }
        if (approvers.isEmpty()) {
            return;
        }
        Messaging.CustomNotification alert = new Messaging.CustomNotification();
        alert.setNotificationTypeId([
            SELECT Id FROM CustomNotificationType
            WHERE DeveloperName = 'ERP_Send_Failed'
            WITH SYSTEM_MODE
        ].Id);
        alert.setTitle('Quote not sent to the ERP');
        alert.setBody('All ' + attempts + ' attempts failed. See the error log.');
        alert.setTargetId(quoteId);
        alert.send(approvers);
        notified.addAll(approvers);
    }
}
