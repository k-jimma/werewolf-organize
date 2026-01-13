class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :current_game

  private

  def current_user
    @current_user ||= User.first_or_create!(token: SecureRandom.hex(16))
  end

  def current_game
    @current_game ||= current_user.games.first_or_create!(title: "Board")
  end

  def board_table_locals
    game = current_game
    players = game.players.order(:position)
    max_day = [
      game.days.maximum(:number).to_i,
      game.events.joins(:day).maximum("days.number").to_i,
      game.judge_results.joins(:day).maximum("days.number").to_i,
      1
    ].max
    day_numbers = (0..max_day).to_a
    has_data_on_last_day = game.events.joins(:day).where(days: { number: max_day }).exists? ||
                           game.judge_results.joins(:day).where(days: { number: max_day }).exists?
    day_numbers << (max_day + 1) if has_data_on_last_day
    day_numbers = day_numbers.uniq.sort
    events = game.events.includes(:day, :player).order(:created_at)
    judge_results = game.judge_results.includes(:day, :actor_player, :target_player).order(:created_at)
    {
      game: game,
      players: players,
      day_numbers: day_numbers,
      events_by_day_type: events.group_by { |event| [event.day.number, event.event_type] },
      results_by_role_day_actor: judge_results.group_by { |result| [result.judge_type, result.day.number, result.actor_player_id] },
      claims_by_role: game.claims.includes(:player).order(:created_at).group_by(&:role_type),
      execution_by_day: events.select(&:execution?).index_by { |event| event.day.number },
      death_by_player_and_day: events.select { |event| event.execution? || event.bite? }
                                        .index_by { |event| [event.player_id, event.day.number] }
    }
  end
end
