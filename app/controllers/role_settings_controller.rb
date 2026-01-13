class RoleSettingsController < ApplicationController
  def create
    name = params[:name].to_s.strip
    options = params[:result_options].to_s.lines.map(&:strip).reject(&:blank?)

    current_game.role_settings.create!(
      role_type: "custom",
      name: name,
      result_options: options,
      slots: 0
    )

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals) }
      format.html { redirect_to board_path }
    end
  end

  def destroy
    current_game.role_settings.find(params[:id]).destroy!

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals) }
      format.html { redirect_to board_path }
    end
  end
end
