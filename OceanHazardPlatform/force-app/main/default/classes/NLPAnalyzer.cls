public class NLPAnalyzer {

    static final List<String> HAZARD_KEYWORDS = new List<String>{
        'tsunami', 'storm surge', 'high waves', 'flood', 'cyclone',
        'swell', 'coastal flood', 'tidal wave', 'sea level', 'inundation',
        'wave alert', 'sea surge', 'abnormal tide', 'rough sea',
        'dangerous waves', 'coastal damage', 'evacuation', 'warning'
    };

    static final List<String> PANIC_KEYWORDS = new List<String>{
        'help', 'emergency', 'sos', 'danger', 'trapped',
        'disaster', 'destroyed', 'dead', 'missing', 'evacuate now'
    };

    static final List<String> NEGATIVE_KEYWORDS = new List<String>{
        'damage', 'flood', 'loss', 'destroyed', 'broken',
        'submerged', 'washed away', 'hit', 'impact'
    };

    public static String extractKeywords(String content) {
        if (content == null) return '';
        String lower = content.toLowerCase();
        List<String> found = new List<String>();
        for (String kw : HAZARD_KEYWORDS) {
            if (lower.contains(kw)) found.add(kw);
        }
        return String.join(found, ', ');
    }

    public static String getSentiment(String content) {
        if (content == null) return 'Neutral';
        String lower = content.toLowerCase();
        for (String kw : PANIC_KEYWORDS) {
            if (lower.contains(kw)) return 'Panic';
        }
        for (String kw : NEGATIVE_KEYWORDS) {
            if (lower.contains(kw)) return 'Negative';
        }
        return 'Neutral';
    }

    public static Boolean isHazardRelated(String content) {
        if (content == null) return false;
        String lower = content.toLowerCase();
        for (String kw : HAZARD_KEYWORDS) {
            if (lower.contains(kw)) return true;
        }
        return false;
    }
}