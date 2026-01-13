class RoleSetting < ApplicationRecord
  belongs_to :game

  validates :role_type, presence: true
  validates :slots, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
