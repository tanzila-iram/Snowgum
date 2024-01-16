require 'spec_helper'

describe Spree::V2::Storefront::ImageSerializer do
  describe 's3_original_url attribute' do
    it 'returns attachment url' do
      image = create(:image)
      serialized = Spree::V2::Storefront::ImageSerializer.new(image).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('s3_original_url')
      expect(serialized['attributes']['s3_original_url']).to include('thinking-cat.jpg')
    end
  end
end
