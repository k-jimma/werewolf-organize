class ClaimsController < ApplicationController
  def create
    game = current_game
    player_id = params[:player_id]

    game.claims.where(player_id: player_id).delete_all
    claim = game.claims.create!(
      player_id: player_id,
      role_type: params[:role_type],
      role_setting_id: params[:role_setting_id].presence,
      day_number: params[:day_number].presence,
      memo: params[:memo].presence
    )

    if claim.medium?
      game.events.execution.includes(:day).find_each do |execution|
        next_day = game.days.find_or_create_by!(number: execution.day.number + 1)
        result = game.judge_results.find_or_initialize_by(
          day: next_day,
          judge_type: :medium,
          actor_player_id: claim.player_id,
          role_setting_id: claim.role_setting_id
        )
        result.target_player_id = execution.player_id
        result.result = nil
        result.result_text = nil
        result.save!
      end
    end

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
    claim = current_game.claims.find(params[:id])
    day_number = params[:day_number].presence
    claim.update!(day_number: day_number)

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
