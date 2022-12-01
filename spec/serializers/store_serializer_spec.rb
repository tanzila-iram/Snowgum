require 'spec_helper'

describe StoreSerializer do
  describe 'image attribute' do
    it 'returns published store slides' do
      create(:slide, published: true)
      create(:slide, published: false)
      store = create(:store)
      serialized = StoreSerializer.new(store).serializable_hash.as_json['data']

      expect(serialized).to have_relationship('slides').with_data([{"id"=>"1", "type"=>"slide"}])
    end
  end
end
