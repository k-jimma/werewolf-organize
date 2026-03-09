require "test_helper"

class IdReferenceValidationTest < ActionDispatch::IntegrationTest
  test "event create ignores non existing player id" do
    get root_path
    store = current_store

    assert_no_difference -> { store.events.size } do
      post board_events_path, params: { event_type: "execution", day_number: "1", player_id: "999999" }
      follow_redirect!
    end
  end

  test "claim create ignores non existing player id" do
    get root_path
    store = current_store

    assert_no_difference -> { store.claims.size } do
      post board_claims_path, params: { player_id: "999999", role_type: "seer" }
      follow_redirect!
    end
  end

  test "judge result create ignores non existing actor id" do
    get root_path
    store = current_store
    target = store.add_player(name: "Target", number: 1, position: 1)

    assert_no_difference -> { store.judge_results.size } do
      post board_judge_results_path, params: {
        day_number: "1",
        judge_type: "seer",
        actor_player_id: "999999",
        target_player_id: target.id,
        result: "white"
      }
      follow_redirect!
    end
  end

  test "role_setting destroy ignores invalid id format" do
    get root_path
    store = current_store
    setting = store.create_role_setting!(name: "共有者", result_options: %w[A], is_group: false)

    assert_no_difference -> { store.role_settings.size } do
      delete board_role_setting_path("invalid-id")
      follow_redirect!
    end
    assert_includes store.role_settings.map(&:id), setting.id
  end

  test "role_definition destroy ignores non existing id" do
    get root_path
    store = current_store
    role = store.create_role_definition!(name: "村人", alignment: "villager", judge_result: "white", slots: 1, counts_as_wolf: false)

    assert_no_difference -> { store.role_definitions.size } do
      delete board_role_definition_path("999999")
      follow_redirect!
    end
    assert_includes store.role_definitions.map(&:id), role.id
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
