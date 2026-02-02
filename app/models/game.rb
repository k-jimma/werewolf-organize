class Game < ApplicationRecord
  belongs_to :user

  has_many :players, dependent: :destroy
  has_many :days, dependent: :destroy
  has_many :events, dependent: :destroy
  has_many :claims, dependent: :destroy
  has_many :judge_results, dependent: :destroy
  has_many :notes, dependent: :destroy
  has_many :role_settings, dependent: :destroy
  has_many :role_definitions, dependent: :destroy
  has_many :share_tokens, dependent: :destroy

  validates :current_day_number, numericality: { only_integer: true, greater_than: 0 }
end
