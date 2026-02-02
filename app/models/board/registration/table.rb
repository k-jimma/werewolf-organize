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

      private

      attr_reader :game
    end
  end
end
