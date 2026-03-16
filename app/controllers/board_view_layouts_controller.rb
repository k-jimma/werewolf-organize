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
        flash.now[:notice] = "レイアウト設定を保存しました。"
        render turbo_stream: [
          turbo_stream.replace("board-view-layout-page", partial: "board_view_layouts/page", locals: {
            game: @game,
            stream_layout: @stream_layout,
            stream_view: @stream_view
          }),
          turbo_stream.update("flash-messages", partial: "shared/flash_messages")
        ]
      end
      format.html { redirect_to "/board/view/layout", notice: "レイアウト設定を保存しました。" }
    end
  rescue ArgumentError
    render_validation_error(field: "レイアウト設定", reason: "選択肢から指定してください")
  end

  private

  def layout_params
    permitted = params.permit(
      :show_current_day,
      :show_my_role,
      :canvas_width,
      :canvas_height,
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
    permitted["canvas_width"] = permitted["canvas_width"].to_i if permitted.key?("canvas_width")
    permitted["canvas_height"] = permitted["canvas_height"].to_i if permitted.key?("canvas_height")
    permitted
  end
end
