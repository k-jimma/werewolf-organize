class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :current_game
  around_action :handle_write_request_errors, if: :write_request?

  private

  def current_store
    @current_store ||= InMemory::SessionStore.instance.store_for(session_store_key)
  end

  def current_user
    @current_user ||= current_store.current_user
  end

  def current_game
    @current_game ||= current_store.current_game
  end

  def board_table_locals
    Board::Registration::Table.build(current_game)
  end

  def board_support_locals
    AutoSupport::Builder.build(current_game)
  end

  def board_role_registry_locals
    Board::Registration::RoleRegistry.build(current_game)
  end

  def session_store_key
    session[:board_session_key] ||= SecureRandom.hex(16)
  end

  def write_request?
    request.post? || request.patch? || request.delete?
  end

  def handle_write_request_errors
    yield
  rescue StandardError => e
    log_write_failure(
      event: "write_exception",
      level: :error,
      error: e
    )

    respond_to do |format|
      format.turbo_stream do
        flash.now[:alert] = "処理に失敗しました。入力内容を確認して再実行してください。"
        render turbo_stream: turbo_stream.update("flash-messages", partial: "shared/flash_messages"),
               status: :unprocessable_entity
      end
      format.html do
        redirect_to board_path, alert: "処理に失敗しました。入力内容を確認して再実行してください。"
      end
      format.any { head :unprocessable_entity }
    end
  end

  def render_validation_error(field:, reason:)
    message = "#{field}が不正です: #{reason}"
    log_write_failure(
      event: "write_validation_error",
      level: :warn,
      field: field,
      reason: reason
    )

    respond_to do |format|
      format.turbo_stream do
        flash.now[:alert] = message
        render turbo_stream: turbo_stream.update("flash-messages", partial: "shared/flash_messages"),
               status: :unprocessable_entity
      end
      format.html do
        redirect_to board_path, alert: message
      end
      format.any { head :unprocessable_entity }
    end
  end

  def log_write_failure(event:, level:, field: nil, reason: nil, error: nil)
    payload = {
      event: event,
      request_id: request.request_id,
      controller: controller_name,
      action: action_name,
      method: request.request_method,
      path: request.fullpath,
      format: request.format&.symbol,
      session_key: session[:board_session_key],
      params: summarized_request_params
    }
    payload[:field] = field if field.present?
    payload[:reason] = reason if reason.present?
    if error
      payload[:error_class] = error.class.name
      payload[:error_message] = error.message
      payload[:backtrace] = error.backtrace&.first(10)
    end

    Rails.logger.public_send(level, payload.to_json)
  end

  def summarized_request_params
    request.filtered_parameters
           .except("controller", "action", "authenticity_token", "commit", "utf8")
           .transform_values { |value| summarize_param_value(value) }
  end

  def summarize_param_value(value)
    case value
    when String
      stripped = value.strip
      return "[blank]" if stripped.blank?
      return "#{stripped.first(80)}...(#{stripped.length} chars)" if stripped.length > 80

      stripped
    when Array
      summarized = value.first(5).map { |entry| summarize_param_value(entry) }
      summarized << "...(#{value.length} items)" if value.length > 5
      summarized
    when Hash
      keys = value.keys.first(10)
      keys << "...(#{value.keys.length} keys)" if value.keys.length > 10
      { keys: keys }
    else
      value
    end
  end
end
