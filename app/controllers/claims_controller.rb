class ClaimsController < ApplicationController
  def create
    store = current_store
    player_id = params[:player_id].to_i
    day_number = normalize_optional_day_number(store, params[:day_number])
    role_type = params[:role_type].to_s
    role_setting_id = params[:role_setting_id].presence&.to_i

    return redirect_to board_path if day_number == :invalid
    return redirect_to board_path unless store.valid_role_type?(role_type)
    return redirect_to board_path unless store.valid_role_setting_relation?(role_type, role_setting_id)

    claim = store.upsert_claim(
      player_id: player_id,
      role_type: role_type,
      role_setting_id: role_setting_id,
      day_number: day_number,
      memo: params[:memo].presence
    )

    Board::Registration::MediumResults.sync_for_medium_claim(current_game, claim, store: store)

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
    day_number = normalize_optional_day_number(current_store, params[:day_number])
    return redirect_to board_path if day_number == :invalid

    current_store.update_claim_day!(id: params[:id], day_number: day_number)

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

  def normalize_optional_day_number(store, raw_value)
    return nil if raw_value.blank?

    parsed = store.parse_day_number(raw_value)
    parsed.nil? ? :invalid : parsed
  end
end
