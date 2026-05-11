import { LightningElement, wire, track } from 'lwc';
import getAllReports   from '@salesforce/apex/HazardReportController.getAllReports';
import getActiveHotspots from '@salesforce/apex/HazardReportController.getActiveHotspots';

export default class HazardMapDashboard extends LightningElement {
    @track mapMarkers   = [];
    @track allReports   = [];
    @track filterSeverity = '';
    @track filterType   = '';
    @track hotspotCount = 0;

    mapCenter = { location: { Latitude: 10.8505, Longitude: 76.2711 } };
    zoomLevel = 7;

    severityOptions = [
        { label: 'All Severities', value: '' },
        { label: 'Critical',       value: 'Critical' },
        { label: 'High',           value: 'High' },
        { label: 'Medium',         value: 'Medium' },
        { label: 'Low',            value: 'Low' }
    ];

    hazardTypeOptions = [
        { label: 'All Types',             value: '' },
        { label: 'Tsunami',               value: 'Tsunami' },
        { label: 'Storm Surge',           value: 'Storm Surge' },
        { label: 'High Waves',            value: 'High Waves' },
        { label: 'Flood',                 value: 'Flood' },
        { label: 'Swell Surge',           value: 'Swell Surge' }
    ];

    @wire(getAllReports)
    wiredReports({ data }) {
        if (data) {
            this.allReports = data;
            this.buildMarkers();
        }
    }

    @wire(getActiveHotspots)
    wiredHotspots({ data }) {
        if (data) this.hotspotCount = data.length;
    }

    buildMarkers() {
        let filtered = this.allReports;
        if (this.filterSeverity) {
            filtered = filtered.filter(r => r.Severity__c === this.filterSeverity);
        }
        if (this.filterType) {
            filtered = filtered.filter(r => r.Hazard_Type__c === this.filterType);
        }
        this.mapMarkers = filtered
            .filter(r => r.Latitude__c && r.Longitude__c)
            .map(r => ({
                location: {
                    Latitude:  r.Latitude__c,
                    Longitude: r.Longitude__c
                },
                title: r.Hazard_Type__c + ' — ' + r.Severity__c,
                description: r.Description__c + ' | District: ' + r.District__c,
                icon: r.Severity__c === 'Critical' ? 'utility:error'    :
                      r.Severity__c === 'High'     ? 'utility:warning'  :
                                                     'utility:info'
            }));
    }

    get totalReports()  { return this.allReports.length; }
    get criticalCount() { return this.allReports.filter(r => r.Severity__c === 'Critical').length; }
    get verifiedCount() { return this.allReports.filter(r => r.Is_Verified__c).length; }

    handleSeverityFilter(e) { this.filterSeverity = e.detail.value; this.buildMarkers(); }
    handleTypeFilter(e)     { this.filterType     = e.detail.value; this.buildMarkers(); }
    resetFilters()          { this.filterSeverity = ''; this.filterType = ''; this.buildMarkers(); }
}