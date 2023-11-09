class RemoveGiftCards < ActiveRecord::Migration[6.1]
  def up
    execute <<-SQL
      DELETE FROM spree_gift_cards
      WHERE email ILIKE '%testing@example.com%' OR name ILIKE '%pHqghUme%' OR name ILIKE '%https://%';
    SQL
  end

  def down
    # no reversible
  end
end
