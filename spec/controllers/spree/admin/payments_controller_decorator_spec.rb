require 'rails_helper'

RSpec.describe Spree::Admin::PaymentsController, type: :controller do
  render_views

  before do
    @store = create(:store)
    @order = create(:spree_order, store_id: @store.id)

    allow_any_instance_of(Spree::Core::ControllerHelpers::Store).to receive(:current_store).and_return(@store)
    allow(controller).to receive(:invoke_callbacks).and_return(true)

    @user = create(:spree_admin_user)
    sign_in(@user)
  end

  describe 'POST #create' do
    context 'when payment method requires source' do
      it 'builds a payment with the provided source' do
        payment_method = create(:credit_card_payment_method)
        card = create(:credit_card)

        spree_post :create, order_id: @order.number, card: card, payment: { payment_method_id: payment_method }

        expect(assigns(:payment).source).to be_instance_of(Spree::CreditCard)
      end
    end

    context 'when payment method is BraintreeVzeroBase' do
      it 'creates a BraintreeCheckout and assigns it as the payment source' do
        payment_method = create(:vzero_gateway, stores: [@store])
        allow_any_instance_of(Spree::Gateway::Bogus).to receive(:source_required?).and_return(false)

        spree_post :create, order_id: @order.number, payment: { payment_method_id: payment_method }

        expect(assigns(:payment).source).to be_instance_of(Spree::BraintreeCheckout)
      end
    end

    context 'when payment is successfully created' do
      it 'redirects to the payments index' do
        payment_method = create(:credit_card_payment_method)
        allow_any_instance_of(Spree::Payment).to receive(:save).and_return(true)

        spree_post :create, order_id: @order.number, payment: { payment_method_id: payment_method }

        expect(response).to redirect_to(admin_order_payments_path(@order))
      end

      it 'processes payment if order completed and at checkout' do
        payment_method = create(:vzero_gateway, stores: [@store])
        allow_any_instance_of(Spree::Payment).to receive(:checkout?).and_return(true)
        allow_any_instance_of(Spree::Order).to receive(:completed?).and_return(true)

        expect_any_instance_of(Spree::Payment).to receive(:process!)

        spree_post :create, order_id: @order.number, payment: { payment_method_id: payment_method }
      end
    end

    context 'when payment creation fails' do
      it 'renders the new template with an error message' do
        payment_method = create(:credit_card_payment_method)
        allow_any_instance_of(Spree::Payment).to receive(:save).and_return(false)

        spree_post :create, order_id: @order.number, payment: { payment_method_id: payment_method }

        expect(response).to render_template(:new)
      end
    end

    context 'when Spree::Core::GatewayError occurs' do
      it 'redirects to the new payment path with an error message' do
        payment_method = create(:credit_card_payment_method)
        allow_any_instance_of(Spree::Payment).to receive(:save).and_raise(Spree::Core::GatewayError, 'Gateway error message')

        spree_post :create, order_id: @order.number, payment: { payment_method_id: payment_method }

        expect(response).to redirect_to(new_admin_order_payment_path(@order))
      end
    end
  end

  describe 'GET #index' do
    it 'refreshes braintree and credit card payments' do
      expect(controller).to receive(:refresh_braintree_payments)
      expect(controller).to receive(:refresh_credit_card_payments)

      spree_get :index, order_id: @order.number
    end

    it 'redirects to new_admin_order_payment_url when payments are empty' do
      spree_get :index, order_id: @order.number

      expect(response).to redirect_to(new_admin_order_payment_url(@order))
    end
  end

  describe 'GET #new' do
    it 'assigns client token' do
      create(:vzero_dropin_ui_gateway, stores: [@store])
      allow_any_instance_of(Spree::Gateway::BraintreeVzeroDropInUi).to receive(:client_token).
        and_return('sample_client_token')

      spree_get :new, order_id: @order.number

      expect(assigns(:client_token)).to eq('sample_client_token')
    end
  end

  describe '#refresh_braintree_payments' do
    context 'saves the payment and source records' do
      before do
        @payment = create(:braintree_vzero_payment, payment_type: '', state: :completed)
        controller.instance_variable_set(:@payments, Spree::Payment.all)
        transaction = double(:transaction, payment_instrument_type: 'paypal', status: 'test_status')
        allow(Braintree::Transaction).to receive(:find).and_return(transaction)

        controller.send(:refresh_braintree_payments)
      end

      it { expect(@payment.reload.payment_type).to eq('paypal') }
      it { expect(@payment.source.reload.state).to eq('test_status') }
    end
  end

  describe '#refresh_credit_card_payments' do
    context 'saving the payment source state' do
      before do
        gateway = create(:vzero_dropin_ui_gateway, stores: [@store])
        @payment = create(:spree_payment)
        controller.instance_variable_set(:@payments, Spree::Payment.all)
        allow(Spree::Gateway::BraintreeGateway).to receive(:first).and_return(gateway)
      end

      it 'sets payment state to "pending" when transaction status is "authorized" or "settlement_pending"' do
        transaction = double(:transaction, status: %w[authorized settlement_pending].sample)
        allow(Braintree::Transaction).to receive(:find).and_return(transaction)

        controller.send(:refresh_credit_card_payments)

        expect(@payment.reload.state).to eq('pending')
      end

      it 'sets payment state to "void" when transaction status is "voided"' do
        transaction = double(:transaction, status: 'voided')
        allow(Braintree::Transaction).to receive(:find).and_return(transaction)

        controller.send(:refresh_credit_card_payments)

        expect(@payment.reload.state).to eq('void')
      end

      it 'sets payment state to "completed" when transaction status is "settled", "submitted_for_settlement", or "settling"' do
        transaction = double(:transaction, status: %w[settled submitted_for_settlement settling].sample)
        allow(Braintree::Transaction).to receive(:find).and_return(transaction)

        controller.send(:refresh_credit_card_payments)

        expect(@payment.reload.state).to eq('completed')
      end

      it 'sets payment state to "failed" when transaction status is any else' do
        transaction = double(:transaction, status: 'other')
        allow(Braintree::Transaction).to receive(:find).and_return(transaction)

        controller.send(:refresh_credit_card_payments)

        expect(@payment.reload.state).to eq('failed')
      end
    end
  end
end
