/**
 * A customer's own quotes, their progress and the PDF.
 * @author Cafer Sadık Kaya
 */
import { LightningElement, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getMyQuotes from '@salesforce/apex/QuotePortalController.getMyQuotes';
import downloadPdf from '@salesforce/apex/QuotePortalController.downloadPdf';

export default class QuotePortal extends LightningElement {
    selectedId;
    busy = false;

    @wire(getMyQuotes) quotes;

    get rows() {
        return (this.quotes.data || []).map((row) => ({
            ...row,
            current: String(row.id === this.selected?.id)
        }));
    }

    get selected() {
        const data = this.quotes.data || [];
        return data.find((row) => row.id === this.selectedId) || data[0];
    }

    get isEmpty() {
        return this.quotes.data && this.quotes.data.length === 0;
    }

    select(event) {
        this.selectedId = event.currentTarget.dataset.id;
    }

    async download() {
        const quote = this.selected;
        this.busy = true;
        try {
            const data = await downloadPdf({ quoteId: quote.id });
            const link = document.createElement('a');
            link.href = 'data:application/pdf;base64,' + data;
            link.download = 'Quote-' + quote.quoteNumber + '.pdf';
            link.click();
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Could not download',
                    message: error.body?.message,
                    variant: 'error'
                })
            );
        } finally {
            this.busy = false;
        }
    }
}
