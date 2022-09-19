# This migration comes from spree_reimporter (originally 20170715151200)
class CreateReimporterProductImport < ActiveRecord::Migration[6.1]
  def change
    create_table :reimporter_product_imports do |t|
      t.integer :progress
      t.text :logs
      t.text :error_log
      t.timestamps
    end
  end
end
