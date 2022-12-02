require 'spec_helper'

describe Spree::V2::Storefront::OptionValueSerializer do
  describe 'image_preview attribute' do
    it 'returns option value image url' do
      image = create(:image)
      option_value = create(:option_value, image: image.attachment.blob)
      serialized = Spree::V2::Storefront::OptionValueSerializer.new(option_value).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('image_preview')
      expect(serialized['attributes']['image_preview']).to include('thinking-cat.jpg')
    end
  end
end
