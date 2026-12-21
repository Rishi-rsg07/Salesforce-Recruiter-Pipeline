import { LightningElement, api } from 'lwc';

export default class RatingStars extends LightningElement {
    @api value = 0;
    @api maxStars = 5;

    get stars() {
        return Array.from({ length: this.maxStars }, (_, index) => {
            const number = index + 1;
            return {
                value: number,
                label: number + ' star' + (number > 1 ? 's' : '') + ' or more',
                cssClass: number <= this.value ? 'star filled' : 'star'
            };
        });
    }

    get summary() {
        return this.value > 0 ? this.value + ' or more' : 'Any rating';
    }

    handleClick(event) {
        const clicked = Number(event.currentTarget.dataset.value);
        // Clicking the selected star again clears the filter
        const newValue = clicked === this.value ? 0 : clicked;
        this.dispatchEvent(new CustomEvent('ratingchange', { detail: { value: newValue } }));
    }
}