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
      if event.execution?
        next_day = game.days.find_or_create_by!(number: day_number + 1)
        medium_claims = game.claims.where(role_type: :medium)
        medium_claims.find_each do |claim|
          result = game.judge_results.find_or_initialize_by(
            day: next_day,
            judge_type: :medium,
            actor_player_id: claim.player_id,
            role_setting_id: claim.role_setting_id
          )
          result.target_player_id = event.player_id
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
    else
      redirect_to board_path
    end
  end
end
