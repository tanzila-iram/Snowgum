class CreateMviDeploymentUpdates < ActiveRecord::Migration[Rails.version.gsub(Rails.version.match(/\..(\..*$)/).captures.last , '')]
  def change
    create_table :mvi_deployment_updates do |t|
      t.text :update_commit
      t.text :comment
      t.datetime :schedule_time
      t.string :database_restore
      t.boolean :database_reset

      t.boolean :database_updated
      t.boolean :application_updated

      t.integer :deleted_by
      t.datetime :deleted_at
      t.timestamps
    end
  end
end
