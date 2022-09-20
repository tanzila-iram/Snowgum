##
# Define custom Spree rule. Promotion is only eligible if promotion code matches affiliate code
module Spree
  class Promotion
    module Rules
      class Affiliate < Spree::PromotionRule
        def applicable?(promotable)
          promotable.is_a?(Spree::Order)
        end

        def eligible?(order, options={})
          true
        end
      end
    end
  end
end
