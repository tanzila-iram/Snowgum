##
# Define custom Spree rule. Promotion is only eligible if chosen shipping method allows "free" shipping.
module Spree
  class Promotion
    module Rules
      class FreeStandardShipping < Spree::PromotionRule
        def applicable?(promotable)
          promotable.is_a?(Spree::Order)
        end

        def eligible?(order, options={})
          shipment = order.shipments.first

          if shipment
            if shipment.shipping_method&.code&.include?('FREE')
              true
            else
              # In case we previously selected a free shipping method and now
              # select a paid shipping method we want to remove any previously
              # set adjustments.
              order.shipment_adjustments.promotion.destroy_all
              false
            end
          else
            false
          end
        end
      end
    end
  end
end
