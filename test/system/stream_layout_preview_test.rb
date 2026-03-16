require "application_system_test_case"

class StreamLayoutPreviewTest < ApplicationSystemTestCase
  test "preview updates immediately when layout form changes" do
    visit root_path
    visit "/board/view/layout"

    select "非表示", from: "現在日"
    select "大", from: "役職カード間余白"

    assert_selector ".stream-view.stream-view--hide-current-day"
  end
end
