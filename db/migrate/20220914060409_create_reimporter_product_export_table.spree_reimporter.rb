# This migration comes from spree_reimporter (originally 20170713140049)
class CreateReimporterProductExportTable < ActiveRecord::Migration[6.1]
  def change
    create_table :reimporter_product_exports do |t|
      t.integer :progress
      t.timestamps
    end
  end
end
