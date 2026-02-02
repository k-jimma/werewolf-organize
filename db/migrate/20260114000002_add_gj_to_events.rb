class AddGjToEvents < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :gj, :boolean, null: false, default: false
    change_column_null :events, :player_id, true
  end
end
