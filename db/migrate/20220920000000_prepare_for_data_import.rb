class PrepareForDataImport < ActiveRecord::Migration[6.1]
  def change
    add_column :spree_addresses, :authority_to_leave, :boolean
    add_column :spree_addresses, :business_name, :string
    add_column :spree_addresses, :billing_changed_at, :datetime, default: '2020-01-01 00:00:00'

    add_column :spree_orders, :affiliate_code, :string
    add_column :spree_orders, :ftp_generated, :boolean, default: true
    add_column :spree_orders, :ftp_generated_at, :datetime, default: '1970-01-01 00:00:00'

    add_column :spree_users, :stamina_customer_number, :string
  end
end
