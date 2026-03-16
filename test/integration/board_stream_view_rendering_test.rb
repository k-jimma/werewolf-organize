require "test_helper"

class BoardStreamViewRenderingTest < ActionDispatch::IntegrationTest
  test "stream view renders day sections cards and events" do
    get root_path
    store = current_store
    seer = store.add_player(name: "Alice", number: 1, position: 1)
    target = store.add_player(name: "Bob", number: 2, position: 2)
    executed = store.add_player(name: "Carol", number: 3, position: 3)
    role = store.create_role_definition!(
      name: "占い師",
      alignment: "villager",
      judge_result: "white",
      slots: 1,
      counts_as_wolf: false
    )
    store.update_my_role!(role_definition_id: role.id)
    store.upsert_claim(player_id: seer.id, role_type: "seer", role_setting_id: nil, day_number: 1, memo: "初日CO")
    store.upsert_judge_result(
      day_number: 1,
      judge_type: "seer",
      role_setting_id: nil,
      actor_player_id: seer.id,
      target_player_id: target.id,
      result: "white"
    )
    store.upsert_event(event_type: "execution", day_number: 2, player_id: executed.id, gj: false)
    store.set_current_day!(2)

    get view_board_path

    assert_select ".stream-view__header"
    assert_select ".stream-view__day-section", minimum: 1
    assert_select ".stream-claim-card", minimum: 1
    assert_select ".stream-claim-card__player", text: "1. Alice"
    assert_select ".stream-claim-card__target", text: "対象: 2. Bob"
    assert_select ".stream-claim-card__result", text: "結果: 白"
    assert_select ".stream-view__events-panel", text: /3\. Carol/
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
