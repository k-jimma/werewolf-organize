class RoleSettingsController < ApplicationController
  def create
    name = params[:name].to_s.strip
    is_group = params[:is_group].present?
    options = params[:result_options].to_s.lines.map(&:strip).reject(&:blank?)

    current_game.role_settings.create!(
      role_type: "custom",
      name: name,
      result_options: is_group ? [] : options,
      is_group: is_group,
      slots: 0
    )

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
          turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals })
        ]
      end
      format.html { redirect_to board_path }
    end
  end

  def update
    role_setting = current_game.role_settings.find(params[:id])
    name = params[:name].to_s.strip
    is_group = params[:is_group].present?
    options = params[:result_options].to_s.lines.map(&:strip).reject(&:blank?)

    role_setting.update!(
      name: name,
      result_options: is_group ? [] : options,
      is_group: is_group
    )

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
          turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals })
        ]
      end
      format.html { redirect_to board_path }
    end
  end

  def destroy
    current_game.role_settings.find(params[:id]).destroy!

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals),
          turbo_stream.update("board-support", partial: "boards/support", locals: { support: board_support_locals })
        ]
      end
      format.html { redirect_to board_path }
    end
  end
end
