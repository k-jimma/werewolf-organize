require "test_helper"

class NumericParsingValidationTest < ActionDispatch::IntegrationTest
  test "claim create ignores invalid role_setting_id format" do
    get root_path
    store = current_store
    player = store.add_player(name: "Alice", number: 1, position: 1)

    assert_no_difference -> { store.claims.size } do
      post board_claims_path, params: {
        player_id: player.id,
        role_type: "custom",
        role_setting_id: "abc"
      }
      follow_redirect!
    end
  end

  test "judge result create ignores invalid role_setting_id format" do
    get root_path
    store = current_store
    actor = store.add_player(name: "Actor", number: 1, position: 1)
    target = store.add_player(name: "Target", number: 2, position: 2)

    assert_no_difference -> { store.judge_results.size } do
      post board_judge_results_path, params: {
        day_number: "1",
        judge_type: "custom",
        role_setting_id: "abc",
        actor_player_id: actor.id,
        target_player_id: target.id,
        result_text: "A"
      }
      follow_redirect!
    end
  end

  test "role definition create ignores invalid slots format" do
    get root_path
    store = current_store

    assert_no_difference -> { store.role_definitions.size } do
      post board_role_definitions_path, params: {
        name: "村人",
        alignment: "villager",
        judge_result: "white",
        slots: "1.5"
      }
      follow_redirect!
    end
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
