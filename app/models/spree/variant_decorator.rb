##
# Override the {Spree::Variant} class, we literally only do this so the delivery price screen
# shows the correct prices for each line item
module Spree
  Variant.class_eval do
    delegate :meta_title, to: :product

    ##
    # @override price_in so that we can get the wholesale price
    def price_in(currency, user = nil)
      if user.present? && user.is_wholesaler? && self.product.wholesale_price.present?
        return Spree::Price.new(price: self.product.wholesale_price)
      elsif user.present? && user.is_member? && self.product.member_price.present?
        return Spree::Price.new(price: self.product.member_price)
      end

      prices.detect { |price| price.currency == currency } ||
        Spree::Price.new(variant_id: id, currency: currency)
    end

    ##
    # Find and return the "Colour" {OptionValue} of this {Variant}
    # @return {OptionValue}
    def option_value_colour
      option_values.detect { |o| o.option_type.name == 'Colour' }
    end

    ##
    # Override images method to fetch images for color variant and avoid recursion
    def images_new
      method(:images).super_method.call
    end

    def images
      color_value = option_value_colour
      return super unless color_value # Fallback to default if no color option

      # Find the first variant with the same color and return its images
      color_variant = product.variants.find do |variant|
        variant.id != self.id && variant.option_values.includes(:option_type).detect { |o| o.option_type.name == 'Colour' }
      end

      color_variant ? color_variant.images_new : super
    end
  end
end