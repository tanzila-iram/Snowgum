##
# Override Spree::LineItem so we can have wholesale functionality
module Spree
  LineItem.class_eval do
    MAX_BRAINTREE_CHARS = 35

    ##
    # The order is only assigned to the line_item after it has been created,
    # so once this has happened we want to see if the user is a wholesaler and
    # set the price accordingly
    after_create do
      price = update_price

      self.update_attribute(:price, price)
    end

    ##
    # Override Spree::LineItem#update_price to account for wholesale price and member pricing
    # @return BigDecimal
    def update_price
      user = order.user

      if user.present? && user.is_wholesaler? && product.wholesale_price.present?
        self.price = product.wholesale_price
      elsif user.present? && product.member_price.present?
        self.price = product.member_price
      else
        self.price = variant.price_including_vat_for(tax_zone: tax_zone)
      end
    end

    ##
    # Format a line item name for gateway acceptance and readability. Braintree requires a max
    # length of 35 chars. This uses the truncate method to ensure ellipses is in the middle of the
    # string, not the end.
    # @return [String]
    def name
      str = variant.name
      remaining = str.last((MAX_BRAINTREE_CHARS - 3) / 2)

      str.truncate(MAX_BRAINTREE_CHARS, omission: "...#{remaining}", separator: ' ')
    end
  end
end
