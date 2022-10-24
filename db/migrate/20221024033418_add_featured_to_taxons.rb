class AddFeaturedToTaxons < ActiveRecord::Migration[6.1]
  def change
    add_column :spree_taxons, :featured, :boolean
  end
end
