require "test_helper"

module InMemory
  class StoreAtomicWriteTest < ActiveSupport::TestCase
    test "reset_board! rolls back all changes when an error occurs mid-operation" do
      store = Store.new
      player = store.add_player(name: "Alice", number: 1, position: 1)
      store.upsert_event(event_type: "execution", day_number: 2, player_id: player.id, gj: false)
      store.upsert_claim(player_id: player.id, role_type: "seer", role_setting_id: nil, day_number: 2, memo: "x")
      store.set_current_day!(2)

      before = snapshot(store)
      original = store.method(:find_or_create_day)
      store.define_singleton_method(:find_or_create_day) do |number|
        raise "boom during reset" if number == 1

        original.call(number)
      end

      assert_raises(RuntimeError) { store.reset_board! }
      assert_equal before, snapshot(store)
    ensure
      store.singleton_class.send(:remove_method, :find_or_create_day) if store.singleton_class.method_defined?(:find_or_create_day)
    end

    test "clear_players! rolls back when associated cleanup fails" do
      store = Store.new
      player = store.add_player(name: "Alice", number: 1, position: 1)
      store.upsert_event(event_type: "execution", day_number: 2, player_id: player.id, gj: false)
      store.upsert_claim(player_id: player.id, role_type: "seer", role_setting_id: nil, day_number: 2, memo: "x")
      before = snapshot(store)

      store.singleton_class.class_eval do
        alias_method :__orig_claims_for_test, :claims
        define_method(:claims) { raise "boom during claims cleanup" }
      end

      assert_raises(RuntimeError) { store.clear_players! }
      restore_claims_reader(store)
      assert_equal before, snapshot(store)
    ensure
      restore_claims_reader(store)
    end

    private

    def snapshot(store)
      {
        next_ids: store.instance_variable_get(:@next_ids).dup,
        game_day: store.current_game.current_day_number,
        players: store.players.map { |p| [ p.id, p.name, p.number, p.position, p.role_definition_id ] },
        days: store.days.map { |d| [ d.id, d.number ] },
        events: store.events.map { |e| [ e.id, e.day_id, e.event_type, e.player_id, e.gj ] },
        claims: store.claims.map { |c| [ c.id, c.player_id, c.role_type, c.role_setting_id, c.day_number, c.memo ] },
        judge_results: store.judge_results.map { |j| [ j.id, j.day_id, j.judge_type, j.role_setting_id, j.actor_player_id, j.target_player_id, j.result, j.result_text ] },
        notes: store.notes.map { |n| [ n.id, n.kind, n.player_id, n.body ] },
        role_settings: store.role_settings.map { |r| [ r.id, r.name, r.is_group, r.result_options ] },
        role_definitions: store.role_definitions.map { |r| [ r.id, r.name, r.alignment, r.judge_result, r.slots, r.counts_as_wolf ] }
      }
    end

    def restore_claims_reader(store)
      return unless store.singleton_class.method_defined?(:__orig_claims_for_test)

      store.singleton_class.class_eval do
        remove_method :claims
        alias_method :claims, :__orig_claims_for_test
        remove_method :__orig_claims_for_test
      end
    end
  end
end
