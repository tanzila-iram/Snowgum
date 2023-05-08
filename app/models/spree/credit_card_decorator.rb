module Spree
  module CreditCardDecorator
    def self.prepended(base)
      # base.before_validation :set_last_digits
    end
  end
end
::Spree::CreditCard.prepend Spree::CreditCardDecorator