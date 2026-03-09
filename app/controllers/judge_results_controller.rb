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

    return redirect_to board_path if day_number.nil?
    return redirect_to board_path if params[:role_setting_id].present? && role_setting_id.nil?
    return redirect_to board_path if actor_player_id.nil? || store.find_player(actor_player_id).nil?
    return redirect_to board_path if target_player_id.nil? || store.find_player(target_player_id).nil?
    return redirect_to board_path unless store.valid_judge_type?(judge_type)
    return redirect_to board_path unless store.valid_role_setting_relation?(judge_type, role_setting_id)
    return redirect_to board_path unless store.valid_judge_result?(judge_type, result)
    return redirect_to board_path unless store.valid_judge_result_text?(judge_type, role_setting_id, result_text)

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
      redirect_to board_path
    end
  end
end
