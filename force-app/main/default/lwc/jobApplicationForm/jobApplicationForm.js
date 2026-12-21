import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class JobApplicationForm extends LightningElement {
    @api recordId;

    handleSuccess(event) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: 'Job Application created with Id ' + event.detail.id,
            variant: 'success'
        }));
    }
}