import { LightningElement, wire } from 'lwc';
import getApplications from '@salesforce/apex/ApplicationListController.getApplications';

const COLUMNS = [
    {
        label: 'Application', fieldName: 'recordUrl', type: 'url',
        typeAttributes: { label: { fieldName: 'name' }, target: '_blank' }
    },
    { label: 'Candidate', fieldName: 'candidateName' },
    { label: 'Position', fieldName: 'positionName' },
    { label: 'Status', fieldName: 'status' },
    { label: 'Reviews', fieldName: 'reviews', type: 'number', cellAttributes: { alignment: 'left' } },
    {
        label: 'Avg rating', fieldName: 'avgRating', type: 'number',
        typeAttributes: { minimumFractionDigits: 1, maximumFractionDigits: 1 },
        cellAttributes: { alignment: 'left' }
    }
];

const STATUS_OPTIONS = [
    { label: 'All statuses', value: 'ALL' },
    { label: 'Review Resume', value: 'Review Resume' },
    { label: 'Schedule Interview', value: 'Schedule Interview' },
    { label: 'Extend Offer', value: 'Extend Offer' },
    { label: 'Rejected', value: 'Rejected' }
];

export default class ApplicationExplorer extends LightningElement {
    columns = COLUMNS;
    statusOptions = STATUS_OPTIONS;
    status = 'ALL';
    searchTerm = '';
    minRating = 0;
    rows = [];
    error;
    searchTimer;

    // Reactive wire: when status, searchTerm or minRating change, Apex runs again
    @wire(getApplications, { status: '$status', searchTerm: '$searchTerm', minRating: '$minRating' })
    wiredApplications({ data, error }) {
        if (data) {
            this.rows = data.map((row) => ({
                ...row,
                recordUrl: '/lightning/r/Job_Application__c/' + row.id + '/view'
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.rows = [];
        }
    }

    get hasRows() {
        return this.rows.length > 0;
    }

    get resultLabel() {
        return this.rows.length + ' application(s)';
    }

    get errorMessage() {
        return this.error && this.error.body ? this.error.body.message : 'Something went wrong.';
    }

    handleSearch(event) {
        // Debounce: wait 300 ms after the last keystroke before calling Apex
        const value = event.target.value;
        window.clearTimeout(this.searchTimer);
        this.searchTimer = window.setTimeout(() => {
            this.searchTerm = value;
        }, 300);
    }

    handleStatus(event) {
        this.status = event.detail.value;
    }

    handleRating(event) {
        this.minRating = event.detail.value;
    }

    disconnectedCallback() {
        window.clearTimeout(this.searchTimer);
    }
}