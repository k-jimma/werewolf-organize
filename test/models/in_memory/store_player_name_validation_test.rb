require "test_helper"

module InMemory
  class StorePlayerNameValidationTest < ActiveSupport::TestCase
    test "valid_player_name? returns true for a normal name" do
      store = Store.new

      assert store.valid_player_name?("Alice")
    end

    test "valid_player_name? returns false for blank names" do
      store = Store.new

      assert_not store.valid_player_name?("")
      assert_not store.valid_player_name?("   ")
    end

    test "valid_player_name? returns false for names longer than max length" do
      store = Store.new
      long_name = "a" * (Store::MAX_PLAYER_NAME_LENGTH + 1)

      assert_not store.valid_player_name?(long_name)
    end

    test "valid_player_name? returns false for forbidden characters" do
      store = Store.new

      assert_not store.valid_player_name?("A\nlice")
      assert_not store.valid_player_name?("Al<ice>")
    end

    test "add_player raises error for invalid names" do
      store = Store.new

      assert_raises(ArgumentError) do
        store.add_player(name: "", number: 1, position: 1)
      end
    end
  end
end
