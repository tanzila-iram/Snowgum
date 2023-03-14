require 'csv'

##
# Worker to check for exportOrdUpdate file in FTP path and update records
class StaminaOrderUpdate
  include Sidekiq::Worker
  include StaminaFtpHelper

  def perform
    file = 'exportOrdUpdate.txt'
    options = ftp_options(file)

    Net::FTP.open(options[:host], options[:username], options[:password]) do |ftp|
      ftp.chdir(options[:updates_path])

      if ftp.nlst.include?(file)
        ftp.gettextfile(options[:ftp_file_path], options[:local_file_path])

        errors = false
        row_errors = []
        file_contents = File.read(options[:local_file_path])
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

        success_or_fail = errors ? 'fail' : 'success'
        new_path = "#{options[:updates_path]}#{success_or_fail}/exportOrdUpdate-#{DateTime.current.strftime('%Y%m%d_%H%M%S')}.txt"
        new_local_path = options[:local_orders_path] + new_path

        ftp.rename(options[:updates_path] + file, new_path)
        File.rename(options[:local_file_path], new_local_path)

        errors ?
          OrderUpdateMailer.process_fail(new_local_path, row_errors).deliver :
          OrderUpdateMailer.process_success(new_local_path).deliver

        File.delete(new_local_path)
      end

      ftp.close
    end
  end
end
