public class HotspotGenerator {

    public static void generateHotspots(List<Hazard_Report__c> reports) {
        Map<String, List<Hazard_Report__c>> byDistrict =
            new Map<String, List<Hazard_Report__c>>();

        for (Hazard_Report__c r : reports) {
            String key = r.District__c != null ? r.District__c : 'Unknown';
            if (!byDistrict.containsKey(key)) {
                byDistrict.put(key, new List<Hazard_Report__c>());
            }
            byDistrict.get(key).add(r);
        }

        // Count existing reports per district
        Map<String, Integer> districtCount = new Map<String, Integer>();
        for (String district : byDistrict.keySet()) {
            Integer count = [
                SELECT COUNT() FROM Hazard_Report__c
                WHERE District__c = :district
                AND Reported_At__c = LAST_N_DAYS:1
            ];
            districtCount.put(district, count);
        }

        List<Hotspot__c> hotspots = new List<Hotspot__c>();
        for (String district : districtCount.keySet()) {
            Integer count = districtCount.get(district);
            if (count >= 3) {
                // Check if hotspot already exists for this district
                List<Hotspot__c> existing = [
                    SELECT Id, Report_Count__c FROM Hotspot__c
                    WHERE District__c = :district AND Is_Active__c = true
                    LIMIT 1
                ];
                if (existing.isEmpty()) {
                    Hotspot__c h     = new Hotspot__c();
                    h.District__c    = district;
                    h.Report_Count__c = count;
                    h.Generated_At__c = System.now();
                    h.Is_Active__c   = true;
                    h.Risk_Level__c  = count >= 10 ? 'Critical' :
                                       count >= 7  ? 'High'     :
                                       count >= 5  ? 'Moderate' : 'Low';
                    // Use first report's coordinates
                    List<Hazard_Report__c> distReports = byDistrict.get(district);
                    if (distReports != null && !distReports.isEmpty()) {
                        h.Latitude__c    = distReports[0].Latitude__c;
                        h.Longitude__c   = distReports[0].Longitude__c;
                        h.Hazard_Type__c = distReports[0].Hazard_Type__c;
                    }
                    hotspots.add(h);
                } else {
                    existing[0].Report_Count__c = count;
                    existing[0].Risk_Level__c   = count >= 10 ? 'Critical' :
                                                   count >= 7  ? 'High'     :
                                                   count >= 5  ? 'Moderate' : 'Low';
                    update existing[0];
                }
            }
        }
        if (!hotspots.isEmpty()) insert hotspots;
    }
}