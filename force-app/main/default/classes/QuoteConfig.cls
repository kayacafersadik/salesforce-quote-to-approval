/**
 * @description Limits an admin can change in Custom Metadata, with safe
 *              defaults.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
public with sharing class QuoteConfig {
    @TestVisible
    private static Quote_Setting__mdt setting =
        Quote_Setting__mdt.getInstance('Default');

    public static Decimal discountLimit() {
        return setting?.Discount_Limit__c ?? 15;
    }

    public static Integer maxAttempts() {
        return setting?.Max_Attempts__c?.intValue() ?? 3;
    }
}
