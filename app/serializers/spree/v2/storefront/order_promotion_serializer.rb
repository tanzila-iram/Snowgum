##
# Overriding spree_api-4.4.0/app/serializers/spree/v2/storefront/promotion_serializer.rb
# Spree defines it as a PromotionSerializer, but it looks and quacks like an OrderPromotion
module Spree
  module V2
    module Storefront
      class OrderPromotionSerializer < BaseSerializer
        set_id     :promotion_id
        set_type   :promotion

        attributes :name, :description, :amount, :display_amount, :code, :public_metadata
      end
    end
  end
end
