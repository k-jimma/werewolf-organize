require "test_helper"

class ValidationErrorFeedbackTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "html write shows field specific validation message" do
    get root_path

    post board_players_path, params: { name: " \n " }

    assert_redirected_to board_path
    follow_redirect!
    assert_includes response.body, "プレイヤー名が不正です"
  end

  test "turbo write shows field specific validation message" do
    get root_path
    store = current_store
    player = store.add_player(name: "Alice", number: 1, position: 1)

    post board_claims_path, params: {
      player_id: player.id,
      role_type: "custom",
      role_setting_id: "abc"
    }, headers: TURBO_HEADERS

    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "役職設定IDが不正です"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
