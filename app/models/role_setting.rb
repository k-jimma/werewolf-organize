class RoleSetting < ApplicationRecord
  belongs_to :game

  has_many :claims, dependent: :destroy
  has_many :judge_results, dependent: :destroy

  validates :role_type, presence: true
  validates :slots, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :name, presence: true, if: :custom?

  def custom?
    role_type == "custom"
  end

  def group?
    is_group
  end
end
