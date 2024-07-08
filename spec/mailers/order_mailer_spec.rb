require 'spec_helper'

describe Spree::OrderMailer, type: :mailer do
  include EmailSpec::Helpers
  include EmailSpec::Matchers

  describe '#confirm_email' do
    before do
      FopRemote.stub(:xml_to_pdf) { [] }
      user = create(:spree_user, email: 'test@example.com')
      @order = create(:spree_order_with_line_items, completed_at: DateTime.yesterday, id: 123456, user: user)
      @id = @order.id
    end

    context 'normal email' do
      before do
        @email = Spree::OrderMailer.confirm_email([@order, @id].sample, false)
      end

      it 'should have the correct to address' do
        expect(@email).to deliver_to('test@example.com')
      end

      it 'should have the correct subject' do
        expect(@email).to have_subject('Spree Test Store Order Confirmation #6123456')
      end

      it 'should have the correct attachment' do
        set_current_email(@email)
        expect(current_email_attachments[0].filename).to eq('6123456_invoice.pdf')
      end
    end

    context 'resent email' do
      it 'should have the correct subject' do
        email = Spree::OrderMailer.confirm_email([@order, @id].sample, true)

        expect(email).to have_subject('[RESEND] Spree Test Store Order Confirmation #6123456')
      end
    end
  end

  describe '#cancel_email' do
    before do
      user = create(:spree_user, email: 'test@example.com')
      @order = create(:spree_order_with_line_items, id: 123456, user: user)
      @id = @order.id
    end

    context 'normal email' do
      before do
        @email = Spree::OrderMailer.cancel_email([@order, @id].sample, false)
      end

      it 'should have the correct to address' do
        expect(@email).to deliver_to('test@example.com')
      end

      it 'should have the correct subject' do
        expect(@email).to have_subject('Snowgum - Cancellation of Order #6123456')
      end
    end

    context 'resent email' do
      it 'should have the correct subject' do
        email = Spree::OrderMailer.cancel_email([@order, @id].sample, true)

        expect(email).to have_subject('[RESEND] Snowgum - Cancellation of Order #6123456')
      end
    end
  end

  describe '#store_owner_notification_email' do
    before do
      order = create(:spree_order)
      id = order.id
      @email = Spree::OrderMailer.store_owner_notification_email([order, id].sample)
    end

    it 'should have the correct to address' do
      expect(@email).to deliver_to('store-owner@example.com')
    end

    it 'should have the correct subject' do
      expect(@email).to have_subject('Spree Test Store received a new guest checkout order')
    end
  end
end
