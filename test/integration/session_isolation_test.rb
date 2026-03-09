require "test_helper"

class SessionIsolationTest < ActionDispatch::IntegrationTest
  test "board state is isolated between sessions" do
    session_a = open_session
    session_b = open_session

    alice = "Alice-#{SecureRandom.hex(4)}"
    bob = "Bob-#{SecureRandom.hex(4)}"

    session_a.post board_players_path, params: { name: alice }
    session_a.follow_redirect!
    assert_includes session_a.response.body, alice

    session_b.get root_path
    assert_not_includes session_b.response.body, alice

    session_b.post board_players_path, params: { name: bob }
    session_b.follow_redirect!
    assert_includes session_b.response.body, bob
    assert_not_includes session_b.response.body, alice

    session_a.get root_path
    assert_includes session_a.response.body, alice
    assert_not_includes session_a.response.body, bob
  end
end
