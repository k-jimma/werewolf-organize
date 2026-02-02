class Player < ApplicationRecord
  belongs_to :game
  belongs_to :role_definition, optional: true

  has_many :events, dependent: :destroy
  has_many :claims, dependent: :destroy
  has_many :judge_results_as_actor, class_name: "JudgeResult", foreign_key: :actor_player_id, dependent: :destroy
  has_many :judge_results_as_target, class_name: "JudgeResult", foreign_key: :target_player_id, dependent: :destroy

  validates :number, presence: true, uniqueness: { scope: :game_id }, numericality: {
    only_integer: true,
    greater_than: 0,
    less_than_or_equal_to: 16
  }
  validates :position, presence: true, numericality: { only_integer: true, greater_than: 0 }
end
