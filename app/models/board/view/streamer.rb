module Board
  module View
    class Streamer
      BUILTIN_ROLE_LABELS = {
        "seer" => "占い師",
        "medium" => "霊能者",
        "hunter" => "騎士"
      }.freeze

      def self.build(game, layout_override: nil)
        new(game, layout_override: layout_override).build
      end

      def initialize(game, layout_override: nil)
        @game = game
        @layout_override = layout_override
      end

      def build
        {
          current_day: game.current_day_number,
          my_role: build_my_role,
          layout: StreamerLayout.build(resolved_layout),
          daily_claim_cards: build_daily_claim_cards,
          daily_events: build_daily_events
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

      def build_daily_claim_cards
        claims = game.claims.sort_by { |claim| [ claim.player.position, claim.created_at ] }
        current_day = game.current_day_number
        death_event_by_player_id = earliest_death_event_by_player_id
        judge_results_by_day_actor = game.judge_results.group_by { |result| [ result.day&.number, result.actor_player_id ] }

        sections = Hash.new { |hash, key| hash[key] = [] }

        claims.each do |claim|
          next if claim.day_number.blank?

          (claim.day_number..current_day).each do |day_number|
            result = judge_results_by_day_actor[[ day_number, claim.player_id ]]&.last
            sections[day_number] << {
              player_id: claim.player_id,
              player_name: labeled_player(claim.player),
              claim_role_label: claim_role_label(claim),
              claim_day: claim.day_number,
              dead_status: dead_status_for(claim.player_id, day_number, death_event_by_player_id),
              target_player_name: labeled_player(result&.target_player) || "対象なし",
              result_label: result_label_for(result),
              note: claim.memo.presence
            }
          end
        end

        sections.keys.sort.map do |day|
          {
            day: day,
            cards: sections[day]
          }
        end
      end

      def build_daily_events
        grouped = game.events.group_by { |event| event.day&.number }

        grouped.keys.compact.sort.map do |day_number|
          events = grouped[day_number]
          {
            day: day_number,
            executions: events.select(&:execution?).filter_map { |event| labeled_player(event.player) },
            bites: events.select(&:bite?).map { |event| event.gj? ? "GJ" : labeled_player(event.player) }
          }
        end
      end

      def earliest_death_event_by_player_id
        game.events
            .select { |event| (event.execution? || event.bite?) && !event.gj? }
            .group_by(&:player_id)
            .transform_values { |events| events.min_by { |event| event.day.number } }
      end

      def dead_status_for(player_id, day_number, death_event_by_player_id)
        death_event = death_event_by_player_id[player_id]
        return nil unless death_event
        return nil unless day_number > death_event.day.number

        death_event.execution? ? "吊り済み" : "噛み済み"
      end

      def claim_role_label(claim)
        return claim.role_setting&.name.to_s if claim.role_type == "custom"

        BUILTIN_ROLE_LABELS.fetch(claim.role_type, claim.role_type.to_s)
      end

      def result_label_for(result)
        return "結果なし" unless result
        return result.result_text if result.result_text.is_a?(String) && result.result_text.present?
        return "白" if result.white?
        return "黒" if result.black?
        return "GJ" if result.gj?

        "結果なし"
      end

      def labeled_player(player)
        return nil unless player

        "#{player.number}. #{player.name}"
      end
    end
  end
end
