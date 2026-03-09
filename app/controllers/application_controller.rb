class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :current_game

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
end
