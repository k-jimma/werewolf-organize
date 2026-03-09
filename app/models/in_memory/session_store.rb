module InMemory
  class SessionStore
    DEFAULT_TTL = 12.hours
    Entry = Struct.new(:store, :last_accessed_at, keyword_init: true)

    class << self
      def instance
        @instance ||= new
      end
    end

    def initialize(ttl: DEFAULT_TTL, clock: -> { Time.current })
      @ttl = ttl
      @clock = clock
      @entries = {}
      @mutex = Mutex.new
    end

    def store_for(session_key)
      raise ArgumentError, "session_key is required" if session_key.blank?

      now = clock.call
      mutex.synchronize do
        cleanup_expired_entries!(now)
        entry = entries[session_key] ||= Entry.new(store: Store.new, last_accessed_at: now)
        entry.last_accessed_at = now
        entry.store
      end
    end

    private

    attr_reader :ttl, :clock, :entries, :mutex

    def cleanup_expired_entries!(now)
      entries.delete_if { |_key, entry| now - entry.last_accessed_at > ttl }
    end
  end
end
