# frozen_string_literal: true

# Rails 7.2 parallel worker calls Minitest.run_one_method.
# Minitest 6 removed this API, so reintroduce a compatible implementation.
module Minitest
  def self.run_one_method(klass, method_name)
    klass.new(method_name).run
  end unless respond_to?(:run_one_method)
end
