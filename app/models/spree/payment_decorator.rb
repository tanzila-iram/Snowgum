##
# Extend {Spree::Payment} class
module Spree
  Payment.class_eval do
    scope :braintree, -> { where(source_type: 'Spree::BraintreeCheckout') }
    scope :credit_card, -> { where(source_type: 'Spree::CreditCard') }
  end
end
