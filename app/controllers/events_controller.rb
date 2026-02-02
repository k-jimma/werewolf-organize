class EventsController < ApplicationController
  def create
    game = current_game
    day_number = params[:day_number].to_i
    day = game.days.find_or_create_by!(number: day_number)

    game.events.where(day: day, event_type: params[:event_type]).delete_all
    event = game.events.new(
      day: day,
      player_id: params[:gj].present? ? nil : params[:player_id],
      event_type: params[:event_type],
      gj: params[:gj].present?
    )

    if event.save
      Board::Registration::MediumResults.sync_for_execution(game, event)

      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
            turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals })
          ]
        end
        format.html { redirect_to board_path }
      end
    else
      redirect_to board_path
    end
  end
end
