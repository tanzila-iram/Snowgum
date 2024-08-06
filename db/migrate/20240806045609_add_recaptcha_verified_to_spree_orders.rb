class AddRecaptchaVerifiedToSpreeOrders < ActiveRecord::Migration[6.1]
  def change
    add_column :spree_orders, :recaptcha_verified, :boolean, default: false
  end
end
