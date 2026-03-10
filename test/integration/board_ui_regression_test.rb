require "test_helper"

class BoardUiRegressionTest < ActionDispatch::IntegrationTest
  test "dead claimed player keeps dead marker on later days" do
    get root_path
    store = current_store
    medium = store.add_player(name: "Medium", number: 1, position: 1)
    player_a = store.add_player(name: "PlayerA", number: 2, position: 2)
    player_b = store.add_player(name: "PlayerB", number: 3, position: 3)
    store.upsert_claim(player_id: medium.id, role_type: "medium", role_setting_id: nil, day_number: 1, memo: nil)
    store.upsert_event(event_type: "execution", day_number: 2, player_id: medium.id, gj: false)
    store.upsert_event(event_type: "execution", day_number: 3, player_id: player_a.id, gj: false)
    store.upsert_event(event_type: "bite", day_number: 4, player_id: player_b.id, gj: false)

    get root_path

    assert_select ".board-table__dead", text: "吊り", count: 3
  end

  test "co day selector does not include day zero option" do
    get root_path
    store = current_store
    player = store.add_player(name: "Seer", number: 1, position: 1)
    store.upsert_claim(player_id: player.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)

    get root_path

    assert_select 'select[name="day_number"] option[value="0"]', count: 0
  end

  test "rule settings are rendered as buttons instead of radio inputs" do
    get root_path

    assert_select 'input[type="radio"][name="allow_consecutive_guard"]', count: 0
    assert_select 'input[type="radio"][name="allow_no_bite"]', count: 0
    assert_select 'input[type="radio"][name="allow_self_bite"]', count: 0
    assert_select "form[action='#{rules_board_path}'] button.board-rule-button", count: 6
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
