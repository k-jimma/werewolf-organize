require "test_helper"

class BoardViewLayoutsControllerTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "show returns success" do
    get "/board/view/layout"

    assert_response :success
    assert_includes response.body, "配信用レイアウト編集"
  end

  test "update stores selected layout value" do
    get "/board/view/layout"
    store = current_store

    patch "/board/view/layout", params: { claim_card_columns: "3" }

    assert_redirected_to "/board/view/layout"
    assert_equal 3, store.current_stream_layout["claim_card_columns"]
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
