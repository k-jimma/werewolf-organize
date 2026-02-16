class RoleSettingsController < ApplicationController
  def create
    store = InMemory::Store.instance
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
    store = InMemory::Store.instance
    name = params[:name].to_s.strip
    is_group = params[:is_group].present?
    options = params[:result_options].to_s.lines.map(&:strip).reject(&:blank?)

    store.update_role_setting!(
      id: params[:id],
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
    InMemory::Store.instance.destroy_role_setting!(params[:id])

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
