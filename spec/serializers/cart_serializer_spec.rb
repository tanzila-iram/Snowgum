require 'spec_helper'

describe CartSerializer do
  describe 'club_price_savings attribute' do
    it 'returns zero when no line_items' do
      order = create(:spree_order)
      serialized = CartSerializer.new(order).serializable_hash.as_json['data']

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

      serialized = CartSerializer.new(order.reload).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('club_price_savings').with_value('20.0')
    end
  end
end
