class RoleDefinitionsController < ApplicationController
  def create
    InMemory::Store.instance.create_role_definition!(
      name: params[:name].to_s.strip,
      alignment: params[:alignment],
      judge_result: params[:judge_result],
      slots: params[:slots].to_i,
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
    InMemory::Store.instance.destroy_role_definition!(params[:id])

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
