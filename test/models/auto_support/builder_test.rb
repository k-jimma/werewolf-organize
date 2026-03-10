require "test_helper"

module AutoSupport
  class BuilderTest < ActiveSupport::TestCase
    test "matching black results from multiple seers produce confirmed black" do
      store = InMemory::Store.new
      seer_a = store.add_player(name: "SeerA", number: 1, position: 1)
      seer_b = store.add_player(name: "SeerB", number: 2, position: 2)
      target = store.add_player(name: "Target", number: 3, position: 3)
      other = store.add_player(name: "Other", number: 4, position: 4)

      store.upsert_claim(player_id: seer_a.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)
      store.upsert_claim(player_id: seer_b.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)

      store.upsert_judge_result(
        day_number: 1,
        judge_type: "seer",
        role_setting_id: nil,
        actor_player_id: seer_a.id,
        target_player_id: target.id,
        result: "black"
      )
      store.upsert_judge_result(
        day_number: 1,
        judge_type: "seer",
        role_setting_id: nil,
        actor_player_id: seer_b.id,
        target_player_id: target.id,
        result: "black"
      )

      support = Builder.build(store.current_game)

      assert_includes support[:confirmed_black].map(&:id), target.id
      assert_not_includes support[:confirmed_black].map(&:id), seer_a.id
      assert_not_includes support[:confirmed_black].map(&:id), seer_b.id
      assert_includes support[:grays].map(&:id), other.id
    end

    test "conflicting results from multiple seers do not produce confirmed color" do
      store = InMemory::Store.new
      seer_a = store.add_player(name: "SeerA", number: 1, position: 1)
      seer_b = store.add_player(name: "SeerB", number: 2, position: 2)
      target = store.add_player(name: "Target", number: 3, position: 3)

      store.upsert_claim(player_id: seer_a.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)
      store.upsert_claim(player_id: seer_b.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)

      store.upsert_judge_result(
        day_number: 1,
        judge_type: "seer",
        role_setting_id: nil,
        actor_player_id: seer_a.id,
        target_player_id: target.id,
        result: "white"
      )
      store.upsert_judge_result(
        day_number: 1,
        judge_type: "seer",
        role_setting_id: nil,
        actor_player_id: seer_b.id,
        target_player_id: target.id,
        result: "black"
      )

      support = Builder.build(store.current_game)

      assert_not_includes support[:confirmed_white].map(&:id), target.id
      assert_not_includes support[:confirmed_black].map(&:id), target.id
      assert_includes support[:grays].map(&:id), target.id
    end
  end
end
