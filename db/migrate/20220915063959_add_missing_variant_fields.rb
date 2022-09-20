class AddMissingVariantFields < ActiveRecord::Migration[6.1]
  def change
    add_column :spree_products, :wholesale_only, :boolean, default: false
    add_column :spree_products, :wholesale_price, :decimal, precision: 10, scale: 2
    add_column :spree_products, :member_only, :boolean, default: false
    add_column :spree_products, :member_price, :decimal, precision: 10, scale: 2
  end
end
