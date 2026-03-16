require "test_helper"

module Board
  module View
    class StreamerLayoutTest < ActiveSupport::TestCase
      test "build returns default-completed values root classes and css variables" do
        payload = StreamerLayout.build({ "claim_card_columns" => 3, "event_panel_position" => "bottom", "canvas_width" => 1666, "canvas_height" => 444 })

        assert_equal 3, payload[:values]["claim_card_columns"]
        assert_equal "bottom", payload[:values]["event_panel_position"]
        assert_equal 1666, payload[:values]["canvas_width"]
        assert_equal 444, payload[:values]["canvas_height"]
        assert_includes payload[:root_classes], "stream-view"
        assert_includes payload[:root_classes], "stream-view--events-bottom"
        assert_includes payload[:root_classes], "stream-view--cols-3"
        assert_equal "1666px", payload[:css_variables]["--stream-canvas-width"]
        assert_equal "444px", payload[:css_variables]["--stream-canvas-height"]
        assert_equal "1rem", payload[:css_variables]["--stream-card-gap"]
        assert_equal "80rem", payload[:css_variables]["--stream-main-max-width"]
      end

      test "build rounds invalid values back to defaults" do
        payload = StreamerLayout.build(
          "canvas_width" => 0,
          "canvas_height" => 9999,
          "claim_card_columns" => "99",
          "event_panel_position" => "left",
          "show_current_day" => "weird",
          "block_order" => %w[header header events]
        )

        assert_equal InMemory::Store.default_stream_layout["canvas_width"], payload[:values]["canvas_width"]
        assert_equal InMemory::Store.default_stream_layout["canvas_height"], payload[:values]["canvas_height"]
        assert_equal InMemory::Store.default_stream_layout["claim_card_columns"], payload[:values]["claim_card_columns"]
        assert_equal InMemory::Store.default_stream_layout["event_panel_position"], payload[:values]["event_panel_position"]
        assert_equal InMemory::Store.default_stream_layout["show_current_day"], payload[:values]["show_current_day"]
        assert_equal InMemory::Store.default_stream_layout["block_order"], payload[:values]["block_order"]
      end

      test "build adds visibility classes when blocks are hidden" do
        payload = StreamerLayout.build("show_current_day" => false, "show_my_role" => false)

        assert_includes payload[:root_classes], "stream-view--hide-current-day"
        assert_includes payload[:root_classes], "stream-view--hide-my-role"
      end
    end
  end
end
