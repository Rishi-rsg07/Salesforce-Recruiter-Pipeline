import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class JobPostingForm extends LightningElement {
    @api recordId;

    handleSuccess(event) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: 'Job Posting created with Id ' + event.detail.id,
            variant: 'success'
        }));
    }
}