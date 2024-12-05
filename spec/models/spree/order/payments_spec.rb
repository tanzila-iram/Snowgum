require 'rails_helper'

RSpec.describe Spree::Order::Payments, type: :model do
  context 'process payments methods' do
    before do
      @order = create(:spree_order)
    end

    describe '#process_payments!' do
      it 'calls #process_payments_with with ":process!"' do
        expect(@order).to receive(:process_payments_with).with(:process!)

        @order.process_payments!
      end
    end

    describe '#authorize_payments!' do
      it 'calls #process_payments_with with ":authorize!"' do
        expect(@order).to receive(:process_payments_with).with(:authorize!)

        @order.authorize_payments!
      end
    end

    describe '#capture_payments!' do
      it 'calls #process_payments_with with ":purchase!"' do
        expect(@order).to receive(:process_payments_with).with(:purchase!)

        @order.capture_payments!
      end
    end
  end

  describe '#pending_payments' do
    it 'returns pending payments only' do
      pending = create(:spree_payment, state: :pending)
      not_pending = create(:spree_payment)
      order = create(:spree_order, payments: [pending, not_pending])

      expect(order.pending_payments).to match_array([pending])
    end
  end

  describe '#unprocessed_payments' do
    it 'returns pending payments only' do
      checkout = create(:spree_payment, state: :checkout)
      processed = create(:spree_payment, state: :completed)
      order = create(:spree_order, payments: [checkout, processed])

      expect(order.unprocessed_payments).to match_array([checkout])
    end
  end

  describe 'process_payments_with' do
    it 'returns nil if payment_total > total' do
      order = create(:spree_order, payment_total: 10, total: 1)

      expect(order.send(:process_payments_with, :process!)).to be_nil
    end

    it 'raises gateway error, rescued as FALSE, if no unprocessed payments' do
      processed = create(:spree_payment, amount: 10, state: :completed)
      order = create(:spree_order, payments: [processed], payment_total: 1, total: 20)

      expect(order.send(:process_payments_with, :process!)).to be false
    end

    context 'payment total summing' do
      before do
        allow_any_instance_of(Spree::Gateway::Bogus).to receive(:preferences).and_return({})
        allow_any_instance_of(Spree::Gateway::Bogus).to receive(:auto_capture?).and_return(true)
      end

      it 'sets payment total' do
        @order = create(:spree_order, payment_total: 0, store: create(:store), total: 15)
        create(:spree_payment, amount: 15, order: @order, state: :checkout)
      end

      it 'does not double-count store credit payments exceeding the remaining total' do
        user = create(:spree_user, email: 'test@test.com')
        @order = create(:spree_order, payment_total: 0, store: create(:store), total: 15, user: user)
        create(:spree_payment, amount: 5, order: @order, state: :checkout)
        create(:spree_store_credit_payment, amount: 15, order: @order, state: :checkout)

        after do
          @order.send(:process_payments_with, :process!)
          expect(@order.payment_total).to eq(15)
        end
      end

      it 'does not double up gift card amounts' do
        user = create(:spree_user, email: 'test@test.com')
        @order = create(:spree_order, payment_total: 0, store: create(:store), total: 15, user: user)
        create(:spree_gift_card_payment, amount: 10, order: @order, state: :checkout)
        create(:spree_payment, amount: 5, order: @order, state: :checkout)
      end

      after do
        @order.send(:process_payments_with, :process!)

        expect(@order.payment_total).to eq(15)
      end
    end
  end
end
