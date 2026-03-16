require "application_system_test_case"

class StreamLayoutPreviewTest < ApplicationSystemTestCase
  test "preview updates immediately when layout form changes" do
    visit root_path
    visit "/board/view/layout"

    select "3列", from: "COカード列数"
    select "非表示", from: "現在日"
    select "下段", from: "吊り/噛みパネル位置"

    assert_selector ".stream-view.stream-view--cols-3.stream-view--events-bottom.stream-view--hide-current-day"
  end
end
