import { LightningElement, wire } from 'lwc';
import getActiveAlerts from 
  '@salesforce/apex/AlertService.getActiveAlerts';

export default class ActiveAlerts extends LightningElement {
    alerts = [];

    @wire(getActiveAlerts)
    wiredAlerts({ data }) {
        if (data) {
            this.alerts = data;
        }
    }

    get hasAlerts() {
        return this.alerts && this.alerts.length > 0;
    }
}