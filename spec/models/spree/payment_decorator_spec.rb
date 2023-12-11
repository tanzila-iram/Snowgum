require 'spec_helper'

RSpec.describe Spree::Payment, type: :model do
  before do
    allow_any_instance_of(Spree::PaymentMethod).to receive(:source_required?).and_return(false)

    order = create(:spree_order)
    @braintree_payment = create(:payment, order: order, source_type: 'Spree::BraintreeCheckout')
    @credit_card_payment = create(:payment, order: order, source_type: 'Spree::CreditCard')
  end

  describe '.braintree' do
    it { expect(Spree::Payment.braintree).to eq([@braintree_payment]) }
  end

  describe '.credit_card' do
    it { expect(Spree::Payment.credit_card).to eq([@credit_card_payment]) }
  end
end
