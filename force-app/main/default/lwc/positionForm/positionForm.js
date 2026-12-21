import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class PositionForm extends LightningElement {
    handleSuccess(event) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: 'Position Created' + event.detail.id,
            variant: 'success'

        }));
    }
}