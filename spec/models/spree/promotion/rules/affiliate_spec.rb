require 'spec_helper'

RSpec.describe Spree::Promotion::Rules::Affiliate, type: :model do
  before do
    @rule = Spree::Promotion::Rules::Affiliate.new
    @user = build(:spree_user)
  end

  describe '#applicable?' do
    it 'returns "true" if promotable is a Spree::Order object' do
      order = build(:order, user: @user)

      expect(@rule.applicable?(order)).to be true
    end

    it 'returns "false" if promotable is not a Spree::Order object' do
      expect(@rule.applicable?(nil)).to be false
    end
  end

  describe '#eligible?' do
    it 'returns "true"' do
      order = build(:order, user: @user)
      expect(@rule.eligible?(order)).to be true
    end
  end
end
