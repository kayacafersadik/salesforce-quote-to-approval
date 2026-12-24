/**
 * @description Record page component: approve a quote and email its PDF.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { publish, MessageContext } from 'lightning/messageService';
import {
    getRecord,
    getFieldValue,
    notifyRecordUpdateAvailable
} from 'lightning/uiRecordApi';
import QUOTE_CHANGED from '@salesforce/messageChannel/QuoteChanged__c';
import STATUS from '@salesforce/schema/Quote.Status';
import approve from '@salesforce/apex/QuoteApprovalService.approve';
import sendToCustomer from '@salesforce/apex/QuotePdfService.sendToCustomer';

export default class ReviewWorkspace
    extends NavigationMixin(LightningElement) {
    @api recordId;
    busy = false;

    @wire(MessageContext) messageContext;
    @wire(getRecord, { recordId: '$recordId', fields: [STATUS] })
    quote;

    get status() {
        return getFieldValue(this.quote.data, STATUS);
    }
    get isPending() {
        return this.status !== 'Approved';
    }
    get isApproved() {
        return this.status === 'Approved';
    }

    async handleApprove() {
        this.busy = true;
        try {
            await approve({ quoteId: this.recordId });
            // Tell the record page its data changed.
            await notifyRecordUpdateAvailable(
                [{ recordId: this.recordId }]
            );
            publish(this.messageContext, QUOTE_CHANGED, {
                recordId: this.recordId
            });
            this.toast('Quote approved', 'success');
        } catch (error) {
            this.toast(error.body?.message ?? 'Approval failed', 'error');
        } finally {
            this.busy = false;
        }
    }

    async handleSend() {
        this.busy = true;
        try {
            await sendToCustomer({ quoteId: this.recordId });
            this.toast('PDF saved and emailed', 'success');
        } catch (error) {
            this.toast(error.body?.message ?? 'Sending failed', 'error');
        } finally {
            this.busy = false;
        }
    }

    toast(title, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, variant }));
    }

    openQuote() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: { recordId: this.recordId, actionName: 'view' }
        });
    }
}
