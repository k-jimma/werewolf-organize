class Day < ApplicationRecord
  belongs_to :game

  has_many :events, dependent: :destroy
  has_many :judge_results, dependent: :destroy

  validates :number, presence: true, uniqueness: { scope: :game_id }, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 0
  }
end
