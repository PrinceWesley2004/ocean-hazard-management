public with sharing class HazardReportController {

    @AuraEnabled(cacheable=true)
    public static List<Hazard_Report__c> getAllReports() {
        return [
            SELECT Id, Name, Hazard_Type__c, Severity__c,
                   Status__c, District__c, Description__c,
                   Latitude__c, Longitude__c, Reported_At__c,
                   Is_Verified__c, Reporter_Name__c
            FROM Hazard_Report__c
            ORDER BY Reported_At__c DESC
            LIMIT 200
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Hazard_Report__c> getMyReports() {
        return [
            SELECT Id, Name, Hazard_Type__c, Severity__c,
                   Status__c, Description__c, Reported_At__c
            FROM Hazard_Report__c
            WHERE CreatedById = :UserInfo.getUserId()
            ORDER BY Reported_At__c DESC
        ];
    }

    @AuraEnabled
    public static String createReport(String hazardType, String severity,
                                      String description, String district,
                                      String reporterName, String reporterEmail,
                                      Decimal lat, Decimal lng) {
        try {
            Hazard_Report__c report = new Hazard_Report__c();
            report.Hazard_Type__c   = hazardType;
            report.Severity__c      = severity;
            report.Description__c   = description;
            report.District__c      = district;
            report.Reporter_Name__c = reporterName;
            report.Reporter_Email__c = reporterEmail;
            report.Latitude__c      = lat;
            report.Longitude__c     = lng;
            report.Reported_At__c   = System.now();
            report.Status__c        = 'Submitted';
            insert report;
            return report.Id;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void updateReportStatus(String reportId, String newStatus) {
        Hazard_Report__c report = [
            SELECT Id, Status__c FROM Hazard_Report__c WHERE Id = :reportId
        ];
        report.Status__c = newStatus;
        update report;
    }

    @AuraEnabled(cacheable=true)
    public static List<Hotspot__c> getActiveHotspots() {
        return [
            SELECT Id, Name, District__c, Risk_Level__c,
                   Report_Count__c, Latitude__c, Longitude__c,
                   Generated_At__c, Hazard_Type__c
            FROM Hotspot__c
            WHERE Is_Active__c = true
            ORDER BY Report_Count__c DESC
        ];
    }
}