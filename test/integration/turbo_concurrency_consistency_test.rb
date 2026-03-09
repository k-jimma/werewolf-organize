require "test_helper"

class TurboConcurrencyConsistencyTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "rapid turbo event updates keep one execution event per day" do
    get root_path
    store = current_store
    player_a = store.add_player(name: "Alice", number: 1, position: 1)
    player_b = store.add_player(name: "Bob", number: 2, position: 2)

    post board_events_path, params: { event_type: "execution", day_number: "2", player_id: player_a.id }, headers: TURBO_HEADERS
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type

    post board_events_path, params: { event_type: "execution", day_number: "2", player_id: player_b.id }, headers: TURBO_HEADERS
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type

    execution_events = store.events.select { |event| event.execution? && event.day&.number == 2 }
    assert_equal 1, execution_events.size
  end

  test "rapid turbo claim updates keep one claim per player" do
    get root_path
    store = current_store
    player = store.add_player(name: "Alice", number: 1, position: 1)
    custom_setting = store.create_role_setting!(name: "共有者", result_options: %w[A], is_group: false)

    post board_claims_path, params: { player_id: player.id, role_type: "seer", day_number: "1" }, headers: TURBO_HEADERS
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type

    post board_claims_path, params: {
      player_id: player.id,
      role_type: "custom",
      role_setting_id: custom_setting.id,
      day_number: "2"
    }, headers: TURBO_HEADERS
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type

    assert_equal 1, store.claims.size
    assert_equal player.id, store.claims.first.player_id
  end

  test "rapid turbo judge updates keep one row per identity key" do
    get root_path
    store = current_store
    actor = store.add_player(name: "Seer", number: 1, position: 1)
    target_a = store.add_player(name: "TargetA", number: 2, position: 2)
    target_b = store.add_player(name: "TargetB", number: 3, position: 3)

    post board_judge_results_path, params: {
      day_number: "2",
      judge_type: "seer",
      actor_player_id: actor.id,
      target_player_id: target_a.id,
      result: "white"
    }, headers: TURBO_HEADERS
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type

    post board_judge_results_path, params: {
      day_number: "2",
      judge_type: "seer",
      actor_player_id: actor.id,
      target_player_id: target_b.id,
      result: "black"
    }, headers: TURBO_HEADERS
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type

    key_rows = store.judge_results.select do |row|
      row.day&.number == 2 && row.judge_type == "seer" && row.role_setting_id.nil? && row.actor_player_id == actor.id
    end
    assert_equal 1, key_rows.size
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
