# frozen_string_literal: true

# Rails 7.2 line filtering expects Minitest run to accept up to 2 args.
# With newer Minitest, 3 args can be passed, so keep compatibility by
# accepting splatted args and forwarding them.
module Rails
  module LineFiltering
    def run(*args, &block)
      if args[1].is_a?(Hash)
        options = args[1]
        args[1] = options.merge(
          filter: Rails::TestUnit::Runner.compose_filter(self, options[:filter])
        )
      end

      super(*args, &block)
    end
  end
end
