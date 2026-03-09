module Board
  module Registration
    class MediumResults
      def self.sync_for_execution(game, execution_event, store:)
        new(game, store: store).sync_for_execution(execution_event)
      end

      def self.sync_for_medium_claim(game, claim, store:)
        new(game, store: store).sync_for_medium_claim(claim)
      end

      def initialize(game, store:)
        @game = game
        @store = store
      end

      def sync_for_execution(execution_event)
        return unless execution_event.execution?

        next_day = store.find_or_create_day(execution_event.day.number + 1)
        game.claims.select(&:medium?).each do |claim|
          store.upsert_judge_result(
            day_number: next_day.number,
            judge_type: "medium",
            role_setting_id: claim.role_setting_id,
            actor_player_id: claim.player_id,
            target_player_id: execution_event.player_id,
            result: nil,
            result_text: nil
          )
        end
      end

      def sync_for_medium_claim(claim)
        return unless claim.medium?

        game.events.select(&:execution?).sort_by(&:created_at).each do |execution|
          next_day = store.find_or_create_day(execution.day.number + 1)
          store.upsert_judge_result(
            day_number: next_day.number,
            judge_type: "medium",
            role_setting_id: claim.role_setting_id,
            actor_player_id: claim.player_id,
            target_player_id: execution.player_id,
            result: nil,
            result_text: nil
          )
        end
      end

      private

      attr_reader :game, :store
    end
  end
end
