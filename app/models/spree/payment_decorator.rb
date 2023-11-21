##
# Extend {Spree::Payment} class
module Spree
  Payment.class_eval do
    scope :braintree, -> { where(source_type: 'Spree::BraintreeCheckout') }
  end
end
