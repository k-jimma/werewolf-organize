class RoleSettingsController < ApplicationController
  def create
    store = current_store
    name = params[:name].to_s.strip
    is_group = params[:is_group].present?
    options = params[:result_options].to_s.lines.map(&:strip).reject(&:blank?)

    store.create_role_setting!(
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

  def update
    store = current_store
    role_setting_id = store.parse_entity_id(params[:id])
    name = params[:name].to_s.strip
    is_group = params[:is_group].present?
    options = params[:result_options].to_s.lines.map(&:strip).reject(&:blank?)
    if role_setting_id.nil? || store.find_role_setting(role_setting_id).nil?
      return render_validation_error(field: "役職設定ID", reason: "存在する役職設定を指定してください")
    end

    store.update_role_setting!(
      id: role_setting_id,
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
    role_setting_id = current_store.parse_entity_id(params[:id])
    if role_setting_id.nil? || current_store.find_role_setting(role_setting_id).nil?
      return render_validation_error(field: "役職設定ID", reason: "存在する役職設定を指定してください")
    end

    current_store.destroy_role_setting!(role_setting_id)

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
