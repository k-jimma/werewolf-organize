require "test_helper"

module InMemory
  class StoreConcurrencyTest < ActiveSupport::TestCase
    test "concurrent add_player keeps unique ids and consistent count" do
      store = Store.new
      errors = Queue.new
      threads = []

      20.times do |i|
        threads << Thread.new do
          begin
            store.add_player(name: "P#{i}", number: i + 1, position: i + 1)
          rescue StandardError => e
            errors << e
          end
        end
      end

      threads.each(&:join)

      assert errors.empty?, "unexpected thread errors: #{errors.size}"
      assert_equal 20, store.players.size
      assert_equal store.players.size, store.players.map(&:id).uniq.size
    end

    test "concurrent upsert_event for same key leaves only one event row" do
      store = Store.new
      players = 5.times.map { |i| store.add_player(name: "P#{i}", number: i + 1, position: i + 1) }
      errors = Queue.new
      threads = []

      20.times do |i|
        threads << Thread.new do
          begin
            player = players[i % players.size]
            store.upsert_event(event_type: "execution", day_number: 2, player_id: player.id, gj: false)
          rescue StandardError => e
            errors << e
          end
        end
      end

      threads.each(&:join)

      assert errors.empty?, "unexpected thread errors: #{errors.size}"
      execution_events_for_day_2 = store.events.select { |event| event.event_type == "execution" && event.day&.number == 2 }
      assert_equal 1, execution_events_for_day_2.size
    end
  end
end
