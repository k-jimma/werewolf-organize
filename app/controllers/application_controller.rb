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
    Rails.logger.error("[write_error] #{e.class}: #{e.message}")
    Rails.logger.error(e.backtrace.first(10).join("\n")) if e.backtrace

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
end
