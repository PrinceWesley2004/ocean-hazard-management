import { LightningElement, track } from 'lwc';

export default class OceanHazardDashboard extends LightningElement {

    activeTab = 'dashboard';

    @track reporterName = '';
    @track alertCount = 3;

    get navDashClass() {
        return this.activeTab === 'dashboard'
            ? 'nav-active'
            : '';
    }

    get navReportClass() {
        return this.activeTab === 'reports'
            ? 'nav-active'
            : '';
    }

    get navAlertClass() {
        return this.activeTab === 'alerts'
            ? 'nav-active'
            : '';
    }

    get navSocialClass() {
        return this.activeTab === 'social'
            ? 'nav-active'
            : '';
    }

    showDashboard() {
        this.activeTab = 'dashboard';
    }

    showReports() {
        this.activeTab = 'reports';
    }

    showAlerts() {
        this.activeTab = 'alerts';
    }

    showSocial() {
        this.activeTab = 'social';
    }

    handleName(event) {
        this.reporterName = event.target.value;
    }

    handleSubmit() {
        console.log('Submitted');
    }
}