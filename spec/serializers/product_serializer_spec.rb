require 'spec_helper'

describe ProductSerializer do
  describe 'attributes' do
    before do
      product = create(:product)
      allow_any_instance_of(Spree::Product).to receive(:taxons_for_store).and_return(Spree::Taxon.all)
      @serialized = ProductSerializer.new(product).serializable_hash.as_json['data']
    end

    it { expect(@serialized).to have_attribute('member_only') }
    it { expect(@serialized).to have_attribute('member_price') }
    it { expect(@serialized).to have_attribute('wholesale_only') }
    it { expect(@serialized).to have_attribute('wholesale_price') }
  end
end
