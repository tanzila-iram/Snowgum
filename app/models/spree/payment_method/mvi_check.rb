##
# Spree Payment method for a check
module Spree
  class PaymentMethod::MviCheck < PaymentMethod::Check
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
      'mvi_check'
    end

    ##
    # Whether to auto capture or not
    # @return (boolean)
    def auto_capture?
      false
    end
  end
end
