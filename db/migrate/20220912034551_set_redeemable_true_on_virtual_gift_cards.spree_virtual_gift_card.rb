# This migration comes from spree_virtual_gift_card (originally 20151013214647)
class SetRedeemableTrueOnVirtualGiftCards < ActiveRecord::Migration[4.2]
  def up
    Spree::VirtualGiftCard.find_each do |gift_card|
      gift_card.update_attributes!(redeemable: true)
    end
  end

  def down
    #noop
  end
end
