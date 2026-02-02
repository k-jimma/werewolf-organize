class RoleDefinition < ApplicationRecord
  belongs_to :game
  has_many :players, dependent: :nullify

  enum alignment: {
    villager: "villager",
    wolf: "wolf",
    other: "other"
  }

  enum judge_result: {
    white: "white",
    black: "black",
    unknown: "unknown"
  }

  validates :name, presence: true
  validates :alignment, presence: true
  validates :judge_result, presence: true
  validates :slots, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
