require 'rails_helper'

RSpec.describe Spree::Api::V2::Storefront::CheckoutController, type: :controller do
  describe '#clear_affiliate_cookie' do
    pending 'clears cookie only if order completed and code matches' do
      # Apparently CookieJar does not play nice with rspec on rails 5
      # Issue on https://github.com/rspec/rspec-rails/issues/1574
      # It works fine on console or development but for some reason does not do anything on test
      # Tried with suggestion on the link but no luck
      request.cookies['affiliate_code'] = 'TEST_AFFILIATE_CODE'
      order = create(:spree_order, affiliate_code: 'TEST_AFFILIATE_CODE', completed_at: DateTime.current)
      controller.instance_variable_set(:@order, order)

      controller.clear_affiliate_cookie

      expect(cookies['affiliate_code']).to be_nil
    end
  end

  describe '#recaptcha_verify' do
    before do
      allow(controller).to receive(:spree_current_order) { create(:spree_order) }

      @token = 'valid_token'
    end

    it 'renders a success response if token verified' do
      allow(controller).to receive(:verify_recaptcha).with(response: @token).and_return(true)

      spree_post :recaptcha_verify, recaptcha_token: @token

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq('success' => true)
    end

    it 'renders an error response when verification fails' do
      allow(controller).to receive(:verify_recaptcha).with(response: @token).and_return(false)

      spree_post :recaptcha_verify, recaptcha_token: @token

      expect(JSON.parse(response.body)).to eq('error' => 'reCAPTCHA verification failed, please try again.')
    end
  end

  describe '#client_token' do
    before do
      store = create(:store)
      order = create(:spree_order, store: store, token: 'valid_token')

      allow(controller).to receive(:spree_current_order) { order }
      allow(controller).to receive(:spree_current_store) { store }
      allow_any_instance_of(Spree::Gateway::BraintreeVzeroDropInUi).to receive(:client_token).and_return('test_token')
    end

    context 'when a payment method found' do
      before do
        create(:payment_method, active: true, type: 'Spree::Gateway::BraintreeVzeroDropInUi')
      end

      it 'returns true when recaptcha_verified?' do
        allow_any_instance_of(Spree::Order).to receive(:recaptcha_verified?).and_return(true)
      end

      it 'returns true when user present' do
        user = create(:spree_user)
        allow(controller).to receive(:spree_current_user) { user }
      end

      after do
        spree_get :client_token

        expect(JSON.parse(response.body)).to eq('client_token' => 'test_token')
      end
    end

    it 'returns an error message if no payment method found' do
      create(:payment_method, active: true, type: 'Spree::Gateway::InvalidGateway')

      spree_get :client_token

      expect(JSON.parse(response.body)).to eq('error' => 'Unable to generate client token')
    end
  end
end
