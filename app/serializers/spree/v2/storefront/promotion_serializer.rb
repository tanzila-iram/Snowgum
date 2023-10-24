# Overriding spree_api-4.4.0/app/serializers/spree/v2/storefront/promotion_serializer.rb

module Spree
  module V2
    module Storefront
      class PromotionSerializer < BaseSerializer
        set_type   :promotion

        attributes :name, :description, :code, :public_metadata

        has_many :products do |order_promotion_or_promotion|
          # Depending on the context, this serializer can be an OrderPromotion instead of a Promotion
          # Why? That is a question for Spree.

          order_promotion_or_promotion.products rescue order_promotion_or_promotion.promotion.products
        end
      end
    end
  end
end
