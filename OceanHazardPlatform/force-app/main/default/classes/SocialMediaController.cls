public with sharing class SocialMediaController {

    @AuraEnabled(cacheable=true)
    public static List<Social_Media_Post__c> getPosts() {
        return [
            SELECT Id, Name, Platform__c,
                   Post_Content__c, Hazard_Keywords__c,
                   Sentiment__c, Engagement_Score__c,
                   Post_Date__c, Location_Tag__c,
                   Is_Hazard_Related__c
            FROM Social_Media_Post__c
            WHERE Is_Hazard_Related__c = true
            ORDER BY Engagement_Score__c DESC
            LIMIT 50
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Social_Media_Post__c> 
                         getPostsBySentiment(String sentiment) {
        return [
            SELECT Id, Platform__c, Post_Content__c,
                   Sentiment__c, Engagement_Score__c
            FROM Social_Media_Post__c
            WHERE Sentiment__c = :sentiment
            ORDER BY Post_Date__c DESC
        ];
    }
}