import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class EmploymentWebsiteForm extends LightningElement {
    handleSuccess(event) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: 'Employment Website Added' + event.detail.id,
            variant: 'success'

        }));
    }
}