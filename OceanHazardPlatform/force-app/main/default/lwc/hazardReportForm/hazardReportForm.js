import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createReport from '@salesforce/apex/HazardReportController.createReport';

export default class HazardReportForm extends LightningElement {
    @track hazardType   = '';
    @track severity     = '';
    @track description  = '';
    @track district     = '';
    @track reporterName = '';
    @track reporterEmail = '';
    @track latitude;
    @track longitude;
    @track locationStatus = '';
    @track isSubmitting = false;
    @track successMessage = '';
    recordId;

    hazardTypeOptions = [
        { label: 'Tsunami',               value: 'Tsunami' },
        { label: 'Storm Surge',           value: 'Storm Surge' },
        { label: 'High Waves',            value: 'High Waves' },
        { label: 'Swell Surge',           value: 'Swell Surge' },
        { label: 'Flood',                 value: 'Flood' },
        { label: 'Coastal Current',       value: 'Coastal Current' },
        { label: 'Abnormal Sea Behaviour',value: 'Abnormal Sea Behaviour' },
        { label: 'Other',                 value: 'Other' }
    ];

    severityOptions = [
        { label: 'Low',      value: 'Low' },
        { label: 'Medium',   value: 'Medium' },
        { label: 'High',     value: 'High' },
        { label: 'Critical', value: 'Critical' }
    ];

    handleHazardType(e)    { this.hazardType    = e.detail.value; }
    handleSeverity(e)      { this.severity      = e.detail.value; }
    handleDescription(e)   { this.description   = e.detail.value; }
    handleDistrict(e)      { this.district      = e.detail.value; }
    handleReporterName(e)  { this.reporterName  = e.detail.value; }
    handleReporterEmail(e) { this.reporterEmail = e.detail.value; }
    handleLatitude(e)      { this.latitude      = e.detail.value; }
    handleLongitude(e)     { this.longitude     = e.detail.value; }

    getLocation() {
        if (navigator.geolocation) {
            navigator.geolocation.getCurrentPosition(pos => {
                this.latitude       = pos.coords.latitude;
                this.longitude      = pos.coords.longitude;
                this.locationStatus = '✅ Location captured: '
                    + this.latitude.toFixed(4) + ', '
                    + this.longitude.toFixed(4);
            }, () => {
                this.locationStatus = '❌ Could not get location. Enter manually.';
            });
        }
    }

    handleSubmit() {
        if (!this.hazardType || !this.severity || !this.description) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Missing Fields',
                message: 'Please fill Hazard Type, Severity and Description.',
                variant: 'error'
            }));
            return;
        }
        this.isSubmitting = true;
        createReport({
            hazardType:    this.hazardType,
            severity:      this.severity,
            description:   this.description,
            district:      this.district,
            reporterName:  this.reporterName,
            reporterEmail: this.reporterEmail,
            lat:           this.latitude,
            lng:           this.longitude
        })
        .then(id => {
            this.recordId       = id;
            this.successMessage = '✅ Report submitted successfully! ID: ' + id;
            this.isSubmitting   = false;
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: 'Hazard report submitted!',
                variant: 'success'
            }));
        })
        .catch(error => {
            this.isSubmitting = false;
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: error.body.message,
                variant: 'error'
            }));
        });
    }
}