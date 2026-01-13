class AddCustomRolesSupport < ActiveRecord::Migration[7.2]
  def change
    add_column :role_settings, :name, :string
    add_column :role_settings, :result_options, :json, null: false, default: []

    add_reference :claims, :role_setting, foreign_key: true
    add_reference :judge_results, :role_setting, foreign_key: true
    add_column :judge_results, :result_text, :string
  end
end
