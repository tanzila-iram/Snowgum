require 'spec_helper'

describe Spree::LineItem do
  describe '#update_price' do
    it 'sets price to product whole sale price if wholesale user' do
      user = create(:wholesale_user)
      order = create(:order, user: user)
      product = create(:product, wholesale_price: 123)
      line_item = create(:line_item, order: order, product: product)

      line_item.update_price

      expect(line_item.price).to eq(123)
    end

    it 'sets price to product member price if member user' do
      user = create(:member_user)
      order = create(:order, user: user)
      product = create(:product, member_price: 456)
      line_item = create(:line_item, order: order, product: product)

      line_item.update_price

      expect(line_item.price).to eq(456)
    end

    it 'sets price to variant price if no user' do
      order = create(:order, user: nil)
      variant = create(:variant, price: 789)
      line_item = create(:line_item, order: order, variant: variant)

      line_item.update_price

      expect(line_item.price).to eq(789)
    end
  end
end
