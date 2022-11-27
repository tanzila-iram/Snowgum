require 'spec_helper'

RSpec.describe Spree::Address, type: :model do
  describe '#check_changed' do
    before :all do
      date = DateTime.yesterday
      user = create(:spree_user)
      @address = create(:address, id: 123, billing_changed_at: date, billing_user: user)
    end

    it 'updates billing_changed_at if key field changes' do
      expect do
        @address.update!(address1: '123 Fake St')
      end.to change(@address, :billing_changed_at)
    end

    it 'does not update billing_changed_at if no key field changes' do
      expect do
        @address.update!(firstname: 'New Name')
      end.to_not change(@address, :billing_changed_at)
    end
  end
end
