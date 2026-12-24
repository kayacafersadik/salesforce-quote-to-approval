/**
 * @description Jest: runs on every commit, no org needed.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
import { createElement } from 'lwc';
import ReviewWorkspace from 'c/reviewWorkspace';

describe('c-review-workspace', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
    });

    it('shows a spinner while the quote loads', () => {
        const element = createElement('c-review-workspace', {
            is: ReviewWorkspace
        });
        document.body.appendChild(element);

        const spinner =
            element.shadowRoot.querySelector('lightning-spinner');
        expect(spinner).not.toBeNull();
    });
});
