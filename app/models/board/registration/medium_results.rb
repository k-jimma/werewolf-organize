module Board
  module Registration
    class MediumResults
      def self.sync_for_execution(game, execution_event)
        new(game).sync_for_execution(execution_event)
      end

      def self.sync_for_medium_claim(game, claim)
        new(game).sync_for_medium_claim(claim)
      end

      def initialize(game)
        @game = game
      end

      def sync_for_execution(execution_event)
        return unless execution_event.execution?

        next_day = game.days.find_or_create_by!(number: execution_event.day.number + 1)
        game.claims.where(role_type: :medium).find_each do |claim|
          result = game.judge_results.find_or_initialize_by(
            day: next_day,
            judge_type: :medium,
            actor_player_id: claim.player_id,
            role_setting_id: claim.role_setting_id
          )
          result.target_player_id = execution_event.player_id
          result.result = nil
          result.result_text = nil
          result.save!
        end
      end

      def sync_for_medium_claim(claim)
        return unless claim.medium?

        game.events.execution.includes(:day).find_each do |execution|
          next_day = game.days.find_or_create_by!(number: execution.day.number + 1)
          result = game.judge_results.find_or_initialize_by(
            day: next_day,
            judge_type: :medium,
            actor_player_id: claim.player_id,
            role_setting_id: claim.role_setting_id
          )
          result.target_player_id = execution.player_id
          result.result = nil
          result.result_text = nil
          result.save!
        end
      end

      private

      attr_reader :game
    end
  end
end
