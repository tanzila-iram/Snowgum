# Spree payment API assumes this serializer exists because it is a payment
# source. Called from Spree's own admin dashboard JS
module Spree
  module Api
    module V2
      module Platform
        class BraintreeCheckoutSerializer < BaseSerializer

        end
      end
    end
  end
end
