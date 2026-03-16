require "test_helper"

class MyRoleSelectionTest < ActionDispatch::IntegrationTest
  test "board table renders my role selector in top left cell" do
    get root_path
    store = current_store
    role_definition = store.create_role_definition!(
      name: "霊能者",
      alignment: "villager",
      judge_result: "white",
      slots: 1,
      counts_as_wolf: false
    )

    get board_path

    assert_select "table.board-table thead th:first-child select[name='role_definition_id']" do
      assert_select "option", text: "未設定"
      assert_select "option[value='#{role_definition.id}']", text: "霊能者"
    end
  end

  test "selected my role remains selected after update" do
    get root_path
    store = current_store
    role_definition = store.create_role_definition!(
      name: "狩人",
      alignment: "villager",
      judge_result: "white",
      slots: 1,
      counts_as_wolf: false
    )

    patch my_role_board_path, params: { role_definition_id: role_definition.id }
    follow_redirect!

    assert_includes response.body, "value=\"#{role_definition.id}\" selected"
  end

  test "selected my role is reflected on stream view" do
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
    get view_board_path

    assert_includes response.body, "あなたの役職"
    assert_includes response.body, "占い師"
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end
end
