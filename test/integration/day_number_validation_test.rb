require "test_helper"

class DayNumberValidationTest < ActionDispatch::IntegrationTest
  test "update_day ignores invalid day number" do
    get root_path
    assert_response :success
    store = current_store
    assert_equal 1, store.current_game.current_day_number

    patch day_board_path, params: { day_number: "0" }
    follow_redirect!

    assert_equal 1, store.current_game.current_day_number
  end

  test "event create ignores invalid day number" do
    get root_path
    store = current_store
    store.add_player(name: "Alice", number: 1, position: 1)

    assert_no_difference -> { store.events.size } do
      post board_events_path, params: { event_type: "execution", day_number: "0", player_id: store.players.first.id }
      follow_redirect!
    end
  end

  test "judge result create ignores invalid day number" do
    get root_path
    store = current_store
    actor = store.add_player(name: "Seer", number: 1, position: 1)
    target = store.add_player(name: "Target", number: 2, position: 2)

    assert_no_difference -> { store.judge_results.size } do
      post board_judge_results_path, params: {
        day_number: "abc",
        judge_type: "seer",
        actor_player_id: actor.id,
        target_player_id: target.id,
        result: "white"
      }
      follow_redirect!
    end
  end

  test "claim update ignores invalid day number and keeps previous value" do
    get root_path
    store = current_store
    player = store.add_player(name: "Medium", number: 1, position: 1)
    claim = store.upsert_claim(player_id: player.id, role_type: "medium", role_setting_id: nil, day_number: 2, memo: nil)

    patch board_claim_path(claim), params: { day_number: "0" }
    follow_redirect!

    assert_equal 2, claim.day_number
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
