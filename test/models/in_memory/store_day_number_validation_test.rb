require "test_helper"

module InMemory
  class StoreDayNumberValidationTest < ActiveSupport::TestCase
    test "parse_day_number accepts valid integer strings" do
      store = Store.new

      assert_equal 1, store.parse_day_number("1")
      assert_equal 12, store.parse_day_number("12")
    end

    test "parse_day_number rejects invalid values" do
      store = Store.new

      assert_nil store.parse_day_number(nil)
      assert_nil store.parse_day_number("")
      assert_nil store.parse_day_number("0")
      assert_nil store.parse_day_number("-1")
      assert_nil store.parse_day_number("abc")
      assert_nil store.parse_day_number("1.5")
    end

    test "store mutators raise error for invalid day number" do
      store = Store.new

      assert_raises(ArgumentError) { store.set_current_day!(0) }
      assert_raises(ArgumentError) { store.upsert_event(event_type: "execution", day_number: 0, player_id: nil, gj: false) }
      assert_raises(ArgumentError) do
        store.upsert_judge_result(
          day_number: 0,
          judge_type: "seer",
          role_setting_id: nil,
          actor_player_id: 1,
          target_player_id: 2,
          result: nil
        )
      end
    end
  end
end
