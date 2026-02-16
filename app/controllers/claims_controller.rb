class ClaimsController < ApplicationController
  def create
    store = InMemory::Store.instance
    player_id = params[:player_id].to_i
    claim = store.upsert_claim(
      player_id: player_id,
      role_type: params[:role_type],
      role_setting_id: params[:role_setting_id].presence&.to_i,
      day_number: params[:day_number].presence&.to_i,
      memo: params[:memo].presence
    )

    Board::Registration::MediumResults.sync_for_medium_claim(current_game, claim)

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

  def update
    day_number = params[:day_number].presence&.to_i
    InMemory::Store.instance.update_claim_day!(id: params[:id], day_number: day_number)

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
