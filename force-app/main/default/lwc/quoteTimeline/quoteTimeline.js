/**
 * Where a quote stands, as a row of steps.
 * @author Cafer Sadık Kaya
 */
import { LightningElement, api } from 'lwc';

const WORDS = {
    done: 'done',
    current: 'in progress',
    waiting: 'not started',
    stopped: 'not approved'
};

export default class QuoteTimeline extends LightningElement {
    @api steps = [];

    get items() {
        return (this.steps || []).map((step) => ({
            ...step,
            css: 'step ' + step.state,
            words: step.words ?? WORDS[step.state]
        }));
    }
}
