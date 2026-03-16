class BoardViewsController < ApplicationController
  def show
    @stream_view = Board::View::Streamer.build(current_game)
  end
end
