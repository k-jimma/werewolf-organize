class ClaimsController < ApplicationController
  def create
    store = current_store
    player_id = store.parse_entity_id(params[:player_id])
    day_number = normalize_optional_day_number(store, params[:day_number])
    role_type = params[:role_type].to_s
    role_setting_id = store.parse_optional_entity_id(params[:role_setting_id])

    if day_number == :invalid
      return render_validation_error(field: "日数", reason: "1以上の整数を指定してください")
    end
    if params[:role_setting_id].present? && role_setting_id.nil?
      return render_validation_error(field: "役職設定ID", reason: "数値を指定してください")
    end
    if player_id.nil? || store.find_player(player_id).nil?
      return render_validation_error(field: "プレイヤー", reason: "存在するプレイヤーを指定してください")
    end
    unless store.valid_role_type?(role_type)
      return render_validation_error(field: "CO役職", reason: "許可された役職を指定してください")
    end
    unless store.valid_role_setting_relation?(role_type, role_setting_id)
      return render_validation_error(field: "CO役職/役職設定", reason: "組み合わせが不正です")
    end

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
    claim_id = current_store.parse_entity_id(params[:id])
    if day_number == :invalid
      return render_validation_error(field: "日数", reason: "1以上の整数を指定してください")
    end
    if claim_id.nil? || current_store.find_claim(claim_id).nil?
      return render_validation_error(field: "CO対象", reason: "存在するCOを指定してください")
    end

    current_store.update_claim_day!(id: claim_id, day_number: day_number)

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
