##
# Extend Spree's Estimator class
module Spree
  module Stock
    Estimator.class_eval do
      private

      ##
      # Override #choose_default_shipping_rate to look for shipping method with "DEFAULT" in the code
      # before sorting by cost (default behaviour)
      # @param shipping_rates (Array)
      # @@return (ShippingRate)
      def choose_default_shipping_rate(shipping_rates)
        unless shipping_rates.empty?
          default_shipping_rate = shipping_rates.
            select{ |sr| Spree::ShippingMethod.find(sr.shipping_method_id).code.include?('DEFAULT') }.
            first
          lowest_cost = shipping_rates.min_by(&:cost)

          (default_shipping_rate || lowest_cost).selected = true
        end
      end
    end
  end
end
