class NotesController < ApplicationController
  def update
    note = current_game.notes.find_or_initialize_by(kind: :global)
    note.body = params[:body].to_s
    note.save!

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update("global-note", partial: "boards/global_note", locals: { note: note })
      end
      format.html { redirect_to board_path }
    end
  end
end
