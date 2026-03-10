require "test_helper"

class PlayersControllerTest < ActionDispatch::IntegrationTest
  test "create adds player for valid input" do
    get root_path
    store = current_store

    assert_difference -> { store.players.size }, 1 do
      post board_players_path, params: { name: "Alice" }
    end

    assert_redirected_to board_path
  end

  test "create rejects invalid input and shows validation error" do
    get root_path
    store = current_store

    assert_no_difference -> { store.players.size } do
      post board_players_path, params: { name: " \n " }
    end

    assert_redirected_to board_path
    follow_redirect!
    assert_includes response.body, "プレイヤー名が不正です"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
