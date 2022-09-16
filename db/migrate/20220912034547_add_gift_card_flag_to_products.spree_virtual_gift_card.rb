# This migration comes from spree_virtual_gift_card (originally 20140702153907)
class AddGiftCardFlagToProducts < ActiveRecord::Migration[4.2]
  def change
    add_column :spree_products, :gift_card, :boolean, default: false
  end
end
