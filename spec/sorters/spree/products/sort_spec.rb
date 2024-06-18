require 'spec_helper'

describe Spree::Products::Sort do
  describe '#by_member_price' do
    it 'orders products by member_price, falling back to amount' do
      price_1 = create(:price, amount: '222.00', currency: 'AUD')
      variant_1 = create(:master_variant, prices: [price_1])
      product_1 = create(:product, master: variant_1)
      price_2 = create(:price, amount: '111.00', currency: 'AUD')
      variant_2 = create(:master_variant, prices: [price_2])
      product_2 = create(:product, master: variant_2, member_price: '333.00')
      scope = Spree::Product.all
      sort = Spree::Products::Sort.new(scope, 'AUD', { sort: 'member_price' })

      expect(sort.send(:by_member_price, scope)).to eq([product_1, product_2])
    end
  end

  describe '#by_name' do
    it 'orders products by name, putting snowgum products first' do
      product_1 = create(:product, name: "apple's")
      product_2 = create(:product, name: "snowgum apple's")
      product_3 = create(:product, name: 'Bananas', meta_keywords: "apple's")
      product_4 = create(:product, name: 'Snowgum bananas', meta_keywords: "apple's")
      product_5 = create(:product, name: 'pear', description: "apple's")
      product_6 = create(:product, name: 'fruit', description: "apple's")
      scope = Spree::Product.all
      sort = Spree::Products::Sort.new(scope, 'AUD', { filter: { name: "apple's" }, sort: 'name' })

      expect(sort.send(:by_name, scope)).to eq([product_2, product_1, product_4, product_3, product_6, product_5])
    end
  end

  describe '#by_default' do
    it 'orders products by default taxon position' do
      classification_1 = create(:classification, position: 1)
      product_1 = create(:product, classifications: [classification_1])
      classification_2 = create(:classification, position: 2)
      product_2 = create(:product, classifications: [classification_2])
      scope = Spree::Product.all
      sort = Spree::Products::Sort.new(scope, 'AUD')

      expect(sort.send(:by_default, scope)).to eq([product_1, product_2])
    end
  end
end
