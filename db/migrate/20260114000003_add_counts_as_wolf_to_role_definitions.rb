class AddCountsAsWolfToRoleDefinitions < ActiveRecord::Migration[7.2]
  def change
    add_column :role_definitions, :counts_as_wolf, :boolean, null: false, default: false
  end
end
