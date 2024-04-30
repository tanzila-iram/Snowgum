##
# Override the {Spree::Shipment} class
module Spree
  Shipment.class_eval do
    ##
    # Calculate whether shipment is free based on any free shipping adjustments
    # @return (Boolean)
    def free?
      return true if final_price == BigDecimal(0)

      adjustments.promotion.any? do |p|
        p.source&.type == 'Spree::Promotion::Actions::FreeShipping'
      end
    end
  end
end

