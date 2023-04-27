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
end
