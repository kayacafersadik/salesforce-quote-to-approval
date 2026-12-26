/**
 * @description Opportunity queries.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public inherited sharing class OpportunitySelector {
    public static List<Opportunity> byIds(Set<Id> opportunityIds) {
        return [
            SELECT Id, Discount_Review_Needed__c FROM Opportunity
            WHERE Id IN :opportunityIds
            WITH SYSTEM_MODE
        ];
    }
}
