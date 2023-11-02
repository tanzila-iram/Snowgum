class ChangeSpreeOrderFtpGeneratedDefault < ActiveRecord::Migration[6.1]
  def change
    change_column_default :spree_orders, :ftp_generated, from: true, to: false

    execute <<-SQL
      UPDATE spree_orders SET ftp_generated = false
        WHERE ftp_generated_at = '1970-01-01 00:00:00.000000' AND ftp_generated = true
        AND state = 'complete' AND payment_state = 'paid' AND shipment_state != 'shipped'
    SQL
  end
end
