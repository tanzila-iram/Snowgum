require 'spec_helper'

RSpec.describe Spree::Promotion::Rules::FreeStandardShipping, type: :model do
  before do
    @rule = Spree::Promotion::Rules::FreeStandardShipping.new
    @user = build(:spree_user)
  end

  describe '#applicable?' do
    it 'returns "true" if promotable is a Spree::Order object' do
      order = build(:order, user: @user)

      expect(@rule.applicable?(order)).to be true
    end

    it 'returns "false" if promotable is not a Spree::Order object' do
      expect(@rule.applicable?(nil)).to be false
    end
  end

  describe '#eligible?' do
    before do
      @order = build(:order, user: @user)
    end

    context 'with shipment' do
      before do
        @shipment = build(:spree_shipment, order: @order)
      end

      it 'returns "true" if order has a shipment and shipping method code is "FREE"' do
        shipping_method = create(:shipping_method, code: 'DEFAULT FREE')
        shipping_rate = Spree::ShippingRate.new(shipping_method: shipping_method)
        @shipment.shipping_rates = [shipping_rate]
        @shipment.save!

        expect(@rule.eligible?(@order)).to be true
      end

      context 'when shipping method code is not "FREE"' do
        it 'removes all shipping adjustments from shipment' do
          shipping_method = create(:shipping_method, code: 'PAID')
          shipping_rate = Spree::ShippingRate.new(shipping_method: shipping_method)
          shipping_promotion_adjustment = create(:shipping_promotion_adjustment)
          regular_adjustment = create(:spree_adjustment)
          @shipment.adjustments = [shipping_promotion_adjustment, regular_adjustment]
          @shipment.shipping_rates = [shipping_rate]
          @shipment.save!

          @rule.eligible?(@order)

          expect(@shipment.adjustments).to eq([regular_adjustment])
        end

        it 'returns "false"' do
          shipping_method = create(:shipping_method, code: 'PAID')
          shipping_rate = Spree::ShippingRate.new(shipping_method: shipping_method)
          @shipment.shipping_rates = [shipping_rate]
          @shipment.save!

          expect(@rule.eligible?(@order)).to be false
        end
      end

      it 'returns "false" if shipment has no shipping method' do
        shipping_rate = Spree::ShippingRate.new(shipping_method: nil)
        @shipment.shipping_rates = [shipping_rate]
        @shipment.save!

        expect(@rule.eligible?(@order)).to be false
      end
    end

    it 'returns "false" if order has a no shipments' do
      expect(@rule.eligible?(@order)).to be false
    end
  end
end
