module Board
  module Registration
    class RoleRegistry
      def self.build(game)
        new(game).build
      end

      def initialize(game)
        @game = game
      end

      def build
        roles = game.role_definitions.sort_by(&:created_at)

        {
          roles: roles
        }
      end

      private

      attr_reader :game
    end
  end
end
