class AddGroupFlagToRoleSettings < ActiveRecord::Migration[7.2]
  def change
    add_column :role_settings, :is_group, :boolean, null: false, default: false
  end
end
