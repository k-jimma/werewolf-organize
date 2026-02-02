class RoleDefinitionsController < ApplicationController
  def create
    game = current_game
    slots = params[:slots].to_i

    role = game.role_definitions.create!(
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
  rescue ActiveRecord::RecordInvalid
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
    role = current_game.role_definitions.find(params[:id])
    role.destroy!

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
