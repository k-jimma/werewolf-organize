require "test_helper"
require "json"
require "stringio"

class StructuredWriteFailureLoggingTest < ActionDispatch::IntegrationTest
  test "validation error emits structured failure log" do
    get root_path

    logs = capture_rails_logs do
      post board_players_path, params: { name: " \n " }
    end

    payload = extract_payload(logs, "write_validation_error")
    assert_equal "players", payload["controller"]
    assert_equal "create", payload["action"]
    assert_equal "POST", payload["method"]
    assert_equal "プレイヤー名", payload["field"]
    assert_equal "1〜30文字で禁止文字を含めず入力してください", payload["reason"]
    assert_equal "[blank]", payload.dig("params", "name")
  end

  test "exception emits structured failure log" do
    get root_path
    store = current_store

    logs = capture_rails_logs do
      with_stubbed_store_method(store, :update_rules!, proc { |_params| raise "forced error for logging" }) do
        patch rules_board_path, params: { allow_consecutive_guard: "true" }
      end
    end

    payload = extract_payload(logs, "write_exception")
    assert_equal "boards", payload["controller"]
    assert_equal "update_rules", payload["action"]
    assert_equal "PATCH", payload["method"]
    assert_equal "RuntimeError", payload["error_class"]
    assert_equal "forced error for logging", payload["error_message"]
    assert_equal "true", payload.dig("params", "allow_consecutive_guard")
    assert payload["backtrace"].is_a?(Array)
    assert payload["backtrace"].any?
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
  end

  def capture_rails_logs
    io = StringIO.new
    logger = ActiveSupport::Logger.new(io)
    logger.level = Logger::DEBUG

    original_logger = Rails.logger
    Rails.logger = logger
    yield
    io.string
  ensure
    Rails.logger = original_logger
  end

  def extract_payload(logs, event_name)
    line = logs.lines.reverse.find { |entry| entry.include?("\"event\":\"#{event_name}\"") }
    assert line.present?, "expected event=#{event_name} in logs, but got: #{logs}"
    JSON.parse(line)
  end

  def with_stubbed_store_method(store, method_name, replacement_proc)
    singleton = store.singleton_class
    backup = "__orig_#{method_name}_for_test__"
    singleton.class_eval do
      alias_method backup, method_name
      define_method(method_name, &replacement_proc)
    end
    yield
  ensure
    if singleton.method_defined?(backup)
      singleton.class_eval do
        remove_method method_name
        alias_method method_name, backup
        remove_method backup
      end
    end
  end
end
