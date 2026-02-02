class AddRuleSettingsToGames < ActiveRecord::Migration[7.2]
  def change
    add_column :games, :allow_consecutive_guard, :boolean, null: false, default: false
    add_column :games, :allow_no_bite, :boolean, null: false, default: false
    add_column :games, :allow_self_bite, :boolean, null: false, default: false
  end
end
