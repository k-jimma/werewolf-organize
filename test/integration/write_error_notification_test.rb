require "test_helper"

class WriteErrorNotificationTest < ActionDispatch::IntegrationTest
  TURBO_HEADERS = { "Accept" => "text/vnd.turbo-stream.html" }.freeze
  ERROR_MESSAGE = "処理に失敗しました。入力内容を確認して再実行してください。".freeze

  test "turbo write request shows inline error notification when exception occurs" do
    get root_path
    store = current_store

    with_stubbed_store_method(store, :update_rules!, proc { raise "forced error for turbo" }) do
      patch rules_board_path, params: { allow_consecutive_guard: "true" }, headers: TURBO_HEADERS
    end

    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, ERROR_MESSAGE
  end

  test "html write request redirects with flash alert when exception occurs" do
    get root_path
    store = current_store

    with_stubbed_store_method(store, :update_rules!, proc { raise "forced error for html" }) do
      patch rules_board_path, params: { allow_consecutive_guard: "true" }
    end

    assert_redirected_to board_path
    follow_redirect!
    assert_includes response.body, ERROR_MESSAGE
  end

  private

  def current_store
    InMemory::SessionStore.instance.store_for(session[:board_session_key])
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
