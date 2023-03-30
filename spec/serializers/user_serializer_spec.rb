require 'spec_helper'

describe UserSerializer do
  describe 'attributes' do
    before do
      user = create(:spree_user)
      @serialized = UserSerializer.new(user).serializable_hash.as_json['data']
    end

    it { expect(@serialized).to have_attribute('first_name') }
    it { expect(@serialized).to have_attribute('last_name') }
    it { expect(@serialized).to have_attribute('stamina_customer_number') }
  end
end
