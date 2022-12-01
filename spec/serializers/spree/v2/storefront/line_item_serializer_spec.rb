require 'spec_helper'

describe Spree::V2::Storefront::LineItemSerializer do
  describe 'recommended_retail_price attribute' do
    it 'returns line item variant price' do
      variant = create(:variant, price: 123.45)
      line_item = create(:spree_line_item, variant: variant)
      serialized = Spree::V2::Storefront::LineItemSerializer.new(line_item).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('recommended_retail_price').with_value('123.45')
    end
  end

  describe 'club_price attribute' do
    it 'returns product member price' do
      product = create(:product, member_price: 123.45)
      line_item = create(:spree_line_item, product: product)
      serialized = Spree::V2::Storefront::LineItemSerializer.new(line_item).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('club_price').with_value('123.45')
    end
  end

  describe 'wholesale_price attribute' do
    it 'returns product wholesale price' do
      product = create(:product, wholesale_price: 123.45)
      line_item = create(:spree_line_item, product: product)
      serialized = Spree::V2::Storefront::LineItemSerializer.new(line_item).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('wholesale_price').with_value('123.45')
    end
  end

  describe 'image_preview attribute' do
    it 'returns variant option colour image url' do
      option_type = create(:option_type, name: 'Colour')
      image = create(:image)
      option_value = create(:option_value, image: image.attachment.blob, option_type: option_type)
      variant = create(:variant, option_values: [option_value])
      line_item = create(:spree_line_item, variant: variant)
      serialized = Spree::V2::Storefront::LineItemSerializer.new(line_item).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('image_preview')
      expect(serialized['attributes']['image_preview']).to include('thinking-cat.jpg')
    end
  end
end
