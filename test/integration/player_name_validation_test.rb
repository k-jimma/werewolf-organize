require "test_helper"

class PlayerNameValidationTest < ActionDispatch::IntegrationTest
  test "create does not add player when name is invalid" do
    get root_path
    assert_response :success

    assert_no_difference -> { InMemory::SessionStore.instance.store_for(session[:board_session_key]).players.size } do
      post board_players_path, params: { name: " \n " }
      follow_redirect!
    end
  end

  test "bulk only adds valid names" do
    get root_path
    assert_response :success

    valid = "Alice"
    too_long = "a" * (InMemory::Store::MAX_PLAYER_NAME_LENGTH + 1)
    invalid_symbol = "<Bob>"
    payload = [ valid, too_long, invalid_symbol, "  " ].join("\n")

    assert_difference -> { InMemory::SessionStore.instance.store_for(session[:board_session_key]).players.size }, 1 do
      post bulk_board_players_path, params: { names: payload }
      follow_redirect!
    end

    body = response.body
    assert_includes body, valid
    assert_not_includes body, invalid_symbol
  end
end
