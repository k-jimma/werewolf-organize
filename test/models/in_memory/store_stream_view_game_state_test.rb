require "test_helper"

module InMemory
  class StoreStreamViewGameStateTest < ActiveSupport::TestCase
    test "current_game exposes my_role_definition_id" do
      store = Store.new

      assert_respond_to store.current_game, :my_role_definition_id
      assert_nil store.current_game.my_role_definition_id
    end

    test "current_game initializes stream_layout with defaults" do
      store = Store.new

      assert_respond_to store.current_game, :stream_layout
      assert_equal InMemory::Store.default_stream_layout, store.current_game.stream_layout
      refute_same InMemory::Store::DEFAULT_STREAM_LAYOUT, store.current_game.stream_layout
    end

    test "current_stream_layout returns current defaults" do
      store = Store.new

      assert_equal InMemory::Store.default_stream_layout, store.current_stream_layout
    end

    test "current_my_role_definition resolves selected role definition" do
      store = Store.new
      role = store.create_role_definition!(
        name: "占い師",
        alignment: "villager",
        judge_result: "white",
        slots: 1,
        counts_as_wolf: false
      )

      store.update_my_role!(role_definition_id: role.id)

      assert_equal role.id, store.current_game.my_role_definition_id
      assert_equal role.id, store.current_my_role_definition.id
    end

    test "update_stream_layout! merges selected values into defaults" do
      store = Store.new

      store.update_stream_layout!(
        "claim_card_columns" => "3",
        "show_my_role" => "false",
        "block_order" => %w[claims header events]
      )

      assert_equal 3, store.current_stream_layout["claim_card_columns"]
      assert_equal false, store.current_stream_layout["show_my_role"]
      assert_equal %w[claims header events], store.current_stream_layout["block_order"]
      assert_equal "side", store.current_stream_layout["event_panel_position"]
    end

    test "destroy_role_definition! clears my_role_definition_id when selected role is removed" do
      store = Store.new
      role = store.create_role_definition!(
        name: "霊能者",
        alignment: "villager",
        judge_result: "white",
        slots: 1,
        counts_as_wolf: false
      )

      store.update_my_role!(role_definition_id: role.id)
      store.destroy_role_definition!(role.id)

      assert_nil store.current_game.my_role_definition_id
      assert_nil store.current_my_role_definition
    end
  end
end
