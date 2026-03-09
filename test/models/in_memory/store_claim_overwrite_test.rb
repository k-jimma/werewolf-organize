require "test_helper"

module InMemory
  class StoreClaimOverwriteTest < ActiveSupport::TestCase
    test "upsert_claim keeps only one claim per player and replaces previous claim" do
      store = Store.new
      player = store.add_player(name: "Alice", number: 1, position: 1)
      role_setting = store.create_role_setting!(name: "共有者", result_options: %w[A B], is_group: false)

      first = store.upsert_claim(
        player_id: player.id,
        role_type: "seer",
        role_setting_id: nil,
        day_number: 1,
        memo: "first"
      )

      second = store.upsert_claim(
        player_id: player.id,
        role_type: "custom",
        role_setting_id: role_setting.id,
        day_number: 2,
        memo: "second"
      )

      assert_equal 1, store.claims.size
      assert_not_equal first.id, second.id
      assert_equal second.id, store.claims.first.id
      assert_equal "custom", store.claims.first.role_type
      assert_equal role_setting.id, store.claims.first.role_setting_id
      assert_equal 2, store.claims.first.day_number
      assert_equal "second", store.claims.first.memo
    end
  end
end
