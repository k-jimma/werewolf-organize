class JudgeResultsController < ApplicationController
  def create
    game = current_game
    day_number = params[:day_number].to_i
    day = game.days.find_or_create_by!(number: day_number)

    judge_result = game.judge_results.find_or_initialize_by(
      day: day,
      judge_type: params[:judge_type],
      role_setting_id: params[:role_setting_id].presence,
      actor_player_id: params[:actor_player_id]
    )

    if params[:target_player_id].present?
      judge_result.target_player_id = params[:target_player_id]
    end

    if params.key?(:result)
      judge_result.result = params[:result].presence
    end
    if params.key?(:result_text)
      judge_result.result_text = params[:result_text].presence
    end

    if judge_result.target_player_id.present? && judge_result.save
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
