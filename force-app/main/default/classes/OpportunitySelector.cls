/**
 * @description Opportunity queries.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public inherited sharing class OpportunitySelector {
    public static List<Opportunity> byIds(Set<Id> opportunityIds) {
        return [
            SELECT Id, Description FROM Opportunity
            WHERE Id IN :opportunityIds
            WITH USER_MODE
        ];
    }
}
