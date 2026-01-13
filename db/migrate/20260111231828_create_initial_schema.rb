class CreateInitialSchema < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      t.string :name
      t.string :token, null: false

      t.timestamps
    end

    add_index :users, :token, unique: true

    create_table :games do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title
      t.text :rule_memo
      t.integer :current_day_number, null: false, default: 1

      t.timestamps
    end

    create_table :players do |t|
      t.references :game, null: false, foreign_key: true
      t.integer :number, null: false
      t.string :name
      t.string :color
      t.integer :position, null: false

      t.timestamps
    end

    add_index :players, [:game_id, :number], unique: true
    add_index :players, [:game_id, :position]

    create_table :days do |t|
      t.references :game, null: false, foreign_key: true
      t.integer :number, null: false

      t.timestamps
    end

    add_index :days, [:game_id, :number], unique: true

    create_table :events do |t|
      t.references :game, null: false, foreign_key: true
      t.references :day, null: false, foreign_key: true
      t.integer :event_type, null: false
      t.references :player, null: false, foreign_key: true
      t.text :note

      t.timestamps
    end

    add_index :events, [:game_id, :event_type]

    create_table :claims do |t|
      t.references :game, null: false, foreign_key: true
      t.references :player, null: false, foreign_key: true
      t.integer :role_type, null: false
      t.integer :day_number
      t.text :memo

      t.timestamps
    end

    add_index :claims, [:game_id, :player_id]

    create_table :judge_results do |t|
      t.references :game, null: false, foreign_key: true
      t.references :day, null: false, foreign_key: true
      t.integer :judge_type, null: false
      t.references :actor_player, null: false, foreign_key: { to_table: :players }
      t.references :target_player, null: false, foreign_key: { to_table: :players }
      t.integer :result, null: false

      t.timestamps
    end

    add_index :judge_results, [:game_id, :judge_type]

    create_table :notes do |t|
      t.references :game, null: false, foreign_key: true
      t.integer :kind, null: false
      t.references :player, foreign_key: true
      t.text :body, null: false

      t.timestamps
    end

    create_table :role_settings do |t|
      t.references :game, null: false, foreign_key: true
      t.string :role_type, null: false
      t.integer :slots, null: false

      t.timestamps
    end

    add_index :role_settings, [:game_id, :role_type]

    create_table :layout_templates do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.boolean :is_default, null: false, default: false
      t.integer :max_players, null: false
      t.json :config_json, null: false, default: {}

      t.timestamps
    end

    create_table :share_tokens do |t|
      t.references :game, null: false, foreign_key: true
      t.string :token, null: false
      t.integer :token_type, null: false
      t.references :layout_template, foreign_key: true
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :share_tokens, :token, unique: true
    add_index :share_tokens, [:game_id, :token_type]
  end
end
