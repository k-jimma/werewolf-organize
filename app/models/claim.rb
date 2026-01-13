class Claim < ApplicationRecord
  belongs_to :game
  belongs_to :player
  belongs_to :role_setting, optional: true

  enum role_type: {
    unclaimed: 0,
    seer: 1,
    medium: 2,
    hunter: 3,
    shared: 4,
    other: 5,
    custom: 6
  }

  validates :role_type, presence: true
  validates :day_number, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
end
