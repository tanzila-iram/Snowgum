##
# Used to override the default Spree's Order class
module Spree
  Order.class_eval do
    include StaminaFtpHelper

    after_commit :set_inspire_order, on: :create
    before_save :remove_gift_card, if: ->(obj) {obj.state_changed?(to: "payment")}

    validates :special_instructions, length: { maximum: 60 }

    def remove_gift_card
      Spree::Payment.where(order_id: self.id).destroy_all
    end
    ##
    # Refresh order after user has logged in. It updates cart with member prices if applicable.
    def refresh!
      update_line_item_prices!
      create_tax_charge!
      update_with_updater!
    end

    ##
    # Generates a FTP file for the stamina order system
    # @return (Boolean)
    def save_txt_file
      order = OrderDecorator.new(self)

      headings = ['CustomerOrderNumber', 'AccountNumber', 'PaymentGatewayNumber', 'OrderStatus',
        'OrderDate', 'FirstName', 'Surname', 'ClubMemberNumber', 'ScoutName', 'ScoutNumber',
        'InvoiceTo', 'InvoiceToDescription', 'CompanyName', 'AddressLine1', 'Suburb', 'State',
        'PostCode', 'Phone', 'Email', 'ProductCode', 'SkuCode', 'ProductName', 'Qty', 'UnitPrice',
        'PostageType', 'PostageAmount', 'TotalOrderValue', 'SpecialPrice', 'StartDate',
        'ExpiryDate', 'VoucherNumber', 'VoucherAmount', 'DiscountAmount', 'Comments', 'ATL',
        'CustomerId', 'PaymentType', 'Affiliate', 'AddressLine2', 'Country', 'BillAddressLine1',
        'BillAddressLine2', 'BillSuburb', 'BillState', 'BillPostCode', 'BillCountry']

      order_ship_address = self.ship_address
      order_ship_state = order_ship_address.state.try(:name) || order_ship_address.state_name
      # Send blank if country is Australia
      order_ship_country = order_ship_address.country == Spree::Country.default ? '' : "#{order_ship_address.country}"

      order_bill_address = self.bill_address
      order_bill_state = order_bill_address.state.try(:name) || order_bill_address.state_name
      # Send blank if country is Australia
      order_bill_country = order_bill_address.country == Spree::Country.default ? '' : "#{order_bill_address.country}"

      order_line_items = self.line_items.
        joins('JOIN spree_variants ON spree_line_items.variant_id = spree_variants.id').
        joins('JOIN spree_products ON spree_variants.product_id = spree_products.id').
        select('spree_line_items.*').
        select('spree_products.name AS product_name, spree_variants.sku AS sku_code')

      order_user = self.user

      # Test if the user's billing address changed since latest order
      billing_address_changed = true

      if order_user&.bill_address
        last_order_generated = order_user.orders.order(:ftp_generated_at).last
        billing_address_changed = order_user.bill_address.billing_changed_at > last_order_generated.ftp_generated_at
      end

      order_line_items_array = order_line_items.map do |line_item|
        fields = [
          "SGM-#{self.id + ORDER_STARTING_NUMBER}", # Customer Order Number
          (order_user.try(:id) || 'UNREGISTERED'), # AccountNumber
          'PaymentGatewayNumber', # PaymentGatewayNumber
          'Payment Approved', # OrderStatus
          self.completed_at.iso8601, # OrderDate
          order_ship_address.firstname, # FirstName
          order_ship_address.lastname, # Surname
          '', # ClubMemberNumber
          '', # ScoutName
          '', # ScoutNumber
          order.invoice_name, # InvoiceTo
          '', # InvoiceToDescription
          order_ship_address.company, # CompanyName
          order_ship_address.address1, # AddressLine1
          order_ship_address.city, # Suburb
          order_ship_state.upcase, # State
          order_ship_address.zipcode, # PostCode
          order_ship_address.phone, # Phone
          self.email, # Email
          line_item.sku_code, # ProductCode
          line_item.sku_code, # SkuCode
          line_item.product_name, # ProductName
          line_item.quantity, # QTY
          line_item.price, # UnitPrice
          self.find_line_item_shipping_method_name(line_item), # PostageType
          self.shipment_total, # PostageAmount
          self.total, # TotalOrderValue
          '', # SpecialPrice
          '', # StartDate
          '', # ExpiryDate
          '', # VoucherNumber
          '', # VoucherAmount
          (self.adjustment_total.to_f * -1), # DiscountAmount
          self.special_instructions, # Comments
          self.bill_address.authority_to_leave ? 'Y' : 'N',
          order_user.try(:stamina_customer_number).try(:presence) || 'NULL',
          payment_detail_line,
          self.affiliate_code,
          order_ship_address.address2, # AddressLine2
          order_ship_country # Country
        ]

        if billing_address_changed
          fields += [
            order_bill_address.address1, # BillAddressLine1
            order_bill_address.address2, # BillAddressLine2
            order_bill_address.city, # BillSuburb
            order_bill_state.upcase, # BillState
            order_bill_address.zipcode, # BillPostCode
            order_bill_country # BillCountry
          ]
        else
          fields += ['', '', '', '', '', '']
        end

        fields
      end

      file_name = "#{self.id + ORDER_STARTING_NUMBER}.txt"
      options = ftp_options(file_name)
      file = options[:local_orders_path] + file_name

      if out_file = File.new(file, 'w')
        out_file.puts(headings.join("\t"))
        order_line_items_array.each { |line_item| out_file.puts(line_item.join("\t")) }
        out_file.close

        Net::FTP.open(options[:host], options[:username], options[:password]) do |ftp|
          ftp.puttextfile(out_file)
        end

        File.delete(out_file)

        true
      else
        logger.warn "File not found: #{file}"
        false
      end
    end

    ##
    # Ship orders calling the ship! event on all shipments
    # @param (Array<String>)
    # @return nil
    def self.ship_items(ids)
      Spree::Shipment.where(order_id: ids, state: 'ready').each { |s| s.ship! }
    end

    ##
    # Overriding /spree_core-4.4.0/app/models/spree/order.rb
    # Not all adjustments have a source so this prevents blow up
    def valid_promotion_ids
      all_adjustments.eligible.nonzero.promotion.map { |a| a.source&.promotion_id }.compact.uniq
    end

    private

      # This is used to overrides spree default way of generating number,
      # so we can match Stamina's invoicing system
      def set_inspire_order
        order_number = (id + ORDER_STARTING_NUMBER).to_s

        update_column(:number, order_number) unless number == order_number
      end

      ##
      # Separate payment methods of this order and display as single string
      # @return (String)
      def payment_detail_line
        details = payments.joins(:payment_method).where.not(state: %w(failed invalid void)).reorder(:name).map do |p|
          "#{p.payment_method.try(:name).try(:delete, ' ').try(:remove, 'Via').try(:upcase)} #{p.amount}"
        end

        details.join(', ')
      end

      ##
      # Find shipping method name based on Shipment inventory units that match passed in line item
      # @param line_item (Spree::LineItem)
      # @return (String)
      def find_line_item_shipping_method_name(line_item)
        return unless line_item.is_a?(Spree::LineItem)

        line_item.inventory_units.first&.shipment&.shipping_method&.name.to_s
      end
  end
end

