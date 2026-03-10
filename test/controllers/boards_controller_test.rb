require "test_helper"

class BoardsControllerTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "update_day updates current day for valid input" do
    get root_path
    store = current_store

    patch day_board_path, params: { day_number: "3" }

    assert_redirected_to board_path
    assert_equal 3, store.current_game.current_day_number
  end

  test "update_day returns unprocessable entity for invalid input on turbo request" do
    get root_path

    patch day_board_path, params: { day_number: "0" }, headers: TURBO_HEADERS

    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "日数が不正です"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
