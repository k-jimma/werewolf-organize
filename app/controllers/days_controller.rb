class DaysController < ApplicationController
  def create
    game = current_game
    next_day = game.current_day_number + 1
    game.update!(current_day_number: next_day)
    game.days.find_or_create_by!(number: next_day)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
          turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals })
        ]
      end
      format.html { redirect_to board_path }
    end
  end
end
