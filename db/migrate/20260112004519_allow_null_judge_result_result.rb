class AllowNullJudgeResultResult < ActiveRecord::Migration[7.2]
  def change
    change_column_null :judge_results, :result, true
  end
end
