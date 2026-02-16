class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :current_game

  private

  def current_user
    @current_user ||= InMemory::Store.instance.current_user
  end

  def current_game
    @current_game ||= InMemory::Store.instance.current_game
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
end
