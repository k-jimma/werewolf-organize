class Note < ApplicationRecord
  belongs_to :game
  belongs_to :player, optional: true

  enum kind: { global: 0, player: 1 }

  validates :body, presence: true
  validates :kind, presence: true
  validate :player_required_for_player_note

  private

  def player_required_for_player_note
    return unless player?

    errors.add(:player, "must be set for player notes") if player_id.nil?
  end
end
