require "test_helper"

class BoardViewsControllerTest < ActionDispatch::IntegrationTest
  test "show returns success" do
    store = current_store_from_fresh_session
    seer = store.add_player(name: "Alice", number: 1, position: 1)
    target = store.add_player(name: "Bob", number: 2, position: 2)
    role = store.create_role_definition!(
      name: "占い師",
      alignment: "villager",
      judge_result: "white",
      slots: 1,
      counts_as_wolf: false
    )
    store.update_my_role!(role_definition_id: role.id)
    store.upsert_claim(player_id: seer.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)
    store.upsert_judge_result(
      day_number: 1,
      judge_type: "seer",
      role_setting_id: nil,
      actor_player_id: seer.id,
      target_player_id: target.id,
      result: "white"
    )

    get view_board_path

    assert_response :success
    assert_includes response.body, "stream-view-page"
    assert_includes response.body, "役職"
    assert_includes response.body, "占い師"
    assert_includes response.body, "CO欄"
    assert_includes response.body, "吊り/噛み状況"
    assert_includes response.body, "1. Alice"
    assert_includes response.body, "2. Bob"
    assert_includes response.body, "白"
    assert_includes response.body, "data-controller=\"stream-view-polling\""
    assert_includes response.body, view_content_board_path
  end

  test "content returns stream view partial" do
    store = current_store_from_fresh_session
    seer = store.add_player(name: "Alice", number: 1, position: 1)

    store.upsert_claim(player_id: seer.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: nil)

    get view_content_board_path

    assert_response :success
    assert_includes response.body, "stream-view"
    assert_includes response.body, "占い師"
    assert_includes response.body, "1. Alice"
  end

  private

  def current_store_from_fresh_session
    get root_path
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
