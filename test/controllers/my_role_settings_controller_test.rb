require "test_helper"

class MyRoleSettingsControllerTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "update stores selected my role" do
    get root_path
    store = current_store
    role_definition = store.create_role_definition!(
      name: "占い師",
      alignment: "villager",
      judge_result: "white",
      slots: 1,
      counts_as_wolf: false
    )

    patch my_role_board_path, params: { role_definition_id: role_definition.id }

    assert_redirected_to board_path
    assert_equal role_definition.id, store.current_game.my_role_definition_id
  end

  test "update returns validation error for invalid input on turbo request" do
    get root_path

    patch my_role_board_path, params: { role_definition_id: "abc" }, headers: TURBO_HEADERS

    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "自分の役職が不正です"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
