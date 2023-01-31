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
end
