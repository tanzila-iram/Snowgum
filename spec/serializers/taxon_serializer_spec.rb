require 'spec_helper'

describe TaxonSerializer do
  describe 'attributes' do
    it 'includes "featured" attribute' do
      taxon = create(:taxon, featured: true)
      serialized = TaxonSerializer.new(taxon).serializable_hash.as_json['data']

      expect(serialized).to have_attribute('featured').with_value(true)
    end
  end
end
