require "test_helper"

class RapidPostReplayTest < ActionDispatch::IntegrationTest
  test "rapid player create posts keep consistent count and unique ids" do
    get root_path
    store = current_store

    10.times do |i|
      post board_players_path, params: { name: "P#{i}" }, headers: turbo_headers
      assert_response :success
    end

    assert_equal 10, store.players.size
    assert_equal store.players.size, store.players.map(&:id).uniq.size
  end

  test "rapid event posts keep one execution event per day" do
    get root_path
    store = current_store
    players = 4.times.map { |i| store.add_player(name: "E#{i}", number: i + 1, position: i + 1) }

    12.times do |i|
      post board_events_path, params: {
        event_type: "execution",
        day_number: "2",
        player_id: players[i % players.size].id
      }, headers: turbo_headers
      assert_response :success
    end

    execution_events = store.events.select { |event| event.execution? && event.day&.number == 2 }
    assert_equal 1, execution_events.size
  end

  test "rapid claim posts keep one claim per player" do
    get root_path
    store = current_store
    player = store.add_player(name: "Claimer", number: 1, position: 1)
    custom = store.create_role_setting!(name: "共有者", result_options: %w[A], is_group: false)

    payloads = [
      { player_id: player.id, role_type: "seer", day_number: "1" },
      { player_id: player.id, role_type: "medium", day_number: "2" },
      { player_id: player.id, role_type: "custom", role_setting_id: custom.id, day_number: "3" }
    ]

    15.times do |i|
      post board_claims_path, params: payloads[i % payloads.size], headers: turbo_headers
      assert_response :success
    end

    assert_equal 1, store.claims.size
    assert_equal player.id, store.claims.first.player_id
  end

  test "rapid judge result posts keep one row per identity key" do
    get root_path
    store = current_store
    actor = store.add_player(name: "Seer", number: 1, position: 1)
    targets = 4.times.map { |i| store.add_player(name: "T#{i}", number: i + 2, position: i + 2) }
    results = %w[white black]

    20.times do |i|
      post board_judge_results_path, params: {
        day_number: "2",
        judge_type: "seer",
        actor_player_id: actor.id,
        target_player_id: targets[i % targets.size].id,
        result: results[i % results.size]
      }, headers: turbo_headers
      assert_response :success
    end

    rows = store.judge_results.select do |row|
      row.day&.number == 2 && row.judge_type == "seer" && row.actor_player_id == actor.id && row.role_setting_id.nil?
    end
    assert_equal 1, rows.size
  end

  private

  def turbo_headers
    { "Accept" => "text/vnd.turbo-stream.html" }
  end

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
