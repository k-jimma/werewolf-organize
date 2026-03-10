require "test_helper"

class DangerousActionConfirmationTest < ActionDispatch::IntegrationTest
  test "reset actions have confirmation prompts" do
    get root_path

    assert_includes response.body, "プレイヤー一覧をリセットします。よろしいですか？"
    assert_includes response.body, "盤面情報をリセットします。よろしいですか？"
  end

  test "player delete has confirmation prompt with player name" do
    get root_path
    store = current_store
    store.add_player(name: "Alice", number: 1, position: 1)

    get root_path
    assert_includes response.body, "「Alice」を削除します。よろしいですか？"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
