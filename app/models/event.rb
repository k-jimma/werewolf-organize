class Event < ApplicationRecord
  belongs_to :game
  belongs_to :day
  belongs_to :player

  enum event_type: { execution: 0, bite: 1 }

  validates :event_type, presence: true
end
