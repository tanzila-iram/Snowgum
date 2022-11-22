##
# Used to override the default Spree's Order class
module Spree
  Order.class_eval do
    after_commit :set_inspire_order, on: :create

    validates :special_instructions, length: { maximum: 60 }

    ##
    # Refresh order after user has logged in. It updates cart with member prices if applicable.
    def refresh!
      update_line_item_prices!
      create_tax_charge!
      update_with_updater!
    end

    private

      # This is used to overrides spree default way of generating number,
      # so we can match Stamina's invoicing system
      def set_inspire_order
        order_number = id + ORDER_STARTING_NUMBER
        update_column(:number, order_number) unless number == order_number
      end
  end
end

