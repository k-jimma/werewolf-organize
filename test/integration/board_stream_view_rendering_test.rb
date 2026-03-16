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

  test "stream view shows death badge after death day" do
    get root_path
    store = current_store
    medium = store.add_player(name: "Mia", number: 1, position: 1)

    store.upsert_claim(player_id: medium.id, role_type: "medium", role_setting_id: nil, day_number: 1, memo: nil)
    store.upsert_event(event_type: "bite", day_number: 1, player_id: medium.id, gj: false)
    store.set_current_day!(2)

    get view_board_path

    assert_select ".stream-claim-card__badge", text: "噛み済み"
  end

  test "stream view applies layout classes from current layout settings" do
    get root_path
    store = current_store
    store.update_stream_layout!(
      "claim_card_columns" => 3,
      "event_panel_position" => "bottom",
      "show_current_day" => false,
      "show_my_role" => false,
      "header_align" => "stack"
    )

    get view_board_path

    assert_select ".stream-view.stream-view--cols-3.stream-view--events-bottom.stream-view--hide-current-day.stream-view--hide-my-role.stream-view--header-stack"
  end

  test "saved layout is reflected on stream view" do
    get root_path
    store = current_store

    patch "/board/view/layout", params: {
      claim_card_columns: "3",
      event_panel_position: "bottom",
      show_current_day: "false",
      show_my_role: "false",
      block_order: %w[header claims events],
      card_gap: "md",
      day_section_gap: "md",
      card_padding: "md",
      card_radius: "md",
      card_min_height: "md",
      header_align: "stack",
      title_font_size: "lg",
      meta_font_size: "md",
      result_font_size: "lg",
      event_panel_width: "md",
      main_max_width: "xl"
    }

    assert_equal 3, store.current_stream_layout["claim_card_columns"]

    get view_board_path

    assert_select ".stream-view.stream-view--cols-3.stream-view--events-bottom.stream-view--hide-current-day.stream-view--hide-my-role.stream-view--header-stack"
  end

  test "stream settings do not leak across sessions" do
    open_session do |first|
      first.get root_path
      first.patch "/board/view/layout", params: {
        claim_card_columns: "3",
        event_panel_position: "bottom",
        show_current_day: "false",
        show_my_role: "false",
        block_order: %w[header claims events],
        card_gap: "md",
        day_section_gap: "md",
        card_padding: "md",
        card_radius: "md",
        card_min_height: "md",
        header_align: "stack",
        title_font_size: "lg",
        meta_font_size: "md",
        result_font_size: "lg",
        event_panel_width: "md",
        main_max_width: "xl"
      }
      first.get view_board_path
      first.assert_select ".stream-view--cols-3"
      first.assert_select ".stream-view--hide-my-role"
    end

    open_session do |second|
      second.get root_path
      second.get view_board_path

      second.assert_select ".stream-view--cols-2"
      second.assert_select ".stream-view__meta-card--my-role", text: /未設定/
    end
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
