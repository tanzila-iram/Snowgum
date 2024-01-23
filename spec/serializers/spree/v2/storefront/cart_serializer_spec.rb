require 'spec_helper'

describe Spree::V2::Storefront::CartSerializer do
  context 'attributes' do
    describe 'club_price_savings' do
      it 'returns zero when no line_items' do
        order = create(:spree_order)
        serialized = Spree::V2::Storefront::CartSerializer.new(order).serializable_hash.
          as_json['data']

        expect(serialized).to have_attribute('club_price_savings').with_value(0)
      end

      it 'returns total difference between rrp and club price on line items with member_price' do
        order = create(:spree_order, user: nil)

        product_one = create(:product, member_price: 10)
        variant_one = create(:variant, price: 30, product: product_one)
        create(:line_item, order: order, variant: variant_one)

        product_two = create(:product, member_price: nil)
        variant_two = create(:variant, price: 40, product: product_two)
        create(:line_item, order: order, variant: variant_two)

        serialized = Spree::V2::Storefront::CartSerializer.new(order.reload).serializable_hash.
          as_json['data']

        expect(serialized).to have_attribute('club_price_savings').with_value('20.0')
      end
    end

    context 'calculations' do
      before do
        allow_any_instance_of(Spree::PaymentMethod).to receive(:source_required?).and_return(false)

        order = create(:spree_order, total: 100)
        create(:payment, amount: 10, order: order, source_type: 'Spree::GiftCard')
        @serialized = Spree::V2::Storefront::CartSerializer.new(order.reload).serializable_hash.
          as_json['data']
      end

      describe 'gift_card' do
        it 'returns total applied gift card payments' do
          expect(@serialized).to have_attribute('gift_card').with_value('10.0')
        end
      end

      describe 'balance' do
        it 'returns cart balance minus any store credit' do
          expect(@serialized).to have_attribute('balance').with_value('90.0')
        end
      end
    end
  end
end
