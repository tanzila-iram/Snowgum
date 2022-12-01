require 'spec_helper'

describe SlideSerializer do
  describe 'image attribute' do
    it 'returns slide image url' do
      slide = create(:slide)
      serialized = SlideSerializer.new(slide).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('image')
      expect(serialized['attributes']['image']).to include('thinking-cat.jpg')
    end
  end
end
