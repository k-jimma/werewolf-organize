module AutoSupport
  class Builder
    def self.build(game)
      new(game).build
    end

    def initialize(game)
      @game = game
    end

    def build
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

      seer_actor_ids = (co_groups[["seer", nil]] || []).map(&:player_id)
      medium_actor_ids = (co_groups[["medium", nil]] || []).map(&:player_id)
      hunter_actor_ids = (co_groups[["hunter", nil]] || []).map(&:player_id)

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

      wolf_count = game.role_definitions.where(counts_as_wolf: true).sum(:slots)
      if wolf_count.zero?
        role_counts = game.role_definitions.group(:alignment).sum(:slots)
        wolf_count = role_counts["wolf"].to_i
      end

      role_actor_ids = {
        seer: seer_actor_ids,
        medium: medium_actor_ids
      }

      role_results_by_actor = {}
      role_actor_ids.each do |role, actor_ids|
        results_by_actor = Hash.new { |hash, key| hash[key] = {} }
        next if actor_ids.empty?

        judge_results.each do |result|
          next unless result.judge_type == role.to_s
          next unless actor_ids.include?(result.actor_player_id)
          next unless result.target_player_id.present? && result.result.present?
          next unless result.white? || result.black?

          results_by_actor[result.actor_player_id][result.target_player_id] = result.result
        end

        role_results_by_actor[role] = results_by_actor
      end

      apply_true_results = lambda do |results_by_actor, actor_ids|
        return {} if actor_ids.empty?

        if actor_ids.size == 1
          actor_id = actor_ids.first
          return results_by_actor.fetch(actor_id, {}).dup
        end

        targets = actor_ids.map { |id| results_by_actor.fetch(id, {}).keys }.reduce(:&) || []
        true_results = {}
        targets.each do |target_id|
          result_values = actor_ids.map { |id| results_by_actor[id][target_id] }.uniq
          next unless result_values.size == 1

          true_results[target_id] = result_values.first
        end
        true_results
      end

      base_true_results_by_role = {}
      role_actor_ids.each do |role, actor_ids|
        base_true_results_by_role[role] = apply_true_results.call(role_results_by_actor.fetch(role, {}), actor_ids)
      end

      base_true_results_by_role.values.each do |true_results|
        true_results.each do |target_id, result|
          if result == "white"
            confirmed_white_ids << target_id
          elsif result == "black"
            confirmed_black_ids << target_id
          end
        end
      end

      confirmed_black_ids = confirmed_black_ids.uniq
      confirmed_white_ids = confirmed_white_ids.uniq - confirmed_black_ids

      augmented_results_by_actor = {}
      role_actor_ids.each do |role, actor_ids|
        augmented = {}
        actor_ids.each do |actor_id|
          view_results = (role_results_by_actor.dig(role, actor_id) || {}).dup
          view_black_ids = (confirmed_black_ids | view_results.select { |_, result| result == "black" }.keys)
          if wolf_count.positive? && view_black_ids.size >= wolf_count
            inferred_white_ids = players.map(&:id) - view_black_ids - [actor_id]
            inferred_white_ids.each { |player_id| view_results[player_id] = "white" }
          end
          augmented[actor_id] = view_results
        end
        augmented_results_by_actor[role] = augmented
      end

      confirmed_white_ids = []
      confirmed_black_ids = []
      role_actor_ids.each do |role, actor_ids|
        true_results = apply_true_results.call(augmented_results_by_actor.fetch(role, {}), actor_ids)
        true_results.each do |target_id, result|
          if result == "white"
            confirmed_white_ids << target_id
          elsif result == "black"
            confirmed_black_ids << target_id
          end
        end
      end

      if hunter_actor_ids.size == 1
        hunter_results = judge_results.select do |result|
          result.hunter? &&
            hunter_actor_ids.include?(result.actor_player_id) &&
            result.target_player_id.present? &&
            result.result.present?
        end
        gj_results = hunter_results.select(&:gj?)
        if gj_confirmable && (has_confirmed_gj || !has_bite_death)
          latest_by_target = gj_results.group_by(&:target_player_id).transform_values(&:last)
          confirmed_white_ids.concat(latest_by_target.keys)
          result_targets_any.concat(latest_by_target.keys)
        end
      end

      confirmed_black_ids = confirmed_black_ids.uniq
      confirmed_white_ids = confirmed_white_ids.uniq - confirmed_black_ids
      result_targets_any = (result_targets_any + confirmed_white_ids + confirmed_black_ids).uniq
      alive_players = players.reject { |player| dead_player_ids.include?(player.id) }

      seer_claims = game.claims.where(role_type: :seer).includes(:player).order(:created_at)
      seer_views = seer_claims.map do |claim|
        seer_results = judge_results.select do |result|
          result.seer? && result.actor_player_id == claim.player_id && result.target_player_id.present?
        end
        seer_latest = seer_results.select { |result| result.white? || result.black? }
                                  .group_by(&:target_player_id)
                                  .transform_values(&:last)
        seer_white_ids = seer_latest.values.select(&:white?).map(&:target_player_id).compact.uniq
        seer_black_ids = seer_latest.values.select(&:black?).map(&:target_player_id).compact.uniq

        view_black_ids = seer_black_ids - [claim.player_id]
        view_white_ids = seer_white_ids - [claim.player_id]
        view_gray_ids = players.map(&:id) - view_white_ids - view_black_ids - [claim.player_id]
        {
          seer: claim.player,
          whites: players.select { |player| view_white_ids.include?(player.id) }.sort_by(&:number),
          blacks: players.select { |player| view_black_ids.include?(player.id) }.sort_by(&:number),
          grays: players.select { |player| view_gray_ids.include?(player.id) }.sort_by(&:number)
        }
      end

      medium_claims = game.claims.where(role_type: :medium).includes(:player).order(:created_at)
      medium_views = medium_claims.map do |claim|
        medium_results = judge_results.select do |result|
          result.medium? && result.actor_player_id == claim.player_id && result.target_player_id.present?
        end
        medium_latest = medium_results.select { |result| result.white? || result.black? }
                                      .group_by(&:target_player_id)
                                      .transform_values(&:last)
        medium_white_ids = medium_latest.values.select(&:white?).map(&:target_player_id).compact.uniq
        medium_black_ids = medium_latest.values.select(&:black?).map(&:target_player_id).compact.uniq

        view_black_ids = medium_black_ids - [claim.player_id]
        view_white_ids = medium_white_ids - [claim.player_id]
        view_gray_ids = players.map(&:id) - view_white_ids - view_black_ids - [claim.player_id]
        {
          medium: claim.player,
          whites: players.select { |player| view_white_ids.include?(player.id) }.sort_by(&:number),
          blacks: players.select { |player| view_black_ids.include?(player.id) }.sort_by(&:number),
          grays: players.select { |player| view_gray_ids.include?(player.id) }.sort_by(&:number)
        }
      end

      co_actor_ids = claims.map(&:player_id).uniq
      confirmed_white = players.select { |player| confirmed_white_ids.include?(player.id) && !co_actor_ids.include?(player.id) }
      confirmed_black = players.select { |player| confirmed_black_ids.include?(player.id) && !co_actor_ids.include?(player.id) }
      grays = players.reject { |player| confirmed_white_ids.include?(player.id) || confirmed_black_ids.include?(player.id) || co_actor_ids.include?(player.id) }
      complete_grays = players.reject { |player| result_targets_any.include?(player.id) || co_actor_ids.include?(player.id) }
      remaining_ropes = [(alive_players.size - 1) / 2, 0].max

      {
        confirmed_white: confirmed_white,
        confirmed_black: confirmed_black,
        grays: grays,
        complete_grays: complete_grays,
        alive_players: alive_players,
        remaining_ropes: remaining_ropes,
        seer_views: seer_views,
        medium_views: medium_views
      }
    end

    private

    attr_reader :game
  end
end
