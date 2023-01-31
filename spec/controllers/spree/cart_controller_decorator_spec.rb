require 'rails_helper'

RSpec.describe Spree::Api::V2::Storefront::CartController, type: :controller do
  describe '#associate' do
    before do
      store = create(:store)
      allow_any_instance_of(Spree::Core::ControllerHelpers::Store).to receive(:current_store).and_return(store)

      user = create(:spree_user)
      allow_any_instance_of(Spree::Api::V2::BaseController).to receive(:spree_authorize!).and_return(user)
      allow_any_instance_of(Spree::Api::V2::BaseController).to receive(:spree_current_user).and_return(user)

      @order = create(:spree_order, completed_at: nil, currency: 'USD', state: 'address', store_id: store.id,
        token: '123abc', user: nil)
    end

    it 'refreshes order if user' do
      patch :associate, params: { guest_order_token: '123abc' }

      expect(controller.response).to be_successful
    end

    it 'calls #refresh! on order' do
      expect_any_instance_of(Spree::Order).to receive(:refresh!)

      patch :associate, params: { guest_order_token: '123abc' }
    end
  end

  describe '#empty' do
    it 'deletes affiliate code cookie' do
      request.cookies['affiliate_code'] = 'TEST_AFFILIATE_CODE'

      spree_post :empty

      expect(response.cookies['affiliate_code']).to be_nil
    end
  end
end
