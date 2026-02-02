class BoardsController < ApplicationController
  def show
    @game = current_game
    @players = @game.players.order(:position)
    @global_note = @game.notes.find_by(kind: :global)
    @day_numbers = board_table_locals[:day_numbers]
    @events_by_day_type = board_table_locals[:events_by_day_type]
    @results_by_role_day_actor = board_table_locals[:results_by_role_day_actor]
    @claims_by_role = board_table_locals[:claims_by_role]
    @claims_by_role_setting = board_table_locals[:claims_by_role_setting]
    @role_settings = board_table_locals[:role_settings]
    @execution_by_day = board_table_locals[:execution_by_day]
    @death_by_player_and_day = board_table_locals[:death_by_player_and_day]
    @support = board_support_locals
    @role_registry = board_role_registry_locals
  end

  def update_day
    day_number = params[:day_number].to_i
    return redirect_to board_path if day_number < 1

    current_game.update!(current_day_number: day_number)
    current_game.days.find_or_create_by!(number: day_number)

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

  def update_rules
    game = current_game
    game.update!(rule_params)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals }),
          turbo_stream.update("board-role-controls", partial: "boards/role_controls", locals: { registry: board_role_registry_locals, game: game })
        ]
      end
      format.html { redirect_to board_path }
    end
  end

  def reset
    game = current_game
    game.events.delete_all
    game.claims.delete_all
    game.judge_results.delete_all
    game.notes.delete_all
    game.days.where.not(number: 1).delete_all
    game.update!(current_day_number: 1)
    game.days.find_or_create_by!(number: 1)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
          turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals }),
          turbo_stream.update("global-note", partial: "boards/global_note", locals: { note: nil })
        ]
      end
      format.html { redirect_to board_path }
    end
  end

  private

  def rule_params
    params.permit(:allow_consecutive_guard, :allow_no_bite, :allow_self_bite)
  end
end
