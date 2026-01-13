class JudgeResult < ApplicationRecord
  belongs_to :game
  belongs_to :day
  belongs_to :actor_player, class_name: "Player"
  belongs_to :target_player, class_name: "Player"
  belongs_to :role_setting, optional: true

  enum judge_type: { seer: 0, medium: 1, hunter: 2, custom: 3 }
  enum result: { white: 0, black: 1, gj: 2 }

  validates :judge_type, presence: true

  private

end
