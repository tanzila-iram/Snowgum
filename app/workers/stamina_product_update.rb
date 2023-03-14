require 'csv'

##
# Worker to check for productQtysFil file in FTP path and update product records
class StaminaProductUpdate
  include Sidekiq::Worker
  include StaminaFtpHelper

  def perform
    file = 'productQtysFile.txt'
    options = ftp_options(file)

    Net::FTP.open(options[:host], options[:username], options[:password]) do |ftp|
      ftp.chdir(options[:updates_path])

      if ftp.nlst.include?(file)
        ftp.gettextfile(options[:ftp_file_path], options[:local_file_path])

        errors = false
        file_contents = File.read(options[:local_file_path])
        tsv = CSV.parse(file_contents, col_sep: "\t", headers: true)
        stock_location = Spree::StockLocation.find_by(admin_name: 'MDC')

        tsv.each do |row|
          begin
            sku = row['ProductCode']
            variant = Spree::Variant.find_by(sku: sku)

            if variant
              stock_item = variant.stock_items.first_or_create(stock_location: stock_location)
              current_stock_quantity = variant.stock_items.sum(:count_on_hand)
              new_stock_quantity = row['Avail_Qty'].to_i
              change_in_quantity = new_stock_quantity - current_stock_quantity

              variant.update_attribute(:track_inventory, true)
              stock_item.adjust_count_on_hand(change_in_quantity)
            end
          rescue StandardError => error
            errors = true
            print "Exception: #{row} | "
            print "#{error}\n\n"
          end
        end

        unless Rails.env.test?
          if errors
            new_path = "#{options[:updates_path]}productQtysFile-#{DateTime.now.strftime('%Y%m%d_%H%M%S')}.txt"
            ftp.rename(options[:updates_path] + file, new_path)
          else
            ftp.delete(options[:ftp_file_path])
          end

          File.delete(options[:local_file_path])
        end
      end

      ftp.close
    end
  end
end
