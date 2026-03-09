require "test_helper"

module InMemory
  class StoreNumericParsingTest < ActiveSupport::TestCase
    test "parse_optional_entity_id handles blank and invalid values" do
      store = Store.new

      assert_nil store.parse_optional_entity_id(nil)
      assert_nil store.parse_optional_entity_id("")
      assert_nil store.parse_optional_entity_id("abc")
      assert_equal 7, store.parse_optional_entity_id("7")
    end

    test "parse_non_negative_integer accepts only digits" do
      store = Store.new

      assert_equal 0, store.parse_non_negative_integer("0")
      assert_equal 10, store.parse_non_negative_integer("10")
      assert_nil store.parse_non_negative_integer("-1")
      assert_nil store.parse_non_negative_integer("1.5")
      assert_nil store.parse_non_negative_integer("abc")
    end

    test "create_role_definition raises when slots is invalid integer" do
      store = Store.new

      assert_raises(ArgumentError) do
        store.create_role_definition!(
          name: "村人",
          alignment: "villager",
          judge_result: "white",
          slots: "3",
          counts_as_wolf: false
        )
      end
    end
  end
end
