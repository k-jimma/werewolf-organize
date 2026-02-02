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
    judge_results = game.judge_results.includes(:day, :actor_player, :target_player, :role_setting).order(:created_at)
    {
      game: game,
      players: players,
      day_numbers: day_numbers,
      events_by_day_type: events.group_by { |event| [event.day.number, event.event_type] },
      results_by_role_day_actor: judge_results.group_by { |result| [result.judge_type, result.role_setting_id, result.day.number, result.actor_player_id] },
      claims_by_role: game.claims.includes(:player, :role_setting).order(:created_at).group_by(&:role_type),
      claims_by_role_setting: game.claims.includes(:player, :role_setting)
                                .where(role_type: :custom).order(:created_at).group_by(&:role_setting_id),
      role_settings: game.role_settings.where(role_type: "custom").order(:created_at),
      execution_by_day: events.select(&:execution?).index_by { |event| event.day.number },
      death_by_player_and_day: events.select { |event| (event.execution? || event.bite?) && !event.gj? }
                                        .index_by { |event| [event.player_id, event.day.number] }
    }
  end

  def board_support_locals
    game = current_game
    players = game.players.order(:position)
    events = game.events.includes(:day, :player).order(:created_at)
    dead_player_ids = events.select { |event| (event.execution? || event.bite?) && !event.gj? }.map(&:player_id).compact.uniq
    judge_results = game.judge_results.includes(:actor_player, :target_player).order(:created_at)

    claims = game.claims.includes(:player, :role_setting).order(:created_at)
    co_groups = claims.group_by { |claim| [claim.role_type, claim.role_setting_id] }
    confirmed_white_ids = []
    confirmed_black_ids = []

    gj_confirmable = !(game.allow_no_bite? || game.allow_self_bite?)
    has_bite_death = events.any? { |event| event.bite? && !event.gj? }
    has_confirmed_gj = events.any?(&:gj?)

    medium_co_group = co_groups[["medium", nil]] || []
    medium_actor_ids = medium_co_group.map(&:player_id)
    medium_co_count = medium_actor_ids.size
    executed_targets = events.select(&:execution?).map(&:player_id).compact.uniq
    confirmed_medium_results = {}

    if medium_co_count.positive?
      executed_targets.each do |target_id|
        medium_results = judge_results.select do |result|
          result.medium? &&
            medium_actor_ids.include?(result.actor_player_id) &&
            result.target_player_id == target_id &&
            result.result.present?
        end
        actor_latest = medium_results.group_by(&:actor_player_id).transform_values(&:last)
        if medium_co_count == 1
          result = actor_latest.values.first
          confirmed_medium_results[target_id] = result&.result if result
        else
          next unless actor_latest.size == medium_co_count

          result_values = actor_latest.values.map(&:result).uniq
          next unless result_values.size == 1

          confirmed_medium_results[target_id] = result_values.first
        end
      end
    end

    confirmed_medium_white_ids = confirmed_medium_results.select { |_, result| result == "white" }.keys
    confirmed_medium_black_ids = confirmed_medium_results.select { |_, result| result == "black" }.keys

    seer_co_group = co_groups[["seer", nil]] || []
    seer_actor_ids = seer_co_group.map(&:player_id)
    disproven_seer_ids = seer_actor_ids.select do |actor_id|
      seer_results = judge_results.select do |result|
        result.seer? &&
          result.actor_player_id == actor_id &&
          result.target_player_id.present? &&
          result.result.present?
      end
      seer_results.any? do |result|
        confirmed = confirmed_medium_results[result.target_player_id]
        next false if confirmed.nil?

        (confirmed == "white" && result.black?) || (confirmed == "black" && result.white?)
      end
    end
    candidate_seer_ids = seer_actor_ids - disproven_seer_ids

    result_targets_any = []
    seer_results_any = judge_results.select do |result|
      result.seer? && seer_actor_ids.include?(result.actor_player_id) &&
        result.target_player_id.present? && result.result.present?
    end
    medium_results_any = judge_results.select do |result|
      result.medium? && medium_actor_ids.include?(result.actor_player_id) &&
        result.target_player_id.present? && result.result.present?
    end
    result_targets_any.concat(seer_results_any.map(&:target_player_id))
    result_targets_any.concat(medium_results_any.map(&:target_player_id))

    [
      { judge_type: "seer", actor_ids: candidate_seer_ids },
      { judge_type: "medium", actor_ids: medium_actor_ids },
      { judge_type: "hunter", actor_ids: (co_groups[["hunter", nil]] || []).map(&:player_id) }
    ].each do |role|
      co_actor_ids = role[:actor_ids]
      co_count = co_actor_ids.size
      next if co_count.zero?

      role_results = judge_results.select do |result|
        result.judge_type == role[:judge_type] &&
          co_actor_ids.include?(result.actor_player_id) &&
          result.target_player_id.present? &&
          result.result.present?
      end

      if role[:judge_type] == "hunter"
        gj_results = role_results.select(&:gj?)
        if co_count == 1
          if gj_confirmable && (has_confirmed_gj || !has_bite_death)
            latest_by_target = gj_results.group_by(&:target_player_id).transform_values(&:last)
            confirmed_white_ids.concat(latest_by_target.keys)
            result_targets_any.concat(latest_by_target.keys)
          end
        end
        next
      end

      role_results = role_results.select { |result| result.white? || result.black? }

      if co_count == 1
        role_results.group_by(&:target_player_id).transform_values(&:last).each_value do |result|
          if result.white?
            confirmed_white_ids << result.target_player_id
          elsif result.black?
            confirmed_black_ids << result.target_player_id
          end
        end
      else
        role_results.group_by(&:target_player_id).each do |target_id, results|
          actor_latest = results.group_by(&:actor_player_id).transform_values(&:last)
          next unless actor_latest.size == co_count

          result_values = actor_latest.values.map(&:result).uniq
          next unless result_values.size == 1

          if result_values.first == "white"
            confirmed_white_ids << target_id
          elsif result_values.first == "black"
            confirmed_black_ids << target_id
          end
        end
      end
    end

    confirmed_black_ids = confirmed_black_ids.uniq
    confirmed_white_ids = confirmed_white_ids.uniq - confirmed_black_ids
    result_targets_any = (result_targets_any + confirmed_white_ids + confirmed_black_ids).uniq
    alive_players = players.reject { |player| dead_player_ids.include?(player.id) }

    wolf_count = game.role_definitions.where(counts_as_wolf: true).sum(:slots)
    if wolf_count.zero?
      role_counts = game.role_definitions.group(:alignment).sum(:slots)
      wolf_count = role_counts["wolf"].to_i
    end

    seer_claims = game.claims.where(role_type: :seer).includes(:player).order(:created_at)
    seer_view_whites_by_actor = {}
    seer_views = seer_claims.map do |claim|
      seer_results = judge_results.select do |result|
        result.seer? && result.actor_player_id == claim.player_id && result.target_player_id.present?
      end
      seer_latest = seer_results.select { |result| result.white? || result.black? }
                                .group_by(&:target_player_id)
                                .transform_values(&:last)
      seer_white_ids = seer_latest.values.select(&:white?).map(&:target_player_id).compact.uniq
      seer_black_ids = seer_latest.values.select(&:black?).map(&:target_player_id).compact.uniq

      view_black_ids = (confirmed_medium_black_ids + seer_black_ids).uniq
      view_white_ids = (confirmed_medium_white_ids + seer_white_ids).uniq

      if wolf_count.positive? && view_black_ids.size == wolf_count
        view_white_ids = (players.map(&:id) - view_black_ids).uniq
      end

      view_gray_ids = players.map(&:id) - view_white_ids - view_black_ids
      alive_ids = alive_players.map(&:id)
      seer_view_whites_by_actor[claim.player_id] = view_white_ids
      {
        seer: claim.player,
        whites: players.select { |player| view_white_ids.include?(player.id) && alive_ids.include?(player.id) },
        blacks: players.select { |player| view_black_ids.include?(player.id) && alive_ids.include?(player.id) },
        grays: players.select { |player| view_gray_ids.include?(player.id) && alive_ids.include?(player.id) }
      }
    end

    if candidate_seer_ids.any?
      consensus_white_ids = seer_view_whites_by_actor.values.reduce do |memo, white_ids|
        memo & white_ids
      end
      confirmed_white_ids.concat(consensus_white_ids) if consensus_white_ids.present?
    end

    confirmed_black_ids = confirmed_black_ids.uniq
    confirmed_white_ids = confirmed_white_ids.uniq - confirmed_black_ids
    result_targets_any = (result_targets_any + confirmed_white_ids + confirmed_black_ids).uniq

    confirmed_white = players.select { |player| confirmed_white_ids.include?(player.id) }
    confirmed_black = players.select { |player| confirmed_black_ids.include?(player.id) }
    grays = players.reject { |player| confirmed_white_ids.include?(player.id) || confirmed_black_ids.include?(player.id) }
    complete_grays = players.reject { |player| result_targets_any.include?(player.id) }
    remaining_ropes = [(alive_players.size - 1) / 2, 0].max

    {
      confirmed_white: confirmed_white,
      confirmed_black: confirmed_black,
      grays: grays,
      complete_grays: complete_grays,
      alive_players: alive_players,
      remaining_ropes: remaining_ropes,
      seer_views: seer_views
    }
  end

  def board_role_registry_locals
    game = current_game
    roles = game.role_definitions.order(:created_at)

    {
      roles: roles
    }
  end
end
