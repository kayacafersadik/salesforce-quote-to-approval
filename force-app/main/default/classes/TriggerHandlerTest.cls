/**
 * @description Checks that a bypassed handler does nothing and runs again
 *              afterwards.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
@IsTest
private class TriggerHandlerTest {
    @IsTest
    static void skipsABypassedHandler() {
        Opportunity opp = new Opportunity(
            Name = 'Bypass', StageName = 'Proposal', CloseDate = Date.today()
        );
        insert opp;
        TriggerHandler.bypass('QuoteTriggerHandler');
        Test.startTest();
        Integer before = Limits.getQueries();
        insert new Quote(Name = 'Skipped', OpportunityId = opp.Id);
        Integer skipped = Limits.getQueries() - before;
        TriggerHandler.clearBypass('QuoteTriggerHandler');
        before = Limits.getQueries();
        insert new Quote(Name = 'Handled', OpportunityId = opp.Id);
        Integer handled = Limits.getQueries() - before;
        Test.stopTest();
        Assert.isTrue(handled > skipped, 'The handler should run again');
    }
}
