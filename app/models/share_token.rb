class ShareToken < ApplicationRecord
  belongs_to :game
  belongs_to :layout_template, optional: true

  has_secure_token :token

  enum token_type: { edit: 0, view: 1 }

  validates :token, presence: true, uniqueness: true
  validates :token_type, presence: true
  validate :layout_template_required_for_view

  private

  def layout_template_required_for_view
    return unless view?

    errors.add(:layout_template, "must be set for view tokens") if layout_template_id.nil?
  end
end
