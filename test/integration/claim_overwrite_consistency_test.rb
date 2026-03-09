require "test_helper"

class ClaimOverwriteConsistencyTest < ActionDispatch::IntegrationTest
  test "re-registering claim for same player replaces previous claim" do
    get root_path
    store = current_store
    player = store.add_player(name: "Alice", number: 1, position: 1)
    setting = store.create_role_setting!(name: "共有者", result_options: %w[A], is_group: false)

    post board_claims_path, params: { player_id: player.id, role_type: "seer", day_number: "1", memo: "first" }
    follow_redirect!

    assert_equal 1, store.claims.size
    assert_equal "seer", store.claims.first.role_type
    assert_equal 1, store.claims.first.day_number

    post board_claims_path, params: {
      player_id: player.id,
      role_type: "custom",
      role_setting_id: setting.id,
      day_number: "2",
      memo: "second"
    }
    follow_redirect!

    assert_equal 1, store.claims.size
    claim = store.claims.first
    assert_equal "custom", claim.role_type
    assert_equal setting.id, claim.role_setting_id
    assert_equal 2, claim.day_number
    assert_equal "second", claim.memo
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
