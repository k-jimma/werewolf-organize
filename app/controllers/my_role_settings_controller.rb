class MyRoleSettingsController < ApplicationController
  def update
    current_store.update_my_role!(role_definition_id: params[:role_definition_id])

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update("board-table", partial: "boards/table", locals: board_table_locals)
      end
      format.html { redirect_to board_path }
    end
  rescue ArgumentError
    render_validation_error(field: "自分の役職", reason: "役職設定から選択してください")
  end
end
