##
# Spree Payment method for a Bank Transfer
module Spree
  class PaymentMethod::BankTransfer < PaymentMethod::Check
    ##
    # Sets the default class of the check
    # @return (object)
    def provider_class
      self.class
    end

    ##
    # Determines which partial to use in gateway
    # @return (String)
    def method_type
      'bank_transfer'
    end

    ##
    # Whether to auto capture or not
    # @return (boolean)
    def auto_capture?
      false
    end
  end
end
