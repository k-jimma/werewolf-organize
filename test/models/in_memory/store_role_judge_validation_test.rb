require "test_helper"

module InMemory
  class StoreRoleJudgeValidationTest < ActiveSupport::TestCase
    test "valid_role_type? and valid_judge_type? allow only whitelisted values" do
      store = Store.new

      %w[seer medium hunter custom].each do |value|
        assert store.valid_role_type?(value)
        assert store.valid_judge_type?(value)
      end

      assert_not store.valid_role_type?("villager")
      assert_not store.valid_judge_type?("villager")
    end

    test "custom role_setting relation requires existing role_setting" do
      store = Store.new
      setting = store.create_role_setting!(name: "共有者", result_options: %w[A B], is_group: false)

      assert store.valid_role_setting_relation?("custom", setting.id)
      assert_not store.valid_role_setting_relation?("custom", nil)
      assert_not store.valid_role_setting_relation?("seer", setting.id)
      assert store.valid_role_setting_relation?("seer", nil)
    end

    test "judge result values are validated by judge_type" do
      store = Store.new
      setting = store.create_role_setting!(name: "共有者", result_options: %w[A B], is_group: false)

      assert store.valid_judge_result?("seer", "white")
      assert_not store.valid_judge_result?("seer", "gj")
      assert store.valid_judge_result?("hunter", "gj")
      assert_not store.valid_judge_result?("hunter", "black")
      assert_not store.valid_judge_result?("custom", "white")
      assert store.valid_judge_result?("custom", nil)

      assert store.valid_judge_result_text?("custom", setting.id, "A")
      assert_not store.valid_judge_result_text?("custom", setting.id, "X")
      assert_not store.valid_judge_result_text?("seer", nil, "A")
    end

    test "upsert_claim raises when role_type is invalid" do
      store = Store.new
      player = store.add_player(name: "Alice", number: 1, position: 1)

      assert_raises(ArgumentError) do
        store.upsert_claim(player_id: player.id, role_type: "villager", role_setting_id: nil, day_number: 1, memo: nil)
      end
    end

    test "upsert_judge_result raises when judge_type or result is invalid" do
      store = Store.new
      actor = store.add_player(name: "Seer", number: 1, position: 1)
      target = store.add_player(name: "Target", number: 2, position: 2)

      assert_raises(ArgumentError) do
        store.upsert_judge_result(
          day_number: 1,
          judge_type: "villager",
          role_setting_id: nil,
          actor_player_id: actor.id,
          target_player_id: target.id,
          result: "white"
        )
      end

      assert_raises(ArgumentError) do
        store.upsert_judge_result(
          day_number: 1,
          judge_type: "seer",
          role_setting_id: nil,
          actor_player_id: actor.id,
          target_player_id: target.id,
          result: "gj"
        )
      end
    end
  end
end
