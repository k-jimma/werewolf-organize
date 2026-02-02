class Event < ApplicationRecord
  belongs_to :game
  belongs_to :day
  belongs_to :player, optional: true

  enum event_type: { execution: 0, bite: 1 }

  validates :event_type, presence: true
  validates :player_id, presence: true, unless: :gj?
end
