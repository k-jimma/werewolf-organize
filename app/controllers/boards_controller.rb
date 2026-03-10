class BoardsController < ApplicationController
  def show
    @game = current_game
    @players = @game.players.sort_by(&:position)
    @global_note = @game.notes.find { |note| note.kind == "global" }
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
    day_number = current_store.parse_day_number(params[:day_number])
    if day_number.nil?
      return render_validation_error(field: "日数", reason: "1以上の整数を指定してください")
    end

    current_store.set_current_day!(day_number)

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
    store = current_store
    game = current_game
    store.update_rules!(rule_params)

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
    store = current_store
    store.reset_board!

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
    {
      allow_consecutive_guard: ActiveModel::Type::Boolean.new.cast(params[:allow_consecutive_guard]),
      allow_no_bite: ActiveModel::Type::Boolean.new.cast(params[:allow_no_bite]),
      allow_self_bite: ActiveModel::Type::Boolean.new.cast(params[:allow_self_bite])
    }
  end
end
