require "test_helper"

module InMemory
  class StoreIdReferenceValidationTest < ActiveSupport::TestCase
    test "parse_entity_id rejects non numeric and non positive values" do
      store = Store.new

      assert_nil store.parse_entity_id(nil)
      assert_nil store.parse_entity_id("")
      assert_nil store.parse_entity_id("abc")
      assert_nil store.parse_entity_id("-1")
      assert_nil store.parse_entity_id("0")
      assert_equal 12, store.parse_entity_id("12")
    end

    test "upsert_event raises for non existing player id when not gj" do
      store = Store.new

      assert_raises(ArgumentError) do
        store.upsert_event(event_type: "execution", day_number: 1, player_id: 999_999, gj: false)
      end
    end

    test "upsert_claim raises for non existing player id" do
      store = Store.new

      assert_raises(ArgumentError) do
        store.upsert_claim(player_id: 999_999, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)
      end
    end

    test "upsert_judge_result raises for non existing actor or target player id" do
      store = Store.new
      actor = store.add_player(name: "Actor", number: 1, position: 1)

      assert_raises(ArgumentError) do
        store.upsert_judge_result(
          day_number: 1,
          judge_type: "seer",
          role_setting_id: nil,
          actor_player_id: 999_999,
          target_player_id: actor.id,
          result: "white"
        )
      end

      assert_raises(ArgumentError) do
        store.upsert_judge_result(
          day_number: 1,
          judge_type: "seer",
          role_setting_id: nil,
          actor_player_id: actor.id,
          target_player_id: 999_999,
          result: "white"
        )
      end
    end
  end
end
