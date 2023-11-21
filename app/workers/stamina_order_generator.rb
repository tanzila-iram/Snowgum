##
# Worker to check for orders that match our conditions to generate the ftp order file every 30 minutes.
# Stamina checks FTP server every 5mins
# 2nd phantom process runs to process downloaded files into Visage backend
class StaminaOrderGenerator
  include Sidekiq::Worker

  def perform
    unfinished_orders = Spree::Order.where(ftp_generated: false, state: 'complete', payment_state: 'paid')

    finalised_orders = unfinished_orders.map do |order|
      begin
        order.save_txt_file ? order.id : nil
      rescue StandardError => e
        logger.error "Error saving order file: #{e}"
      end
    end

    Spree::Order.where(id: finalised_orders.compact).update_all({ ftp_generated: true,
      ftp_generated_at: DateTime.now })
  end
end
