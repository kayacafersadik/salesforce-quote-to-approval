/**
 * @description Jest: runs on every commit, no org needed.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
import { createElement } from 'lwc';
import ReviewWorkspace from 'c/reviewWorkspace';
import getReview from '@salesforce/apex/QuoteReviewController.getReview';
import approve from '@salesforce/apex/QuoteApprovalService.approve';
import LightningConfirm from 'lightning/confirm';

jest.mock(
    '@salesforce/apex/QuoteReviewController.getReview',
    () => {
        const { createApexTestWireAdapter } =
            require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);
jest.mock(
    '@salesforce/apex/QuoteApprovalService.approve',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

const OPEN = {
    quoteNumber: '00000001',
    total: 100,
    discount: 0,
    discountLimit: 15,
    overLimit: false,
    canApprove: true,
    steps: []
};

function render(data) {
    const element = createElement('c-review-workspace', {
        is: ReviewWorkspace
    });
    element.recordId = '0Q0000000000001';
    document.body.appendChild(element);
    if (data) {
        getReview.emit(data);
    }
    return element;
}

const find = (element, id) =>
    element.shadowRoot.querySelector(`[data-id="${id}"]`);
const settle = () => new Promise((resolve) => setTimeout(resolve, 0));

describe('c-review-workspace', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('shows a spinner while the quote loads', () => {
        const element = render();
        expect(
            element.shadowRoot.querySelector('lightning-spinner')
        ).not.toBeNull();
        expect(find(element, 'approve')).toBeNull();
    });

    it('warns about a discount over the limit', async () => {
        const element = render({ ...OPEN, discount: 20, overLimit: true });
        await settle();
        expect(find(element, 'discount').textContent).toContain('20');
    });

    it('shows an ERP failure with a way to resend', async () => {
        const element = render({
            ...OPEN,
            canApprove: false,
            failed: true,
            canRetry: true,
            errorMessage: 'ERP answered 500'
        });
        await settle();
        expect(find(element, 'failure').textContent).toContain('500');
        expect(find(element, 'retry')).not.toBeNull();
        expect(find(element, 'approve')).toBeNull();
    });

    it('approves only after the user confirms', async () => {
        LightningConfirm.open = jest.fn().mockResolvedValue(false);
        const element = render(OPEN);
        await settle();
        find(element, 'approve').click();
        await settle();
        expect(approve).not.toHaveBeenCalled();

        LightningConfirm.open.mockResolvedValue(true);
        find(element, 'approve').click();
        await settle();
        expect(approve).toHaveBeenCalledWith({
            quoteId: '0Q0000000000001'
        });
    });
});
