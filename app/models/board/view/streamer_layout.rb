module Board
  module View
    class StreamerLayout
      ROOT_CLASS = "stream-view".freeze
      SPACE_SCALE = {
        "sm" => "0.75rem",
        "md" => "1rem",
        "lg" => "1.5rem"
      }.freeze
      RADIUS_SCALE = {
        "sm" => "0.5rem",
        "md" => "1rem",
        "lg" => "1.5rem"
      }.freeze
      HEIGHT_SCALE = {
        "xs" => "2.1rem",
        "sm" => "8rem",
        "md" => "10rem",
        "lg" => "12rem"
      }.freeze
      FONT_SCALE = {
        "sm" => "0.875rem",
        "md" => "1rem",
        "lg" => "1.25rem",
        "xl" => "1.5rem"
      }.freeze
      PANEL_WIDTH_SCALE = {
        "sm" => "16rem",
        "md" => "20rem",
        "lg" => "24rem"
      }.freeze
      MAIN_WIDTH_SCALE = {
        "lg" => "64rem",
        "xl" => "80rem",
        "full" => "100%"
      }.freeze
      def self.build(layout)
        new(layout).build
      end

      def initialize(layout)
        @layout = layout
      end

      def build
        {
          values: normalized_values,
          root_classes: root_classes,
          css_variables: css_variables
        }
      end

      private

      attr_reader :layout

      def normalized_values
        @normalized_values ||= begin
          defaults = InMemory::Store.default_stream_layout
          values = stringify_keys(layout || {})

          defaults.each_with_object({}) do |(key, default_value), normalized|
            normalized[key] = normalize_value(key, values.fetch(key, default_value))
          end
        end
      end

      def root_classes
        values = normalized_values

        [
          ROOT_CLASS,
          "#{ROOT_CLASS}--events-#{values['event_panel_position']}",
          "#{ROOT_CLASS}--cols-#{values['claim_card_columns']}",
          "#{ROOT_CLASS}--header-#{values['header_align']}",
          ("#{ROOT_CLASS}--hide-current-day" unless values["show_current_day"]),
          ("#{ROOT_CLASS}--hide-my-role" unless values["show_my_role"])
        ].compact
      end

      def css_variables
        values = normalized_values

        {
          "--stream-canvas-width" => "#{values['canvas_width']}px",
          "--stream-canvas-height" => "#{values['canvas_height']}px",
          "--stream-card-gap" => SPACE_SCALE.fetch(values["card_gap"]),
          "--stream-day-section-gap" => SPACE_SCALE.fetch(values["day_section_gap"]),
          "--stream-card-padding" => SPACE_SCALE.fetch(values["card_padding"]),
          "--stream-card-radius" => RADIUS_SCALE.fetch(values["card_radius"]),
          "--stream-card-min-height" => HEIGHT_SCALE.fetch(values["card_min_height"]),
          "--stream-title-font-size" => FONT_SCALE.fetch(values["title_font_size"]),
          "--stream-meta-font-size" => FONT_SCALE.fetch(values["meta_font_size"]),
          "--stream-result-font-size" => FONT_SCALE.fetch(values["result_font_size"]),
          "--stream-event-panel-width" => PANEL_WIDTH_SCALE.fetch(values["event_panel_width"]),
          "--stream-main-max-width" => MAIN_WIDTH_SCALE.fetch(values["main_max_width"])
        }
      end

      def normalize_value(key, value)
        case key
        when "canvas_width"
          normalized = value.to_i
          normalized.between?(1, 1920) ? normalized : InMemory::Store.default_stream_layout[key]
        when "canvas_height"
          normalized = value.to_i
          normalized.between?(1, 1080) ? normalized : InMemory::Store.default_stream_layout[key]
        when "show_current_day", "show_my_role"
          allowed = InMemory::Store::ALLOWED_STREAM_LAYOUT_VALUES.fetch(key)
          allowed.include?(value) ? value : InMemory::Store.default_stream_layout[key]
        when "claim_card_columns"
          allowed = InMemory::Store::ALLOWED_STREAM_LAYOUT_VALUES.fetch(key)
          normalized = value.to_i
          allowed.include?(normalized) ? normalized : InMemory::Store.default_stream_layout[key]
        when "block_order"
          allowed = InMemory::Store::ALLOWED_STREAM_LAYOUT_VALUES.fetch(key)
          normalized = Array(value).map(&:to_s)
          valid_block_order?(normalized, allowed) ? normalized : InMemory::Store.default_stream_layout[key]
        else
          allowed = InMemory::Store::ALLOWED_STREAM_LAYOUT_VALUES.fetch(key)
          normalized = value.to_s
          allowed.include?(normalized) ? normalized : InMemory::Store.default_stream_layout[key]
        end
      end

      def valid_block_order?(value, allowed)
        value.size == allowed.size && value.uniq.size == value.size && value.sort == allowed.sort
      end

      def stringify_keys(hash)
        hash.to_h.transform_keys(&:to_s)
      end
    end
  end
end
