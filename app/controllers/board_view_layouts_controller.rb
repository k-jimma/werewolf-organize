class BoardViewLayoutsController < ApplicationController
  def show
    @game = current_game
    @stream_layout = current_store.current_stream_layout
  end

  def update
    current_store.update_stream_layout!(layout_params)
    @game = current_game
    @stream_layout = current_store.current_stream_layout

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace("board-view-layout-page", partial: "board_view_layouts/page", locals: {
          game: @game,
          stream_layout: @stream_layout
        })
      end
      format.html { redirect_to "/board/view/layout" }
    end
  rescue ArgumentError
    render_validation_error(field: "レイアウト設定", reason: "選択肢から指定してください")
  end

  private

  def layout_params
    params.permit(:claim_card_columns).to_h
  end
end
