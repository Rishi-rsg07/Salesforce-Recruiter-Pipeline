import { LightningElement, api } from 'lwc';
import verifyCandidate from '@salesforce/apex/PinCodeLookupService.verifyCandidate';

export default class PinCodeVerifier extends LightningElement {
    @api recordId;
    isLoading = false;
    result;
    errorMessage;

    get messageClass() {
        if (!this.result) {
            return '';
        }
        return this.result.found && this.result.stateMatches
            ? 'slds-text-color_success'
            : 'slds-text-color_error';
    }

    async handleVerify() {
        this.isLoading = true;
        this.errorMessage = undefined;
        this.result = undefined;
        try {
            // Imperative call: runs only when the user clicks, which suits a callout
            this.result = await verifyCandidate({ candidateId: this.recordId });
        } catch (error) {
            this.errorMessage = error && error.body ? error.body.message : 'Something went wrong.';
        } finally {
            this.isLoading = false;
        }
    }
}