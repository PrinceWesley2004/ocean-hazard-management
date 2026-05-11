public class AlertService {

    @AuraEnabled
    public static void createAlert(String alertType, String severity,
                                   String message, String district,
                                   String validUntil) {
        Alert__c alert      = new Alert__c();
        alert.Alert_Type__c = alertType;
        alert.Severity__c   = severity;
        alert.Message__c    = message;
        alert.Target_District__c = district;
        alert.Issued_At__c  = System.now();
        alert.Status__c     = 'Issued';
        alert.Issued_By__c  = UserInfo.getName();
        insert alert;
    }

    @AuraEnabled(cacheable=true)
    public static List<Alert__c> getActiveAlerts() {
        return [
            SELECT Id, Name, Alert_Type__c, Severity__c,
                   Message__c, Target_District__c,
                   Issued_At__c, Status__c
            FROM Alert__c
            WHERE Status__c = 'Issued'
            ORDER BY Issued_At__c DESC
        ];
    }
}