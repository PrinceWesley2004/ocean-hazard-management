public class HazardReportHandler {

    public static void handleAfterInsert(List<Hazard_Report__c> newReports) {
        checkAndGenerateHotspots(newReports);
        sendOfficialNotifications(newReports);
    }

    public static void handleAfterUpdate(List<Hazard_Report__c> newReports,
                                         Map<Id, Hazard_Report__c> oldMap) {
        List<Hazard_Report__c> verified = new List<Hazard_Report__c>();
        for (Hazard_Report__c r : newReports) {
            Hazard_Report__c old = oldMap.get(r.Id);
            if (r.Is_Verified__c == true && old.Is_Verified__c == false) {
                verified.add(r);
            }
        }
        if (!verified.isEmpty()) {
            HotspotGenerator.generateHotspots(verified);
        }
    }

    private static void checkAndGenerateHotspots(List<Hazard_Report__c> reports) {
        List<Hazard_Report__c> critical = new List<Hazard_Report__c>();
        for (Hazard_Report__c r : reports) {
            if (r.Severity__c == 'Critical' || r.Severity__c == 'High') {
                critical.add(r);
            }
        }
        if (!critical.isEmpty()) {
            HotspotGenerator.generateHotspots(critical);
        }
    }

    private static void sendOfficialNotifications(List<Hazard_Report__c> reports) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Hazard_Report__c r : reports) {
            if (r.Severity__c == 'Critical') {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(new List<String>{'official@incois.gov.in'});
                mail.setSubject('CRITICAL Hazard Report — ' + r.District__c);
                mail.setPlainTextBody(
                    'A new CRITICAL hazard report has been submitted.\n\n' +
                    'Type     : ' + r.Hazard_Type__c + '\n' +
                    'District : ' + r.District__c + '\n' +
                    'Reporter : ' + r.Reporter_Name__c + '\n' +
                    'Details  : ' + r.Description__c
                );
                emails.add(mail);
            }
        }
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}