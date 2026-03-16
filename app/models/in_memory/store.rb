require "monitor"

module InMemory
  class Entity
    attr_accessor :id, :created_at, :updated_at

    def initialize(store:, **attrs)
      @store = store
      @id = attrs.delete(:id)
      @created_at = attrs.delete(:created_at) || Time.current
      @updated_at = attrs.delete(:updated_at) || Time.current
      assign(attrs)
    end

    def to_param
      id.to_s
    end

    protected

    attr_reader :store

    def assign(attrs)
      attrs.each do |key, value|
        setter = "#{key}="
        public_send(setter, value) if respond_to?(setter)
      end
    end
  end

  class User < Entity
    attr_accessor :name, :token

    def games
      [ store.current_game ]
    end
  end

  class Game < Entity
    attr_accessor :user_id, :title, :rule_memo, :current_day_number,
                  :allow_consecutive_guard, :allow_no_bite, :allow_self_bite,
                  :my_role_definition_id, :stream_layout

    def initialize(store:, **attrs)
      super(store: store, **attrs)
      @current_day_number ||= 1
      @stream_layout = Store.default_stream_layout.merge(stringify_layout_keys(@stream_layout || {}))
      @allow_consecutive_guard = !!@allow_consecutive_guard
      @allow_no_bite = !!@allow_no_bite
      @allow_self_bite = !!@allow_self_bite
    end

    def allow_consecutive_guard?
      !!allow_consecutive_guard
    end

    def allow_no_bite?
      !!allow_no_bite
    end

    def allow_self_bite?
      !!allow_self_bite
    end

    def update!(attrs)
      assign(attrs)
      @stream_layout = Store.default_stream_layout.merge(stringify_layout_keys(@stream_layout || {}))
      @allow_consecutive_guard = !!allow_consecutive_guard
      @allow_no_bite = !!allow_no_bite
      @allow_self_bite = !!allow_self_bite
      self.updated_at = Time.current
      self
    end

    def players
      store.players
    end

    def days
      store.days
    end

    def events
      store.events
    end

    def claims
      store.claims
    end

    def judge_results
      store.judge_results
    end

    def notes
      store.notes
    end

    def role_settings
      store.role_settings
    end

    def role_definitions
      store.role_definitions
    end

    private

    def stringify_layout_keys(layout)
      layout.to_h.transform_keys(&:to_s)
    end
  end

  class Day < Entity
    attr_accessor :game_id, :number
  end

  class RoleDefinition < Entity
    attr_accessor :game_id, :name, :alignment, :judge_result, :slots, :counts_as_wolf

    def initialize(store:, **attrs)
      super(store: store, **attrs)
      @slots = @slots.to_i
      @counts_as_wolf = !!@counts_as_wolf
    end

    def counts_as_wolf?
      !!counts_as_wolf
    end
  end

  class Player < Entity
    attr_accessor :game_id, :number, :name, :color, :position, :role_definition_id

    def role_definition
      store.find_role_definition(role_definition_id)
    end
  end

  class Event < Entity
    attr_accessor :game_id, :day_id, :event_type, :player_id, :note, :gj

    def initialize(store:, **attrs)
      super(store: store, **attrs)
      @gj = !!@gj
    end

    def day
      store.find_day(day_id)
    end

    def player
      store.find_player(player_id)
    end

    def execution?
      event_type == "execution"
    end

    def bite?
      event_type == "bite"
    end

    def gj?
      !!gj
    end
  end

  class RoleSetting < Entity
    attr_accessor :game_id, :role_type, :slots, :name, :result_options, :is_group

    def initialize(store:, **attrs)
      super(store: store, **attrs)
      @slots = @slots.to_i
      @result_options ||= []
      @is_group = !!@is_group
    end

    def group?
      !!is_group
    end
  end

  class Claim < Entity
    attr_accessor :game_id, :player_id, :role_type, :day_number, :memo, :role_setting_id

    def player
      store.find_player(player_id)
    end

    def role_setting
      store.find_role_setting(role_setting_id)
    end

    def medium?
      role_type == "medium"
    end
  end

  class JudgeResult < Entity
    attr_accessor :game_id, :day_id, :judge_type, :actor_player_id, :target_player_id,
                  :result, :role_setting_id, :result_text

    def day
      store.find_day(day_id)
    end

    def actor_player
      store.find_player(actor_player_id)
    end

    def target_player
      store.find_player(target_player_id)
    end

    def role_setting
      store.find_role_setting(role_setting_id)
    end

    def seer?
      judge_type == "seer"
    end

    def medium?
      judge_type == "medium"
    end

    def hunter?
      judge_type == "hunter"
    end

    def white?
      result == "white"
    end

    def black?
      result == "black"
    end

    def gj?
      result == "gj"
    end
  end

  class Note < Entity
    attr_accessor :game_id, :kind, :player_id, :body
  end

  class Store
    NO_CHANGE = Object.new
    MIN_DAY_NUMBER = 1
    MAX_PLAYER_NAME_LENGTH = 30
    FORBIDDEN_PLAYER_NAME_PATTERN = /[[:cntrl:]]|[<>]/
    DEFAULT_STREAM_LAYOUT = {
      "show_current_day" => true,
      "show_my_role" => true,
      "canvas_width" => 1920,
      "canvas_height" => 280,
      "event_panel_position" => "side",
      "claim_card_columns" => 2,
      "block_order" => %w[header claims events],
      "card_gap" => "md",
      "day_section_gap" => "md",
      "card_padding" => "md",
      "card_radius" => "md",
      "card_min_height" => "md",
      "header_align" => "between",
      "title_font_size" => "lg",
      "meta_font_size" => "md",
      "result_font_size" => "lg",
      "event_panel_width" => "md",
      "main_max_width" => "xl"
    }.freeze
    ALLOWED_STREAM_LAYOUT_KEYS = DEFAULT_STREAM_LAYOUT.keys.freeze
    ALLOWED_STREAM_LAYOUT_VALUES = {
      "show_current_day" => [ true, false ].freeze,
      "show_my_role" => [ true, false ].freeze,
      "event_panel_position" => %w[side bottom].freeze,
      "claim_card_columns" => [ 1, 2, 3 ].freeze,
      "block_order" => %w[header claims events].freeze,
      "card_gap" => %w[sm md lg].freeze,
      "day_section_gap" => %w[sm md lg].freeze,
      "card_padding" => %w[sm md lg].freeze,
      "card_radius" => %w[sm md lg].freeze,
      "card_min_height" => %w[xs sm md lg].freeze,
      "header_align" => %w[start between stack].freeze,
      "title_font_size" => %w[md lg xl].freeze,
      "meta_font_size" => %w[sm md lg].freeze,
      "result_font_size" => %w[sm md lg xl].freeze,
      "event_panel_width" => %w[sm md lg].freeze,
      "main_max_width" => %w[lg xl full].freeze
    }.freeze
    ALLOWED_ROLE_TYPES = %w[seer medium hunter custom].freeze
    ALLOWED_JUDGE_TYPES = ALLOWED_ROLE_TYPES
    ALLOWED_RESULTS_BY_JUDGE_TYPE = {
      "seer" => %w[white black],
      "medium" => %w[white black],
      "hunter" => %w[gj],
      "custom" => []
    }.freeze

    class << self
      def instance
        @instance ||= new
      end

      def default_stream_layout
        DEFAULT_STREAM_LAYOUT.deep_dup
      end
    end

    attr_reader :players, :days, :events, :claims, :judge_results, :notes, :role_settings, :role_definitions

    def initialize
      @write_lock = Monitor.new
      reset!
    end

    def reset!
      with_write_lock do
        @next_ids = Hash.new(0)
        @players = []
        @days = []
        @events = []
        @claims = []
        @judge_results = []
        @notes = []
        @role_settings = []
        @role_definitions = []

        @user = User.new(store: self, id: next_id(:users), token: SecureRandom.hex(16))
        @game = Game.new(store: self, id: next_id(:games), user_id: @user.id, title: "Board", current_day_number: 1)
        find_or_create_day(1)
      end
    end

    def current_user
      @user
    end

    def current_game
      @game
    end

    def current_my_role_definition
      find_role_definition(current_game.my_role_definition_id)
    end

    def current_stream_layout
      self.class.default_stream_layout.merge(stringify_layout_keys(current_game.stream_layout || {}))
    end

    def add_player(name:, number:, position:)
      with_write_lock do
        normalized_name = normalize_player_name(name)
        raise ArgumentError, "invalid player name" unless valid_player_name?(normalized_name)

        player = Player.new(
          store: self,
          id: next_id(:players),
          game_id: current_game.id,
          name: normalized_name,
          number: number,
          position: position
        )
        players << player
        player
      end
    end

    def normalize_player_name(name)
      name.to_s.strip
    end

    def valid_player_name?(name)
      normalized = normalize_player_name(name)
      return false if normalized.blank?
      return false if normalized.length > MAX_PLAYER_NAME_LENGTH
      return false if normalized.match?(FORBIDDEN_PLAYER_NAME_PATTERN)

      true
    end

    def clear_players!
      with_atomic_write do
        player_ids = players.map(&:id)
        players.clear
        events.reject! { |event| player_ids.include?(event.player_id) }
        claims.reject! { |claim| player_ids.include?(claim.player_id) }
        judge_results.reject! { |jr| player_ids.include?(jr.actor_player_id) || player_ids.include?(jr.target_player_id) }
        notes.reject! { |note| note.player_id.present? && player_ids.include?(note.player_id) }
      end
    end

    def destroy_player!(id)
      with_atomic_write do
        player = find_player(id)
        return unless player

        players.delete(player)
        events.reject! { |event| event.player_id == player.id }
        claims.reject! { |claim| claim.player_id == player.id }
        judge_results.reject! { |jr| jr.actor_player_id == player.id || jr.target_player_id == player.id }
        notes.reject! { |note| note.player_id.present? && note.player_id == player.id }
      end
    end

    def set_current_day!(day_number)
      with_write_lock do
        raise ArgumentError, "invalid day number" unless valid_day_number?(day_number)

        current_game.update!(current_day_number: day_number)
        find_or_create_day(day_number)
      end
    end

    def advance_day!
      set_current_day!(current_game.current_day_number + 1)
    end

    def update_rules!(attrs)
      with_write_lock do
        current_game.update!(attrs)
      end
    end

    def update_my_role!(role_definition_id:)
      with_write_lock do
        parsed_id = parse_optional_entity_id(role_definition_id)
        raise ArgumentError, "invalid role definition reference" if role_definition_id.present? && parsed_id.nil?
        role_definition = find_role_definition(parsed_id) if parsed_id.present?
        raise ArgumentError, "invalid role definition reference" if parsed_id.present? && role_definition.nil?
        raise ArgumentError, "invalid role definition reference" if role_definition.present? && role_definition.game_id != current_game.id

        current_game.update!(my_role_definition_id: parsed_id)
      end
    end

    def update_stream_layout!(attrs)
      with_write_lock do
        normalized_attrs = normalize_stream_layout_update(attrs)
        current_game.update!(stream_layout: current_stream_layout.merge(normalized_attrs))
      end
    end

    def reset_board!
      with_atomic_write do
        events.clear
        claims.clear
        judge_results.clear
        notes.clear
        days.select! { |day| day.number == 1 }
        current_game.update!(current_day_number: 1)
        find_or_create_day(1)
      end
    end

    def upsert_event(event_type:, day_number:, player_id:, gj:)
      with_write_lock do
        raise ArgumentError, "invalid day number" unless valid_day_number?(day_number)
        raise ArgumentError, "invalid player reference" unless valid_event_player_reference?(player_id, gj)

        day = find_or_create_day(day_number)
        events.reject! { |event| event.day_id == day.id && event.event_type == event_type }

        event = Event.new(
          store: self,
          id: next_id(:events),
          game_id: current_game.id,
          day_id: day.id,
          player_id: player_id,
          event_type: event_type,
          gj: gj
        )
        events << event
        event
      end
    end

    def upsert_claim(player_id:, role_type:, role_setting_id:, day_number:, memo:)
      with_write_lock do
        raise ArgumentError, "invalid role type" unless valid_role_type?(role_type)
        raise ArgumentError, "invalid role setting relation" unless valid_role_setting_relation?(role_type, role_setting_id)
        raise ArgumentError, "invalid player reference" unless find_player(player_id).present?
        raise ArgumentError, "invalid claim day number" unless day_number.nil? || valid_day_number?(day_number)

        # A player can have only one active claim. Re-registering claim replaces it.
        claims.reject! { |claim| claim.player_id == player_id }

        claim = Claim.new(
          store: self,
          id: next_id(:claims),
          game_id: current_game.id,
          player_id: player_id,
          role_type: role_type,
          role_setting_id: role_setting_id,
          day_number: day_number,
          memo: memo
        )
        claims << claim
        claim
      end
    end

    def find_claim(id)
      parsed_id = parse_entity_id(id)
      return nil if parsed_id.nil?

      claims.find { |claim| claim.id == parsed_id }
    end

    def update_claim_day!(id:, day_number:)
      with_write_lock do
        claim = find_claim(id)
        return nil unless claim
        raise ArgumentError, "invalid claim day number" unless day_number.nil? || valid_day_number?(day_number)

        claim.day_number = day_number
        claim.updated_at = Time.current
        claim
      end
    end

    def upsert_judge_result(day_number:, judge_type:, role_setting_id:, actor_player_id:, target_player_id:,
                            result: NO_CHANGE, result_text: NO_CHANGE)
      with_write_lock do
        raise ArgumentError, "invalid day number" unless valid_day_number?(day_number)
        raise ArgumentError, "invalid judge type" unless valid_judge_type?(judge_type)
        raise ArgumentError, "invalid role setting relation" unless valid_role_setting_relation?(judge_type, role_setting_id)
        raise ArgumentError, "invalid judge result" unless valid_judge_result?(judge_type, result)
        raise ArgumentError, "invalid judge result text" unless valid_judge_result_text?(judge_type, role_setting_id, result_text)
        raise ArgumentError, "invalid actor player reference" unless find_player(actor_player_id).present?
        raise ArgumentError, "invalid target player reference" if target_player_id.present? && find_player(target_player_id).nil?

        day = find_or_create_day(day_number)
        existing = judge_results.find do |jr|
          jr.day_id == day.id &&
            jr.judge_type == judge_type &&
            jr.role_setting_id == role_setting_id &&
            jr.actor_player_id == actor_player_id
        end

        if existing
          existing.target_player_id = target_player_id if target_player_id.present?
          existing.result = result unless result.equal?(NO_CHANGE)
          existing.result_text = result_text unless result_text.equal?(NO_CHANGE)
          existing.updated_at = Time.current
          existing
        else
          judge_result = JudgeResult.new(
            store: self,
            id: next_id(:judge_results),
            game_id: current_game.id,
            day_id: day.id,
            judge_type: judge_type,
            role_setting_id: role_setting_id,
            actor_player_id: actor_player_id,
            target_player_id: target_player_id,
            result: result,
            result_text: result_text
          )
          judge_results << judge_result
          judge_result
        end
      end
    end

    def find_or_create_global_note
      with_write_lock do
        note = notes.find { |item| item.kind == "global" }
        return note if note

        note = Note.new(
          store: self,
          id: next_id(:notes),
          game_id: current_game.id,
          kind: "global",
          body: ""
        )
        notes << note
        note
      end
    end

    def create_role_setting!(name:, result_options:, is_group:)
      with_write_lock do
        role_setting = RoleSetting.new(
          store: self,
          id: next_id(:role_settings),
          game_id: current_game.id,
          role_type: "custom",
          name: name,
          result_options: result_options,
          is_group: is_group,
          slots: 0
        )
        role_settings << role_setting
        role_setting
      end
    end

    def find_role_setting(id)
      parsed_id = parse_entity_id(id)
      return nil if parsed_id.nil?

      role_settings.find { |setting| setting.id == parsed_id }
    end

    def update_role_setting!(id:, name:, result_options:, is_group:)
      with_write_lock do
        role_setting = find_role_setting(id)
        return nil unless role_setting

        role_setting.name = name
        role_setting.result_options = result_options
        role_setting.is_group = is_group
        role_setting.updated_at = Time.current
        role_setting
      end
    end

    def destroy_role_setting!(id)
      with_atomic_write do
        role_setting = find_role_setting(id)
        return unless role_setting

        role_settings.delete(role_setting)
        claims.reject! { |claim| claim.role_setting_id == role_setting.id }
        judge_results.reject! { |jr| jr.role_setting_id == role_setting.id }
      end
    end

    def create_role_definition!(name:, alignment:, judge_result:, slots:, counts_as_wolf:)
      with_write_lock do
        raise ArgumentError, "invalid slots" unless valid_non_negative_integer?(slots)

        role_definition = RoleDefinition.new(
          store: self,
          id: next_id(:role_definitions),
          game_id: current_game.id,
          name: name,
          alignment: alignment,
          judge_result: judge_result,
          slots: slots,
          counts_as_wolf: counts_as_wolf
        )
        role_definitions << role_definition
        role_definition
      end
    end

    def find_role_definition(id)
      parsed_id = parse_entity_id(id)
      return nil if parsed_id.nil?

      role_definitions.find { |role| role.id == parsed_id }
    end

    def destroy_role_definition!(id)
      with_atomic_write do
        role = find_role_definition(id)
        return unless role

        role_definitions.delete(role)
        current_game.my_role_definition_id = nil if current_game.my_role_definition_id == role.id
        players.each do |player|
          player.role_definition_id = nil if player.role_definition_id == role.id
        end
      end
    end

    def find_player(id)
      parsed_id = parse_entity_id(id)
      return nil if parsed_id.nil?

      players.find { |player| player.id == parsed_id }
    end

    def find_day(id)
      parsed_id = parse_entity_id(id)
      return nil if parsed_id.nil?

      days.find { |day| day.id == parsed_id }
    end

    def find_or_create_day(number)
      with_write_lock do
        normalized = number.to_i
        raise ArgumentError, "invalid day number" unless valid_day_number?(normalized)

        existing = days.find { |day| day.number == normalized }
        return existing if existing

        day = Day.new(store: self, id: next_id(:days), game_id: current_game.id, number: normalized)
        days << day
        day
      end
    end

    def parse_day_number(value)
      return nil if value.nil?
      return nil unless value.to_s.match?(/\A[0-9]+\z/)

      number = value.to_i
      return nil unless valid_day_number?(number)

      number
    end

    def parse_entity_id(value)
      return nil if value.nil?
      return nil unless value.to_s.match?(/\A[0-9]+\z/)

      parsed = value.to_i
      return nil if parsed <= 0

      parsed
    end

    def parse_optional_entity_id(value)
      return nil if value.blank?

      parse_entity_id(value)
    end

    def parse_non_negative_integer(value)
      return nil if value.nil?
      return nil unless value.to_s.match?(/\A[0-9]+\z/)

      value.to_i
    end

    def valid_day_number?(day_number)
      day_number.is_a?(Integer) && day_number >= MIN_DAY_NUMBER
    end

    def valid_non_negative_integer?(value)
      value.is_a?(Integer) && value >= 0
    end

    def valid_role_type?(role_type)
      ALLOWED_ROLE_TYPES.include?(role_type.to_s)
    end

    def valid_stream_layout_key?(key)
      ALLOWED_STREAM_LAYOUT_KEYS.include?(key.to_s)
    end

    def valid_judge_type?(judge_type)
      ALLOWED_JUDGE_TYPES.include?(judge_type.to_s)
    end

    def valid_judge_result?(judge_type, result)
      return true if result.equal?(NO_CHANGE) || result.blank?

      ALLOWED_RESULTS_BY_JUDGE_TYPE.fetch(judge_type.to_s, []).include?(result.to_s)
    end

    def valid_judge_result_text?(judge_type, role_setting_id, result_text)
      return true if result_text.equal?(NO_CHANGE) || result_text.blank?
      return false unless judge_type.to_s == "custom"

      role_setting = find_role_setting(role_setting_id)
      return false unless role_setting

      role_setting.result_options.include?(result_text.to_s)
    end

    def valid_role_setting_relation?(role_type_or_judge_type, role_setting_id)
      if role_type_or_judge_type.to_s == "custom"
        role_setting_id.present? && find_role_setting(role_setting_id).present?
      else
        role_setting_id.blank?
      end
    end

    def valid_event_player_reference?(player_id, gj)
      return player_id.blank? if gj

      find_player(player_id).present?
    end

    private

    def normalize_stream_layout_update(attrs)
      raise ArgumentError, "invalid stream layout" unless attrs.is_a?(Hash)

      attrs.each_with_object({}) do |(key, value), normalized|
        key = key.to_s
        raise ArgumentError, "invalid stream layout key" unless valid_stream_layout_key?(key)

        normalized[key] = normalize_stream_layout_value(key, value)
      end
    end

    def normalize_stream_layout_value(key, value)
      case key
      when "show_current_day", "show_my_role"
        normalize_stream_layout_boolean(value)
      when "canvas_width"
        normalized = value.to_i
        raise ArgumentError, "invalid stream layout value" unless normalized.between?(1, 1920)

        normalized
      when "canvas_height"
        normalized = value.to_i
        raise ArgumentError, "invalid stream layout value" unless normalized.between?(1, 1080)

        normalized
      when "claim_card_columns"
        normalized = value.to_i
        raise ArgumentError, "invalid stream layout value" unless ALLOWED_STREAM_LAYOUT_VALUES[key].include?(normalized)

        normalized
      when "block_order"
        normalize_stream_layout_block_order(value)
      else
        normalized = value.to_s
        raise ArgumentError, "invalid stream layout value" unless ALLOWED_STREAM_LAYOUT_VALUES[key].include?(normalized)

        normalized
      end
    end

    def normalize_stream_layout_boolean(value)
      return true if value == true || value.to_s == "true"
      return false if value == false || value.to_s == "false"

      raise ArgumentError, "invalid stream layout value"
    end

    def normalize_stream_layout_block_order(value)
      values = Array(value).map(&:to_s)
      allowed = ALLOWED_STREAM_LAYOUT_VALUES.fetch("block_order")
      raise ArgumentError, "invalid stream layout value" unless values.size == allowed.size
      raise ArgumentError, "invalid stream layout value" unless values.uniq.size == values.size
      raise ArgumentError, "invalid stream layout value" unless values.sort == allowed.sort

      values
    end

    def stringify_layout_keys(layout)
      layout.to_h.transform_keys(&:to_s)
    end

    def with_atomic_write
      with_write_lock do
        snapshot = snapshot_store_state if store_state_initialized?
        yield
      rescue StandardError
        restore_store_state!(snapshot) if snapshot
        raise
      end
    end

    def snapshot_store_state
      {
        next_ids: @next_ids.dup,
        players: deep_dup_entities(@players),
        days: deep_dup_entities(@days),
        events: deep_dup_entities(@events),
        claims: deep_dup_entities(@claims),
        judge_results: deep_dup_entities(@judge_results),
        notes: deep_dup_entities(@notes),
        role_settings: deep_dup_entities(@role_settings),
        role_definitions: deep_dup_entities(@role_definitions),
        user: @user.dup,
        game: @game.dup
      }
    end

    def restore_store_state!(snapshot)
      @next_ids = snapshot[:next_ids]
      @players = snapshot[:players]
      @days = snapshot[:days]
      @events = snapshot[:events]
      @claims = snapshot[:claims]
      @judge_results = snapshot[:judge_results]
      @notes = snapshot[:notes]
      @role_settings = snapshot[:role_settings]
      @role_definitions = snapshot[:role_definitions]
      @user = snapshot[:user]
      @game = snapshot[:game]
    end

    def deep_dup_entities(entities)
      entities.map(&:dup)
    end

    def store_state_initialized?
      defined?(@next_ids) && defined?(@players) && defined?(@days) &&
        defined?(@events) && defined?(@claims) && defined?(@judge_results) &&
        defined?(@notes) && defined?(@role_settings) && defined?(@role_definitions) &&
        defined?(@user) && defined?(@game)
    end

    def with_write_lock(&block)
      @write_lock.synchronize(&block)
    end

    def next_id(key)
      @next_ids[key] += 1
    end
  end
end
