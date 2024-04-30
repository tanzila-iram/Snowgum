require 'spec_helper'

describe Spree::Shipment do
  describe '#free?' do
    context 'returns true' do
      scenario 'final price is 0' do
        allow_any_instance_of(Spree::Shipment).to receive(:final_price).and_return(0.0)
        @shipment = create(:spree_shipment)
      end

      scenario 'free shipping promotion is linked to shipment' do
        allow_any_instance_of(Spree::Adjustment).to receive(:update!).and_return(nil)
        allow_any_instance_of(Spree::PromotionAction).to receive(:compute_amount).and_return(1)

        promotion = create(:promotion)
        source = create(:promotion_action, promotion: promotion, type: 'Spree::Promotion::Actions::FreeShipping')
        adjustment = create(:spree_adjustment, source: source, source_type: 'Spree::PromotionAction')
        @shipment = create(:spree_shipment, adjustments: [adjustment])
      end

      after do
        expect(@shipment.free?).to be true
      end
    end

    context 'returns false' do
      before do
        allow_any_instance_of(Spree::Adjustment).to receive(:update!).and_return(nil)
        allow_any_instance_of(Spree::PromotionAction).to receive(:compute_amount).and_return(1)

        @promotion = create(:promotion)
      end

      it 'source type is not free shipping' do
        source = create(:promotion_action, promotion: @promotion, type: 'Spree::Promotion::Actions::CreateAdjustment')
        adjustment = create(:spree_adjustment, source: source, source_type: 'Spree::PromotionAction')
        @shipment = create(:spree_shipment, adjustments: [adjustment])
      end

      it 'no applicable promotion adjustments' do
        source = create(:promotion_action, promotion: @promotion, type: nil)
        adjustment = create(:spree_adjustment, source: source, source_type: 'Spree::PromotionAction')
        @shipment = create(:spree_shipment, adjustments: [adjustment])
      end

      after do
        expect(@shipment.free?).to be false
      end
    end
  end
end
