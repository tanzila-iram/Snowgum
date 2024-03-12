# Overriding ShippingRateSerializer to add shipping_method attribute
module Spree
  module V2
    module Storefront
      class ShippingRateSerializer < BaseSerializer
        set_type :shipping_rate

        attributes :name, :selected, :final_price, :display_final_price, :cost,
          :display_cost, :tax_amount, :display_tax_amount, :shipping_method_id

        attribute :free do |shipping_rate|
          shipping_rate.free?
        end

        attribute :shipping_method do |shipping_rate|
          shipping_rate.shipping_method
        end
      end
    end
  end
end
