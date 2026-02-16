class NotesController < ApplicationController
  def update
    note = InMemory::Store.instance.find_or_create_global_note
    note.body = params[:body].to_s
    note.updated_at = Time.current

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update("global-note", partial: "boards/global_note", locals: { note: note })
      end
      format.html { redirect_to board_path }
    end
  end
end
