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
  end
end

