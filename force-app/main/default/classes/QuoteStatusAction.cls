/**
 * @description An action an Agentforce agent can call.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteStatusAction {
    public class Request {
        @InvocableVariable(required=true description='Quote number')
        public String quoteNumber;
    }
    public class Response {
        @InvocableVariable(description='Approval status')
        public String status;
    }

    @InvocableMethod(
        label='Get quote status'
        description='Says where a quote is in approval.')
    public static List<Response> run(List<Request> requests) {
        Set<String> numbers = new Set<String>();
        for (Request r : requests) {
            numbers.add(r.quoteNumber);
        }
        Map<String, String> found = new Map<String, String>();
        // USER_MODE: the agent sees only what its user may see.
        for (Quote q : [SELECT QuoteNumber, Status FROM Quote
                        WHERE QuoteNumber IN :numbers WITH USER_MODE]) {
            found.put(q.QuoteNumber, q.Status);
        }
        List<Response> responses = new List<Response>();
        for (Request r : requests) {
            Response res = new Response();
            res.status = found.get(r.quoteNumber);
            responses.add(res);
        }
        return responses;
    }
}
