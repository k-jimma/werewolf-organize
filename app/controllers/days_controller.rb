class DaysController < ApplicationController
  def create
    InMemory::Store.instance.advance_day!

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
