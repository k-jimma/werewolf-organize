module Board
  module View
    class Streamer
      BUILTIN_ROLE_LABELS = {
        "seer" => "占い師",
        "medium" => "霊能者",
        "hunter" => "騎士"
      }.freeze
      DISPLAYED_ROLE_TYPES = %w[seer medium hunter].freeze
      DAY_COLUMNS = (1..10).to_a.freeze

      def self.build(game, layout_override: nil)
        new(game, layout_override: layout_override).build
      end

      def initialize(game, layout_override: nil)
        @game = game
        @layout_override = layout_override
      end

      def build
        {
          current_day: resolved_current_day,
          my_role: build_my_role,
          layout: StreamerLayout.build(resolved_layout),
          claim_role_sections: build_claim_role_sections,
          event_timeline: build_event_timeline
        }
      end

      private

      attr_reader :game, :layout_override

      def resolved_layout
        return game.stream_layout unless layout_override

        game.stream_layout.to_h.merge(layout_override.to_h)
      end

      def build_my_role
        role_definition = game.role_definitions.find { |role| role.id == game.my_role_definition_id }
        return { role_definition_id: nil, role_name: "未設定" } unless role_definition

        {
          role_definition_id: role_definition.id,
          role_name: role_definition.name
        }
      end

      def resolved_current_day
        completed_days = events_by_day.each_with_object([]) do |(day_number, events), days|
          next unless execution_event_for(events)
          next unless bite_event_for(events)

          days << day_number
        end

        return 1 if completed_days.empty?

        completed_days.max + 1
      end

      def build_claim_role_sections
        judge_results_by_day_and_actor = game.judge_results.each_with_object({}) do |result, grouped|
          day_number = result.day&.number
          next unless day_number.present?
          next if day_number > DAY_COLUMNS.max

          grouped[[ day_number, result.actor_player_id ]] = result
        end

        DISPLAYED_ROLE_TYPES.map do |role_type|
          {
            role_type: role_type,
            role_label: BUILTIN_ROLE_LABELS.fetch(role_type),
            day_columns: DAY_COLUMNS,
            rows: claim_rows_for(role_type, judge_results_by_day_and_actor)
          }
        end
      end

      def claim_rows_for(role_type, judge_results_by_day_and_actor)
        claims_for(role_type).map do |claim|
          death_event = earliest_death_event_by_player_id[claim.player_id]

          {
            player_id: claim.player_id,
            player_name: labeled_player(claim.player),
            day_cells: DAY_COLUMNS.map do |day_number|
              result = judge_results_by_day_and_actor[[ day_number, claim.player_id ]]
              target_player_name = target_player_name_for(claim.role_type, result)
              death_status_label = death_status_for_day(death_event, day_number)

              {
                day: day_number,
                target_player_name: target_player_name,
                result_label: result_label_for(result),
                death_status_label: death_status_label,
                visible: target_player_name.present? || death_status_label.present?
              }
            end
          }
        end
      end

      def claims_for(role_type)
        game.claims
            .select { |claim| claim.role_type == role_type }
            .sort_by { |claim| [ claim.player.position, claim.created_at ] }
      end

      def build_event_timeline
        days = DAY_COLUMNS.map do |day_number|
          events = events_by_day.fetch(day_number, [])
          execution_event = execution_event_for(events)
          bite_event = bite_event_for(events)

          {
            day: day_number,
            execution_label: execution_event ? labeled_player(execution_event.player) : "なし",
            bite_label: bite_label_for(bite_event)
          }
        end

        {
          day_columns: DAY_COLUMNS,
          days: days
        }
      end

      def events_by_day
        @events_by_day ||= game.events
                              .filter_map { |event| [ event.day&.number, event ] if event.day&.number.present? }
                              .group_by(&:first)
                              .transform_values { |pairs| pairs.map(&:last) }
      end

      def execution_event_for(events)
        events.select(&:execution?).max_by(&:created_at)
      end

      def bite_event_for(events)
        events.select(&:bite?).max_by(&:created_at)
      end

      def bite_label_for(event)
        return "なし" unless event
        return "GJ" if event.gj?

        labeled_player(event.player)
      end

      def earliest_death_event_by_player_id
        @earliest_death_event_by_player_id ||= game.events
                                                .select { |event| (event.execution? || event.bite?) && !event.gj? }
                                                .group_by(&:player_id)
                                                .transform_values do |events|
                                                  events.min_by { |event| [ event.day.number, event.created_at ] }
                                                end
      end

      def death_status_for_day(death_event, day_number)
        return nil unless death_event
        return nil unless day_number == death_event.day.number + 1

        death_event.execution? ? "吊り" : "噛み"
      end

      def result_label_for(result)
        return "結果なし" unless result
        return result.result_text if result.result_text.is_a?(String) && result.result_text.present?
        return "白" if result.white?
        return "黒" if result.black?
        return "GJ" if result.gj?

        "結果なし"
      end

      def target_player_name_for(role_type, result)
        return nil unless result
        return nil if role_type == "medium" && !result_present_for_view?(result)

        labeled_player(result.target_player)
      end

      def result_present_for_view?(result)
        return true if result.result_text.is_a?(String) && result.result_text.present?
        return true if result.white? || result.black? || result.gj?

        false
      end

      def labeled_player(player)
        return nil unless player

        "#{player.number}. #{player.name}"
      end
    end
  end
end
