require 'rails_helper'

RSpec.describe Spree::Api::V2::ResourceController, type: :controller do
  describe '#handle_affiliate' do
    context 'when param passed' do
      it 'updates order affiliate code if current order' do
        order = create(:spree_order, affiliate_code: 'EXISTING_CODE')
        allow(controller).to receive(:spree_current_order) { order }
        allow(controller).to receive(:params) { { ac: 'TEST_AFFILIATE_CODE' } }

        controller.send(:handle_affiliate)

        expect(order.affiliate_code).to eq('EXISTING_CODE,TEST_AFFILIATE_CODE')
      end

      it 'activates promotion if eligible' do
        order = create(:spree_order)
        allow(controller).to receive(:spree_current_order) { order }
        allow(controller).to receive(:params) { { ac: 'TEST_AFFILIATE_CODE' } }
        create(:promotion, code: 'TEST_AFFILIATE_CODE')

        expect_any_instance_of(Spree::Promotion).to receive(:activate)

        controller.send(:handle_affiliate)
      end

      pending 'sets a cookie' do
        request.cookies['affiliate_code'] = nil
        allow(controller).to receive(:params) { { ac: 'TEST_AFFILIATE_CODE' } }

        controller.send(:handle_affiliate)

        expect(response.cookies['affiliate_code']).to eq('TEST_AFFILIATE_CODE')
      end
    end

    context 'when cookie present' do
      before do
        request.cookies['affiliate_code'] = 'TEST_AFFILIATE_CODE'
      end

      it 'updates order affiliate code if current order' do
        order = create(:spree_order, affiliate_code: 'EXISTING_CODE')
        allow(controller).to receive(:spree_current_order) { order }

        controller.send(:handle_affiliate)

        expect(order.affiliate_code).to eq('EXISTING_CODE,TEST_AFFILIATE_CODE')
      end

      it 'activates promotion if eligible' do
        order = create(:spree_order)
        create(:promotion, code: 'TEST_AFFILIATE_CODE')
        allow(controller).to receive(:spree_current_order) { order }
        allow(controller).to receive(:params) { { ac: 'TEST_AFFILIATE_CODE' } }

        expect_any_instance_of(Spree::Promotion).to receive(:activate)

        controller.send(:handle_affiliate)
      end
    end

    context 'when no param or cookie' do
      pending 'sets cookie if order' do
        other = create(:promotion_rule, type: 'Spree::Promotion::Rules::Affiliate')
        test = create(:promotion_rule, type: 'Spree::Promotion::Rules::Affiliate')
        test_promo = create(:promotion, code: 'TEST_AFFILIATE_CODE', promotion_rules: [test])
        other_promo = create(:promotion, code: 'OTHER_CODE', promotion_rules: [other])
        order = create(:spree_order, promotions: [test_promo, other_promo])
        allow(controller).to receive(:spree_current_order) { order }
        request.cookies['affiliate_code'] = nil

        spree_get :show

        expect(response.cookies['affiliate_code']).to eq('TEST_AFFILIATE_CODE,OTHER_CODE')
      end
    end
  end
end
