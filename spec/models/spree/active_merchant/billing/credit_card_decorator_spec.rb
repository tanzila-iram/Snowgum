require 'spec_helper'

RSpec.describe ActiveMerchant::Billing::CreditCard, type: :model do
  describe '#number=' do
    it 'maintains passed in value without altering/losing characters' do
      credit_card = ActiveMerchant::Billing::CreditCard.new(number: 'eCrypt:123ABC')
      expect(credit_card.number).to eq('eCrypt:123ABC')
    end
  end
end
