class JudgeResultsController < ApplicationController
  def create
    store = current_store
    day_number = store.parse_day_number(params[:day_number])
    judge_type = params[:judge_type].to_s
    role_setting_id = store.parse_optional_entity_id(params[:role_setting_id])
    actor_player_id = store.parse_entity_id(params[:actor_player_id])
    target_player_id = store.parse_entity_id(params[:target_player_id])
    result = params.key?(:result) ? params[:result].presence : InMemory::Store::NO_CHANGE
    result_text = params.key?(:result_text) ? params[:result_text].presence : InMemory::Store::NO_CHANGE

    if day_number.nil?
      return render_validation_error(field: "日数", reason: "1以上の整数を指定してください")
    end
    if params[:role_setting_id].present? && role_setting_id.nil?
      return render_validation_error(field: "役職設定ID", reason: "数値を指定してください")
    end
    if actor_player_id.nil? || store.find_player(actor_player_id).nil?
      return render_validation_error(field: "判定者", reason: "存在するプレイヤーを指定してください")
    end
    if target_player_id.nil? || store.find_player(target_player_id).nil?
      return render_validation_error(field: "対象者", reason: "存在するプレイヤーを指定してください")
    end
    unless store.valid_judge_type?(judge_type)
      return render_validation_error(field: "判定種別", reason: "許可された種別を指定してください")
    end
    unless store.valid_role_setting_relation?(judge_type, role_setting_id)
      return render_validation_error(field: "判定種別/役職設定", reason: "組み合わせが不正です")
    end
    unless store.valid_judge_result?(judge_type, result)
      return render_validation_error(field: "判定結果", reason: "判定種別に対応した値を指定してください")
    end
    unless store.valid_judge_result_text?(judge_type, role_setting_id, result_text)
      return render_validation_error(field: "判定テキスト", reason: "選択可能な結果を指定してください")
    end

    judge_result = store.upsert_judge_result(
      day_number: day_number,
      judge_type: judge_type,
      role_setting_id: role_setting_id,
      actor_player_id: actor_player_id,
      target_player_id: target_player_id,
      result: result,
      result_text: result_text
    )

    if judge_result.target_player_id.present?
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
      render_validation_error(field: "対象者", reason: "対象プレイヤーを選択してください")
    end
  end
end
