# Overriding spree_api-4.4.0/app/serializers/spree/v2/storefront/promotion_serializer.rb

module Spree
  module V2
    module Storefront
      class PromotionSerializer < BaseSerializer
        set_type   :promotion

        attributes :name, :description, :code, :public_metadata

        has_many :products do |promotion|
          promotion.products
        end
      end
    end
  end
end
