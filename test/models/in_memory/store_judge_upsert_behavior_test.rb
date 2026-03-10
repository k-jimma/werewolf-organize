require "test_helper"

module InMemory
  class StoreJudgeUpsertBehaviorTest < ActiveSupport::TestCase
    test "upsert_judge_result with NO_CHANGE keeps existing result while updating target" do
      store = Store.new
      actor = store.add_player(name: "Seer", number: 1, position: 1)
      target_a = store.add_player(name: "TargetA", number: 2, position: 2)
      target_b = store.add_player(name: "TargetB", number: 3, position: 3)

      first = store.upsert_judge_result(
        day_number: 2,
        judge_type: "seer",
        role_setting_id: nil,
        actor_player_id: actor.id,
        target_player_id: target_a.id,
        result: "white"
      )

      second = store.upsert_judge_result(
        day_number: 2,
        judge_type: "seer",
        role_setting_id: nil,
        actor_player_id: actor.id,
        target_player_id: target_b.id,
        result: Store::NO_CHANGE,
        result_text: Store::NO_CHANGE
      )

      assert_equal first.id, second.id
      assert_equal 1, store.judge_results.size
      assert_equal target_b.id, second.target_player_id
      assert_equal "white", second.result
      assert second.result_text.equal?(Store::NO_CHANGE)
    end
  end
end
