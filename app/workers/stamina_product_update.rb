require 'csv'

##
# Worker to check for productQtysFil file in FTP path and update product records
class StaminaProductUpdate
  include Sidekiq::Worker

  def perform
    path = ENV['ORDER_FTP_PATH'] || 'tmp/orders/'
    updates_path = "#{path}mvi_updates/"
    file_path = "#{updates_path}productQtysFile.txt"

    if File.exist?(file_path)
      errors = false
      file_contents = File.read(file_path)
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
          new_path = "#{updates_path}productQtysFile-#{DateTime.now.strftime('%Y%m%d_%H%M%S')}.txt"
          File.rename(file_path, new_path)
        else
          File.delete(file_path)
        end
      end
    end
  end
end
