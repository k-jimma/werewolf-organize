require "test_helper"

class BoardViewLayoutsControllerTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "show returns success" do
    get "/board/view/layout"

    assert_response :success
    assert_includes response.body, "配信用レイアウト編集"
    assert_includes response.body, "プレビュー"
    assert_includes response.body, "キャンバスサイズ"
    assert_includes response.body, "横幅"
    assert_includes response.body, "高さ"
    assert_includes response.body, "役職カード間余白"
    assert_includes response.body, "メイン最大幅"
    assert_not_includes response.body, "COカード列数"
    assert_not_includes response.body, "block_order[]"
  end

  test "update stores selected layout value" do
    get "/board/view/layout"
    store = current_store

    patch "/board/view/layout", params: { canvas_width: "1666", canvas_height: "444" }

    assert_redirected_to "/board/view/layout"
    assert_equal 1666, store.current_stream_layout["canvas_width"]
    assert_equal 444, store.current_stream_layout["canvas_height"]
  end

  test "update on turbo request re-renders page and flash from server state" do
    get "/board/view/layout"
    store = current_store

    patch "/board/view/layout", params: { canvas_width: "1666", canvas_height: "444" }, headers: TURBO_HEADERS

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "レイアウト設定を保存しました。"
    assert_includes response.body, "value=\"1666\""
    assert_includes response.body, "value=\"444\""
    assert_equal 1666, store.current_stream_layout["canvas_width"]
    assert_equal 444, store.current_stream_layout["canvas_height"]
  end

  test "update stores multiple layout values" do
    get "/board/view/layout"
    store = current_store

    patch "/board/view/layout", params: {
      show_current_day: "false",
      show_my_role: "false",
      canvas_width: "1500",
      canvas_height: "512",
      card_gap: "lg",
      day_section_gap: "sm",
      card_padding: "lg",
      card_radius: "sm",
      card_min_height: "lg",
      header_align: "stack",
      title_font_size: "xl",
      meta_font_size: "sm",
      result_font_size: "xl",
      main_max_width: "full"
    }

    assert_redirected_to "/board/view/layout"
    assert_equal false, store.current_stream_layout["show_current_day"]
    assert_equal false, store.current_stream_layout["show_my_role"]
    assert_equal 1500, store.current_stream_layout["canvas_width"]
    assert_equal 512, store.current_stream_layout["canvas_height"]
    assert_equal "lg", store.current_stream_layout["card_gap"]
    assert_equal "sm", store.current_stream_layout["day_section_gap"]
    assert_equal "full", store.current_stream_layout["main_max_width"]
  end

  test "update returns validation error for invalid input on turbo request" do
    get "/board/view/layout"

    patch "/board/view/layout", params: { canvas_height: "9999" }, headers: TURBO_HEADERS

    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "レイアウト設定が不正です"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
