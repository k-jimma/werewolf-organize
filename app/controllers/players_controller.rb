class PlayersController < ApplicationController
  def create
    name = params[:name].to_s.strip
    return redirect_to board_path if name.blank?

    create_player(name)
    respond_to do |format|
      format.turbo_stream { render_players_update }
      format.html { redirect_to board_path }
    end
  end

  def bulk
    names = params[:names].to_s.lines.map(&:strip).reject(&:blank?)
    names.each { |name| create_player(name) }

    respond_to do |format|
      format.turbo_stream { render_players_update }
      format.html { redirect_to board_path }
    end
  end

  def reset
    current_game.players.delete_all
    respond_to do |format|
      format.turbo_stream { render_players_update }
      format.html { redirect_to board_path }
    end
  end

  private

  def create_player(name)
    game = current_game
    next_number = game.players.maximum(:number).to_i + 1
    next_position = game.players.maximum(:position).to_i + 1

    game.players.create!(name: name, number: next_number, position: next_position)
  end

  def render_players_update
    players = current_game.players.order(:position)
    render turbo_stream: [
      turbo_stream.update("players-list", partial: "boards/players_list", locals: { players: players }),
      turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
      turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals }),
      turbo_stream.update("board-role-registry", partial: "boards/role_registry", locals: { registry: board_role_registry_locals }),
      turbo_stream.update("board-role-controls", partial: "boards/role_controls", locals: { registry: board_role_registry_locals, game: current_game })
    ]
  end
end
