require "test_helper"

module Board
  module View
    class StreamerTest < ActiveSupport::TestCase
      test "build returns auto current day claim role sections and event timeline" do
        store = InMemory::Store.new
        seer = store.add_player(name: "Alice", number: 1, position: 1)
        target = store.add_player(name: "Bob", number: 2, position: 2)
        executed = store.add_player(name: "Carol", number: 3, position: 3)
        bitten = store.add_player(name: "Dave", number: 4, position: 4)
        role = store.create_role_definition!(
          name: "占い師",
          alignment: "villager",
          judge_result: "white",
          slots: 1,
          counts_as_wolf: false
        )

        store.update_my_role!(role_definition_id: role.id)
        store.upsert_claim(player_id: seer.id, role_type: "seer", role_setting_id: nil, day_number: nil, memo: "初日CO")
        store.upsert_judge_result(
          day_number: 1,
          judge_type: "seer",
          role_setting_id: nil,
          actor_player_id: seer.id,
          target_player_id: target.id,
          result: "white"
        )
        store.upsert_event(event_type: "execution", day_number: 2, player_id: executed.id, gj: false)
        store.upsert_event(event_type: "bite", day_number: 2, player_id: bitten.id, gj: false)

        payload = Streamer.build(store.current_game)

        assert_equal 3, payload[:current_day]
        assert_equal role.id, payload[:my_role][:role_definition_id]
        assert_equal "占い師", payload[:my_role][:role_name]
        assert_equal %w[seer medium hunter], payload[:claim_role_sections].map { |section| section[:role_type] }

        seer_section = payload[:claim_role_sections].find { |section| section[:role_type] == "seer" }
        seer_row = seer_section[:rows].first
        first_day_cell = seer_row[:day_cells].find { |cell| cell[:day] == 1 }
        second_day_cell = seer_row[:day_cells].find { |cell| cell[:day] == 2 }

        assert_equal "1. Alice", seer_row[:player_name]
        assert_equal "2. Bob", first_day_cell[:target_player_name]
        assert_equal "白", first_day_cell[:result_label]
        assert_equal false, second_day_cell[:visible]

        day_two = payload[:event_timeline][:days].find { |day| day[:day] == 2 }
        assert_equal "3. Carol", day_two[:execution_label]
        assert_equal "4. Dave", day_two[:bite_label]
      end

      test "build hides empty result cells and shows death only on next day" do
        store = InMemory::Store.new
        hunter = store.add_player(name: "Hana", number: 1, position: 1)
        target = store.add_player(name: "Ivy", number: 2, position: 2)

        store.upsert_claim(player_id: hunter.id, role_type: "hunter", role_setting_id: nil, day_number: 3, memo: nil)
        store.upsert_event(event_type: "execution", day_number: 3, player_id: hunter.id, gj: false)
        store.upsert_event(event_type: "bite", day_number: 3, player_id: nil, gj: true)
        store.upsert_event(event_type: "execution", day_number: 10, player_id: target.id, gj: false)
        store.upsert_event(event_type: "bite", day_number: 10, player_id: nil, gj: true)

        payload = Streamer.build(store.current_game)
        hunter_row = payload[:claim_role_sections].find { |section| section[:role_type] == "hunter" }[:rows].first
        day_two_cell = hunter_row[:day_cells].find { |cell| cell[:day] == 2 }
        day_four_cell = hunter_row[:day_cells].find { |cell| cell[:day] == 4 }
        day_five_cell = hunter_row[:day_cells].find { |cell| cell[:day] == 5 }
        day_ten = payload[:event_timeline][:days].find { |day| day[:day] == 10 }

        assert_equal 11, payload[:current_day]
        assert_equal false, day_two_cell[:visible]
        assert_nil day_four_cell[:target_player_name]
        assert_equal "吊り", day_four_cell[:death_status_label]
        assert_equal false, day_five_cell[:visible]
        assert_equal "GJ", day_ten[:bite_label]
        assert_equal 10, payload[:event_timeline][:days].size
      end

      test "build hides medium target until result is filled" do
        store = InMemory::Store.new
        medium = store.add_player(name: "Mia", number: 1, position: 1)
        executed = store.add_player(name: "Evan", number: 2, position: 2)

        store.upsert_claim(player_id: medium.id, role_type: "medium", role_setting_id: nil, day_number: 1, memo: nil)
        store.upsert_event(event_type: "execution", day_number: 1, player_id: executed.id, gj: false)
        Board::Registration::MediumResults.sync_for_execution(store.current_game, store.events.last, store: store)

        payload = Streamer.build(store.current_game)
        medium_row = payload[:claim_role_sections].find { |section| section[:role_type] == "medium" }[:rows].first
        day_two_cell = medium_row[:day_cells].find { |cell| cell[:day] == 2 }

        assert_equal false, day_two_cell[:visible]
        assert_nil day_two_cell[:target_player_name]
        assert_equal "結果なし", day_two_cell[:result_label]

        store.upsert_judge_result(
          day_number: 2,
          judge_type: "medium",
          role_setting_id: nil,
          actor_player_id: medium.id,
          target_player_id: executed.id,
          result: "white"
        )

        payload = Streamer.build(store.current_game)
        medium_row = payload[:claim_role_sections].find { |section| section[:role_type] == "medium" }[:rows].first
        day_two_cell = medium_row[:day_cells].find { |cell| cell[:day] == 2 }

        assert_equal true, day_two_cell[:visible]
        assert_equal "2. Evan", day_two_cell[:target_player_name]
        assert_equal "白", day_two_cell[:result_label]
      end
    end
  end
end
