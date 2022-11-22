# This may not be the best way but the only way I could override:
# spree_api-4.4.0/app/serializers/spree/v2/storefront/line_item_serializer.rb

module Spree
  module V2
    module Storefront
      class LineItemSerializer < BaseSerializer
        set_type   :line_item

        attributes :name, :quantity, :price, :slug, :options_text, :currency,
                   :display_price, :total, :display_total, :adjustment_total,
                   :display_adjustment_total, :additional_tax_total,
                   :discounted_amount, :display_discounted_amount,
                   :display_additional_tax_total, :promo_total, :display_promo_total,
                   :included_tax_total, :display_included_tax_total,
                   :pre_tax_amount, :display_pre_tax_amount, :public_metadata

        belongs_to :variant
        has_many :digital_links

        ##
        # Extended attributes
        # Line item prices can get updated when user logs in, so we still want access to the original RRP
        attribute :recommended_retail_price do |line_item| line_item.variant.price_including_vat_for(tax_zone: line_item.tax_zone) end
        attribute :club_price do |line_item| line_item.product.member_price end
        attribute :wholesale_price do |line_item| line_item.product.wholesale_price end
        attribute :image_preview do |line_item| line_item.variant.option_value_colour&.image&.url end
      end
    end
  end
end
