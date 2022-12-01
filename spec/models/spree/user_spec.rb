require 'spec_helper'

describe Spree::User do
  describe '#full_name' do
    it 'returns upper case last name before first name' do
      user = create(:spree_user, first_name: 'Test', last_name: 'Name')

      expect(user.full_name).to eq('NAME, Test')
    end
  end

  describe '#is_wholesaler?' do
    it 'returns true for wholesale user' do
      wholesale_role = create(:role, name: :wholesaler)
      user = create(:spree_user, spree_roles: [wholesale_role])

      expect(user.is_wholesaler?).to be true
    end
  end

  describe '#is_member?' do
    it 'returns true for user' do
      user_role = create(:role, name: :user)
      user = create(:spree_user, spree_roles: [user_role])

      expect(user.is_member?).to be true
    end

    it 'returns true for admin' do
      admin_role = create(:role, name: :admin)
      user = create(:spree_user, spree_roles: [admin_role])

      expect(user.is_member?).to be true
    end
  end
end
