class User < ApplicationRecord
  has_secure_token :token

  has_many :games, dependent: :destroy
  has_many :layout_templates, dependent: :destroy

  validates :token, presence: true, uniqueness: true
end
