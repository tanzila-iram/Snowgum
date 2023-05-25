module ActiveMerchant
  module Billing
    CreditCard.class_eval do
      ##
      # Overriding the #number setting for CreditCard. ActiveMerchant::Billing::CreditCard removes
      # all non-digit characters, but we need it to be unmodified since it comes through encrypted
      # from client side.
      # @param value
      def number=(value)
        @number = value
      end
    end
  end
end
