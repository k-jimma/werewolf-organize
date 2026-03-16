require "test_helper"

class RoleDefinitionMyRoleSyncTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  test "creating role definition updates my role selector in board table" do
    get root_path

    post board_role_definitions_path, params: {
      name: "占い師",
      alignment: "villager",
      judge_result: "white",
      slots: "1"
    }, headers: TURBO_HEADERS

    assert_response :success
    assert_includes response.body, "board-table"
    assert_includes response.body, "role_definition_id"
    assert_includes response.body, "占い師"
  end

  test "board header exposes links to stream view and layout editor" do
    get board_path

    assert_select "a[href='#{view_board_path}'][target='_blank'][rel='noopener']", text: "配信用ビュー表示"
    assert_select "a[href='/board/view/layout']", text: "レイアウト編集"
  end

  test "layout editor exposes link to stream view in separate window" do
    get "/board/view/layout"

    assert_select "a[href='#{view_board_path}'][target='_blank'][rel='noopener']", text: "配信用ビューを別ウィンドウで開く"
  end
end
