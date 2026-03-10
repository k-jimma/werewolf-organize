module Board
  module Registration
    class Table
      def self.build(game)
        new(game).build
      end

      def initialize(game)
        @game = game
      end

      def build
        players = game.players.sort_by(&:position)
        events = game.events.sort_by(&:created_at)
        judge_results = game.judge_results.sort_by(&:created_at)
        max_day = [
          game.days.map(&:number).max.to_i,
          events.map { |event| event.day&.number }.compact.max.to_i,
          judge_results.map { |result| result.day&.number }.compact.max.to_i,
          1
        ].max
        day_numbers = (0..max_day).to_a
        has_data_on_last_day = events.any? { |event| event.day&.number == max_day } ||
                               judge_results.any? { |result| result.day&.number == max_day }
        day_numbers << (max_day + 1) if has_data_on_last_day
        day_numbers = day_numbers.uniq.sort
        claims = game.claims.sort_by(&:created_at)
        role_settings = game.role_settings.select { |setting| setting.role_type == "custom" }.sort_by(&:created_at)

        {
          game: game,
          players: players,
          day_numbers: day_numbers,
          events_by_day_type: events.group_by { |event| [ event.day&.number, event.event_type ] },
          results_by_role_day_actor: judge_results.group_by do |result|
            [ result.judge_type, result.role_setting_id, result.day&.number, result.actor_player_id ]
          end,
          claims_by_role: claims.group_by(&:role_type),
          claims_by_role_setting: claims.select { |claim| claim.role_type == "custom" }.group_by(&:role_setting_id),
          role_settings: role_settings,
          execution_by_day: events.select(&:execution?).index_by { |event| event.day.number },
          death_event_by_player: events.select { |event| (event.execution? || event.bite?) && !event.gj? }
                                       .group_by(&:player_id)
                                       .transform_values { |rows| rows.min_by { |row| row.day.number } }
        }
      end

      private

      attr_reader :game
    end
  end
end
