require "test_helper"

class BoardViewsControllerTest < ActionDispatch::IntegrationTest
  test "show returns success" do
    get view_board_path

    assert_response :success
    assert_includes response.body, "配信用ビュー"
  end
end
