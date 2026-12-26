/**
 * @description Record page component: review a quote, approve it, follow it
 *              to the ERP and email its PDF.
 * @author      Cafer Sadık Kaya
 * @date        2026-12-25
 */
import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningConfirm from 'lightning/confirm';
import { publish, MessageContext } from 'lightning/messageService';
import {
    getRecord,
    notifyRecordUpdateAvailable
} from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import QUOTE_CHANGED from '@salesforce/messageChannel/QuoteChanged__c';
import MODIFIED from '@salesforce/schema/Quote.LastModifiedDate';
import getReview from '@salesforce/apex/QuoteReviewController.getReview';
import approve from '@salesforce/apex/QuoteApprovalService.approve';
import retry from '@salesforce/apex/QuoteApprovalService.retry';
import sendToCustomer from '@salesforce/apex/QuotePdfService.sendToCustomer';

export default class ReviewWorkspace
    extends NavigationMixin(LightningElement) {
    @api recordId;
    busy = false;
    review = {};

    @wire(MessageContext) messageContext;

    @wire(getReview, { quoteId: '$recordId' })
    wiredReview(result) {
        this.review = result;
    }

    // An edit on the record page must show in the panel too.
    @wire(getRecord, { recordId: '$recordId', fields: [MODIFIED] })
    wiredRecord({ data }) {
        if (data && this.review.data) {
            refreshApex(this.review);
        }
    }

    get view() {
        return this.review.data;
    }

    get emailDisabled() {
        return this.busy || !this.view?.email;
    }

    get emailHint() {
        return this.view?.email
            ? 'Send to ' + this.view.email
            : 'Add an email address to the quote first';
    }

    async handleApprove() {
        const warning = this.view.overLimit
            ? ` The discount is over the ${this.view.discountLimit}% limit.`
            : '';
        const confirmed = await LightningConfirm.open({
            label: 'Approve quote',
            message:
                `Approve quote ${this.view.quoteNumber} and send it to the ` +
                `ERP?${warning}`
        });
        if (confirmed) {
            await this.run(approve, 'Quote approved', 'Approval failed');
        }
    }

    async handleRetry() {
        await this.run(retry, 'Sending again', 'Could not resend');
    }

    async handleSend() {
        const confirmed = await LightningConfirm.open({
            label: 'Email PDF',
            message: `Email the quote PDF to ${this.view.email}?`
        });
        if (confirmed) {
            await this.run(
                sendToCustomer, 'PDF saved and emailed', 'Sending failed'
            );
        }
    }

    async run(action, success, failure) {
        this.busy = true;
        try {
            await action({ quoteId: this.recordId });
            // Tell the record page its data changed.
            await notifyRecordUpdateAvailable(
                [{ recordId: this.recordId }]
            );
            await this.refresh();
            publish(this.messageContext, QUOTE_CHANGED, {
                recordId: this.recordId
            });
            this.toast(success, 'success');
        } catch (error) {
            this.toast(error.body?.message ?? failure, 'error');
        } finally {
            this.busy = false;
        }
    }

    refresh() {
        return refreshApex(this.review);
    }

    openLog() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.view.errorLogId,
                actionName: 'view'
            }
        });
    }

    toast(title, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, variant }));
    }
}
