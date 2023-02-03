require 'csv'

##
# Worker to check for exportOrdUpdate file in FTP path and update records
class StaminaOrderUpdate
  include Sidekiq::Worker

  def perform
    path = ENV['ORDER_FTP_PATH'] || 'tmp/orders/'
    updates_path = "#{path}mvi_updates/"
    file_path = "#{updates_path}exportOrdUpdate.txt"

    if File.exist?(file_path)
      errors = false
      row_errors = []
      file_contents = File.read(file_path)
      tsv = CSV.parse(file_contents, col_sep: "\t", headers: true)
      orders_to_ship = []

      tsv.each_with_index do |row, index|
        begin
          order_number = row['Web_Order'].sub('SGM-', '')
          order = Spree::Order.find_by_number(order_number)
          customer = order.user
          shipment = order.shipments.first
          tracking_separator = '|'
          current_tracking = (shipment.tracking || '').split(tracking_separator)
          new_tracking = [row['Tracking_URL']]
          combined_tracking = (current_tracking | new_tracking).join(tracking_separator)

          shipment.tracking = combined_tracking
          shipment.save!

          orders_to_ship << order.id

          if customer&.stamina_customer_number.blank?
            customer.stamina_customer_number = row['Customer_ID']
            customer.save!
          end
        rescue StandardError => error
          errors = true
          line = index + 1
          row_errors << line

          print "Exception: #{row} | "
          print "#{error} | l:#{line}\n\n"
        end
      end

      Spree::Order.ship_items orders_to_ship

      if errors
        new_path = "#{updates_path}fail/exportOrdUpdate-#{DateTime.current.strftime('%Y%m%d_%H%M%S')}.txt"
        File.rename(file_path, new_path)
        OrderUpdateMailer.process_fail(new_path, row_errors).deliver
      else
        new_path = "#{updates_path}success/exportOrdUpdate-#{DateTime.current.strftime('%Y%m%d_%H%M%S')}.txt"
        File.rename(file_path, new_path)
        OrderUpdateMailer.process_success(new_path).deliver
      end
    end
  end
end
