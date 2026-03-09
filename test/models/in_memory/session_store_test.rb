require "test_helper"

module InMemory
  class SessionStoreTest < ActiveSupport::TestCase
    test "returns different stores for different session keys" do
      session_store = SessionStore.new

      store_a = session_store.store_for("session-a")
      store_b = session_store.store_for("session-b")

      store_a.add_player(name: "Alice", number: 1, position: 1)

      assert_not_equal store_a.object_id, store_b.object_id
      assert_equal 1, store_a.players.size
      assert_equal 0, store_b.players.size
    end

    test "reuses the same store for the same session key" do
      session_store = SessionStore.new

      store_first = session_store.store_for("same-session")
      store_second = session_store.store_for("same-session")

      assert_equal store_first.object_id, store_second.object_id
    end

    test "evicts expired session stores" do
      now = Time.current
      session_store = SessionStore.new(ttl: 10.minutes, clock: -> { now })

      initial_store = session_store.store_for("expiring-session")
      now += 11.minutes
      renewed_store = session_store.store_for("expiring-session")

      assert_not_equal initial_store.object_id, renewed_store.object_id
    end
  end
end
