class EventsController < ApplicationController
  def create
    store = current_store
    day_number = store.parse_day_number(params[:day_number])
    return redirect_to board_path if day_number.nil?

    event = store.upsert_event(
      event_type: params[:event_type],
      day_number: day_number,
      player_id: params[:gj].present? ? nil : params[:player_id].to_i,
      gj: params[:gj].present?
    )
    Board::Registration::MediumResults.sync_for_execution(current_game, event, store: store)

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
