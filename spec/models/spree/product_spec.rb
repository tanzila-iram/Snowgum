require 'spec_helper'

describe Spree::Product do
  describe '#price_between' do
    it 'Return products that price full within the range passed' do

      product_1 = create(:product, member_price: 100)
      product_2 = create(:product, member_price: 50)
      product_3 = create(:product, member_price: 300)
      product_4 = create(:product, member_price: 150)

      expect(Spree::Product.all.price_between(100, 200).to_a).to include(product_1, product_4)
    end
  end

  describe '.like_any' do
    it 'matches products where name OR description matches all values in query' do
      create(:product, name: %w(not_scout not_flag).sample, description: %w(not_scout not_flag).sample)
      create(:product, name: %w(scout flag).sample, description: %w(scout flag).sample)
      name_matches = create(:product, name: 'Scout Flag', description: '')
      description_matches = create(:product, name: %w(not_scout not_flag).sample, description: 'Flag for Scout')

      expect(Spree::Product.like_any([:name, :description], [:scout, :flag])).to match_array([name_matches, description_matches])
    end
  end
end
