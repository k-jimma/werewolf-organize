class BoardViewLayoutsController < ApplicationController
  def show
    @game = current_game
    @stream_layout = current_store.current_stream_layout
    @stream_view = Board::View::Streamer.build(@game)
  end

  def update
    current_store.update_stream_layout!(layout_params)
    @game = current_game
    @stream_layout = current_store.current_stream_layout
    @stream_view = Board::View::Streamer.build(@game)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace("board-view-layout-page", partial: "board_view_layouts/page", locals: {
          game: @game,
          stream_layout: @stream_layout,
          stream_view: @stream_view
        })
      end
      format.html { redirect_to "/board/view/layout" }
    end
  rescue ArgumentError
    render_validation_error(field: "レイアウト設定", reason: "選択肢から指定してください")
  end

  private

  def layout_params
    permitted = params.permit(
      :show_current_day,
      :show_my_role,
      :event_panel_position,
      :claim_card_columns,
      :card_gap,
      :day_section_gap,
      :card_padding,
      :card_radius,
      :card_min_height,
      :header_align,
      :title_font_size,
      :meta_font_size,
      :result_font_size,
      :event_panel_width,
      :main_max_width,
      block_order: []
    ).to_h
    permitted["show_current_day"] = permitted["show_current_day"] == "true" if permitted.key?("show_current_day")
    permitted["show_my_role"] = permitted["show_my_role"] == "true" if permitted.key?("show_my_role")
    permitted
  end
end
