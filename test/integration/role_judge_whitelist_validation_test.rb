require "test_helper"

class RoleJudgeWhitelistValidationTest < ActionDispatch::IntegrationTest
  test "claim create ignores non-whitelisted role_type" do
    get root_path
    store = current_store
    player = store.add_player(name: "Alice", number: 1, position: 1)

    assert_no_difference -> { store.claims.size } do
      post board_claims_path, params: { player_id: player.id, role_type: "villager" }
      follow_redirect!
    end
  end

  test "claim create ignores custom role without role_setting" do
    get root_path
    store = current_store
    player = store.add_player(name: "Alice", number: 1, position: 1)

    assert_no_difference -> { store.claims.size } do
      post board_claims_path, params: { player_id: player.id, role_type: "custom" }
      follow_redirect!
    end
  end

  test "judge result create ignores invalid judge_type" do
    get root_path
    store = current_store
    actor = store.add_player(name: "Actor", number: 1, position: 1)
    target = store.add_player(name: "Target", number: 2, position: 2)

    assert_no_difference -> { store.judge_results.size } do
      post board_judge_results_path, params: {
        day_number: "1",
        judge_type: "villager",
        actor_player_id: actor.id,
        target_player_id: target.id,
        result: "white"
      }
      follow_redirect!
    end
  end

  test "judge result create ignores invalid result for judge_type" do
    get root_path
    store = current_store
    actor = store.add_player(name: "Seer", number: 1, position: 1)
    target = store.add_player(name: "Target", number: 2, position: 2)

    assert_no_difference -> { store.judge_results.size } do
      post board_judge_results_path, params: {
        day_number: "1",
        judge_type: "seer",
        actor_player_id: actor.id,
        target_player_id: target.id,
        result: "gj"
      }
      follow_redirect!
    end
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
