class AddRoleDefinitions < ActiveRecord::Migration[7.2]
  def change
    create_table :role_definitions do |t|
      t.references :game, null: false, foreign_key: true
      t.string :name, null: false
      t.string :alignment, null: false
      t.string :judge_result, null: false
      t.integer :slots, null: false, default: 0
      t.boolean :counts_as_wolf, null: false, default: false

      t.timestamps
    end

    add_reference :players, :role_definition, foreign_key: true
  end
end
