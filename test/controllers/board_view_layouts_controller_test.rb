require "test_helper"

class BoardViewLayoutsControllerTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "show returns success" do
    get "/board/view/layout"

    assert_response :success
    assert_includes response.body, "配信用レイアウト編集"
    assert_includes response.body, "プレビュー"
    assert_includes response.body, "COカード列数"
    assert_includes response.body, "block_order[]"
  end

  test "update stores selected layout value" do
    get "/board/view/layout"
    store = current_store

    patch "/board/view/layout", params: { claim_card_columns: "3" }

    assert_redirected_to "/board/view/layout"
    assert_equal 3, store.current_stream_layout["claim_card_columns"]
  end

  test "update on turbo request re-renders page and flash from server state" do
    get "/board/view/layout"
    store = current_store

    patch "/board/view/layout", params: { claim_card_columns: "3" }, headers: TURBO_HEADERS

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "レイアウト設定を保存しました。"
    assert_includes response.body, "<option value=\"3\" selected>3列</option>"
    assert_equal 3, store.current_stream_layout["claim_card_columns"]
  end

  test "update stores multiple layout values" do
    get "/board/view/layout"
    store = current_store

    patch "/board/view/layout", params: {
      show_current_day: "false",
      show_my_role: "false",
      event_panel_position: "bottom",
      claim_card_columns: "3",
      block_order: %w[claims header events],
      card_gap: "lg",
      day_section_gap: "sm",
      card_padding: "lg",
      card_radius: "sm",
      card_min_height: "lg",
      header_align: "stack",
      title_font_size: "xl",
      meta_font_size: "sm",
      result_font_size: "xl",
      event_panel_width: "lg",
      main_max_width: "full"
    }

    assert_redirected_to "/board/view/layout"
    assert_equal false, store.current_stream_layout["show_current_day"]
    assert_equal false, store.current_stream_layout["show_my_role"]
    assert_equal "bottom", store.current_stream_layout["event_panel_position"]
    assert_equal %w[claims header events], store.current_stream_layout["block_order"]
    assert_equal "full", store.current_stream_layout["main_max_width"]
  end

  test "update returns validation error for invalid input on turbo request" do
    get "/board/view/layout"

    patch "/board/view/layout", params: { claim_card_columns: "0" }, headers: TURBO_HEADERS

    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "レイアウト設定が不正です"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
