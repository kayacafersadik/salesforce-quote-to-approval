// Insert 200 quotes and watch the governor limits.
Opportunity opp = new Opportunity(
    Name = 'Bulk', StageName = 'Proposal', CloseDate = Date.today()
);
insert opp;
List<Quote> quotes = new List<Quote>();
for (Integer i = 0; i < 200; i++) {
    quotes.add(new Quote(Name = 'Bulk ' + i, OpportunityId = opp.Id));
}
insert quotes;
System.debug(Limits.getQueries());
