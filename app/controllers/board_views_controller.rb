class BoardViewsController < ApplicationController
  def show
    @game = current_game
  end
end
