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

  describe '#name' do
    it 'returns full name when shorter than 36 chars' do
      name = 'a' * 35
      variant = create(:variant, name: name)
      line_item = create(:spree_line_item, variant: variant)

      expect(line_item.name).to eq(name)
    end

    it 'truncates to 35 chars when over 35 chars' do
      name = 'a bb ccc dddd eeeee fffff gggggg hhhhhhh'
      variant = create(:variant, name: name)
      line_item = create(:spree_line_item, variant: variant)

      expect(line_item.name).to eq('a bb ccc dddd...f gggggg hhhhhhh')
    end
  end
end
