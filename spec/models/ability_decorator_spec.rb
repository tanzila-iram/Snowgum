require 'spec_helper'
require 'cancan/matchers'

describe AbilityDecorator do
  describe 'every user' do
    subject { ability }
    let(:ability){ AbilityDecorator.new(user) }
    let(:user){ build(:spree_user) }

    it { should_not be_able_to(:read, Spree::Product.new(member_only: true)) }
    it { should_not be_able_to(:index, Spree::Product.new(member_only: true)) }
    it { should_not be_able_to(:read, Spree::Product.new(wholesale_only: true)) }
    it { should_not be_able_to(:index, Spree::Product.new(wholesale_only: true)) }
  end

  describe 'user with role' do
    subject { ability }
    let(:ability){ AbilityDecorator.new(user) }
    let(:user){ create(:spree_user) }

    it { should be_able_to(:read, Spree::Product.new(member_only: true)) }
    it { should be_able_to(:index, Spree::Product.new(member_only: true)) }
  end

  describe 'wholesaler' do
    subject { ability }
    let(:ability){ AbilityDecorator.new(user) }
    let(:user){ create(:wholesale_user) }

    it { should be_able_to(:read, Spree::Product.new(wholesale_only: true)) }
    it { should be_able_to(:index, Spree::Product.new(wholesale_only: true)) }
  end

  describe 'admin user' do
    subject { ability }
    let(:ability){ AbilityDecorator.new(user) }
    let(:user){ create(:spree_admin_user) }

    it { should be_able_to(:manage, :all) }
  end
end
