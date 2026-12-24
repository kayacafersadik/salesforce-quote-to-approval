/**
 * @description Runs as the Automated Process user, hence without sharing.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public without sharing class ErpQuoteService {
    public class ErpException extends Exception {}

    public static void send(Id quoteId) {
        Quote q = [
            SELECT Id, QuoteNumber, GrandTotal
            FROM Quote WHERE Id = :quoteId
        ];
        HttpRequest req = new HttpRequest();
        // Named Credential: no URL or secret in code.
        req.setEndpoint('callout:ERP/quotes');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        // The ERP ignores a key it has seen, so a retry is safe.
        req.setHeader('Idempotency-Key', q.Id);
        req.setBody(JSON.serialize(new Map<String, Object>{
            'number' => q.QuoteNumber,
            'total' => q.GrandTotal
        }));
        HttpResponse res = new Http().send(req);
        if (res.getStatusCode() >= 300) {
            throw new ErpException('ERP answered ' + res.getStatusCode());
        }
    }
}
