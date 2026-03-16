require "test_helper"

module InMemory
  class StoreStreamViewGameStateTest < ActiveSupport::TestCase
    test "current_game exposes my_role_definition_id" do
      store = Store.new

      assert_respond_to store.current_game, :my_role_definition_id
      assert_nil store.current_game.my_role_definition_id
    end
  end
end
