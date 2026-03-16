require "test_helper"

module Board
  module View
    class StreamerTest < ActiveSupport::TestCase
      test "build returns current day my role daily claim cards and daily events" do
        store = InMemory::Store.new
        seer = store.add_player(name: "Alice", number: 1, position: 1)
        target = store.add_player(name: "Bob", number: 2, position: 2)
        executed = store.add_player(name: "Carol", number: 3, position: 3)
        role = store.create_role_definition!(
          name: "占い師",
          alignment: "villager",
          judge_result: "white",
          slots: 1,
          counts_as_wolf: false
        )
        store.update_my_role!(role_definition_id: role.id)
        store.upsert_claim(player_id: seer.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: "初日CO")
        store.upsert_judge_result(
          day_number: 1,
          judge_type: "seer",
          role_setting_id: nil,
          actor_player_id: seer.id,
          target_player_id: target.id,
          result: "white"
        )
        store.upsert_event(event_type: "execution", day_number: 2, player_id: executed.id, gj: false)
        store.set_current_day!(2)

        payload = Streamer.build(store.current_game)

        assert_equal 2, payload[:current_day]
        assert_equal role.id, payload[:my_role][:role_definition_id]
        assert_equal "占い師", payload[:my_role][:role_name]
        assert_equal 2, payload[:daily_claim_cards].size
        assert_equal 1, payload[:daily_claim_cards].first[:day]
        assert_equal "1. Alice", payload[:daily_claim_cards].first[:cards].first[:player_name]
        assert_equal "2. Bob", payload[:daily_claim_cards].first[:cards].first[:target_player_name]
        assert_equal "白", payload[:daily_claim_cards].first[:cards].first[:result_label]
        assert_equal [ "3. Carol" ], payload[:daily_events].find { |event| event[:day] == 2 }[:executions]
      end

      test "build fills missing target and result and marks dead status after death day" do
        store = InMemory::Store.new
        medium = store.add_player(name: "Mia", number: 1, position: 1)
        bitten = store.add_player(name: "Ben", number: 2, position: 2)

        store.upsert_claim(player_id: medium.id, role_type: "medium", role_setting_id: nil, day_number: 1, memo: nil)
        store.upsert_event(event_type: "bite", day_number: 1, player_id: medium.id, gj: false)
        store.set_current_day!(2)

        payload = Streamer.build(store.current_game)
        day_two_card = payload[:daily_claim_cards].find { |section| section[:day] == 2 }[:cards].first

        assert_equal "対象なし", day_two_card[:target_player_name]
        assert_equal "結果なし", day_two_card[:result_label]
        assert_equal "噛み済み", day_two_card[:dead_status]
        assert_equal [ "1. Mia" ], payload[:daily_events].find { |event| event[:day] == 1 }[:bites]
      end
    end
  end
end
