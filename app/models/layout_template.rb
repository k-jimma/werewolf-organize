class LayoutTemplate < ApplicationRecord
  belongs_to :user

  has_many :share_tokens, dependent: :nullify

  validates :name, presence: true
  validates :max_players, numericality: { only_integer: true, greater_than: 0 }
end
