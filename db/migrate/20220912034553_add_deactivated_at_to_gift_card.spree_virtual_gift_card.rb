# This migration comes from spree_virtual_gift_card (originally 20151109202300)
class AddDeactivatedAtToGiftCard < ActiveRecord::Migration[4.2]
  def change
    add_column :spree_virtual_gift_cards, :deactivated_at, :datetime
  end
end
