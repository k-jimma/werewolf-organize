class RoleDefinitionsController < ApplicationController
  def create
    slots = current_store.parse_non_negative_integer(params[:slots])
    return redirect_to board_path if slots.nil?

    current_store.create_role_definition!(
      name: params[:name].to_s.strip,
      alignment: params[:alignment],
      judge_result: params[:judge_result],
      slots: slots,
      counts_as_wolf: params[:counts_as_wolf].present?
    )

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update(
          "board-role-registry",
          partial: "boards/role_registry",
          locals: { registry: board_role_registry_locals }
        )
      end
      format.html { redirect_to board_path }
    end
  end

  def destroy
    role_definition_id = current_store.parse_entity_id(params[:id])
    return redirect_to board_path if role_definition_id.nil? || current_store.find_role_definition(role_definition_id).nil?

    current_store.destroy_role_definition!(role_definition_id)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("board-role-registry", partial: "boards/role_registry", locals: { registry: board_role_registry_locals }),
          turbo_stream.update("board-role-controls", partial: "boards/role_controls", locals: { registry: board_role_registry_locals, game: current_game })
        ]
      end
      format.html { redirect_to board_path }
    end
  end
end
