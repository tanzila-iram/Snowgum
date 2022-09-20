class CreateMviDeploymentSystems < ActiveRecord::Migration[Rails.version.gsub(Rails.version.match(/\..(\..*$)/).captures.last , '')]
  def change
    create_table :mvi_deployment_systems do |t|
      t.datetime :last_accessed_at
      t.boolean :prevent_shutdown, default: false
      t.integer :shutdown_delay
      t.timestamps
    end
  end
end
