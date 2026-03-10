require "test_helper"

module Board
  module Registration
    class MediumResultsTest < ActiveSupport::TestCase
      test "sync_for_execution creates next-day medium result for each medium claim" do
        store = InMemory::Store.new
        medium = store.add_player(name: "Medium", number: 1, position: 1)
        executed = store.add_player(name: "Executed", number: 2, position: 2)
        store.upsert_claim(player_id: medium.id, role_type: "medium", role_setting_id: nil, day_number: 1, memo: nil)
        execution = store.upsert_event(event_type: "execution", day_number: 2, player_id: executed.id, gj: false)

        MediumResults.sync_for_execution(store.current_game, execution, store: store)

        result = store.judge_results.find do |row|
          row.judge_type == "medium" &&
            row.day&.number == 3 &&
            row.actor_player_id == medium.id &&
            row.target_player_id == executed.id
        end

        assert result.present?
        assert_nil result.result
        assert_nil result.result_text
      end

      test "sync_for_medium_claim backfills existing execution events" do
        store = InMemory::Store.new
        medium = store.add_player(name: "Medium", number: 1, position: 1)
        executed_a = store.add_player(name: "ExecutedA", number: 2, position: 2)
        executed_b = store.add_player(name: "ExecutedB", number: 3, position: 3)
        store.upsert_event(event_type: "execution", day_number: 1, player_id: executed_a.id, gj: false)
        store.upsert_event(event_type: "execution", day_number: 3, player_id: executed_b.id, gj: false)
        claim = store.upsert_claim(player_id: medium.id, role_type: "medium", role_setting_id: nil, day_number: 2, memo: nil)

        MediumResults.sync_for_medium_claim(store.current_game, claim, store: store)

        key_pairs = store.judge_results.select { |row| row.judge_type == "medium" && row.actor_player_id == medium.id }
                                       .map { |row| [ row.day&.number, row.target_player_id ] }
        assert_includes key_pairs, [ 2, executed_a.id ]
        assert_includes key_pairs, [ 4, executed_b.id ]
      end
    end
  end
end
