class PlayersController < ApplicationController
  def create
    name = current_store.normalize_player_name(params[:name])
    unless current_store.valid_player_name?(name)
      return render_validation_error(field: "プレイヤー名", reason: "1〜30文字で禁止文字を含めず入力してください")
    end

    create_player(name)
    respond_to do |format|
      format.turbo_stream { render_players_update }
      format.html { redirect_to board_path }
    end
  end

  def bulk
    names = params[:names].to_s.lines.map { |line| current_store.normalize_player_name(line) }
                   .select { |name| current_store.valid_player_name?(name) }
    names.each { |name| create_player(name) }

    respond_to do |format|
      format.turbo_stream { render_players_update }
      format.html { redirect_to board_path }
    end
  end

  def reset
    current_store.clear_players!
    respond_to do |format|
      format.turbo_stream { render_players_update }
      format.html { redirect_to board_path }
    end
  end

  def destroy
    player = current_store.find_player(params[:id])
    current_store.destroy_player!(params[:id]) if player

    respond_to do |format|
      format.turbo_stream { render_players_update }
      format.html { redirect_to board_path }
    end
  end

  private

  def create_player(name)
    store = current_store
    players = current_game.players
    next_number = players.map(&:number).max.to_i + 1
    next_position = players.map(&:position).max.to_i + 1
    store.add_player(name: name, number: next_number, position: next_position)
  end

  def render_players_update
    players = current_game.players.sort_by(&:position)
    render turbo_stream: [
      turbo_stream.update("players-list", partial: "boards/players_list", locals: { players: players }),
      turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
      turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals }),
      turbo_stream.update("board-role-registry", partial: "boards/role_registry", locals: { registry: board_role_registry_locals }),
      turbo_stream.update("board-role-controls", partial: "boards/role_controls", locals: { registry: board_role_registry_locals, game: current_game })
    ]
  end
end
