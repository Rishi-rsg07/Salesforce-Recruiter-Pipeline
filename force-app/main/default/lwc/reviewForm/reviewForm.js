import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ReviewForm extends LightningElement {
    handleSuccess(event) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: 'Review created with Id ' + event.detail.id,
            variant: 'success'
        }));

        this.template.querySelectorAll('lightning-input-field').forEach((field) => {
            field.reset();
        });
    }
}