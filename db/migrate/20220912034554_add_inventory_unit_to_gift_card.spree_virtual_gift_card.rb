# This migration comes from spree_virtual_gift_card (originally 20151110202752)
class AddInventoryUnitToGiftCard < ActiveRecord::Migration[4.2]
  def change
    add_column :spree_virtual_gift_cards, :inventory_unit_id, :integer
  end
end
