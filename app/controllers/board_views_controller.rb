class BoardViewsController < ApplicationController
  def show
    @stream_view = build_stream_view
  end

  def content
    @stream_view = build_stream_view

    render partial: "board_views/stream_view", locals: { stream_view: @stream_view }
  end

  private

  def build_stream_view
    Board::View::Streamer.build(current_game)
  end
end
