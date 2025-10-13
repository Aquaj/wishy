class Claim < ApplicationRecord
  belongs_to :item, counter_cache: true
  belongs_to :user, optional: true
  has_one :wishlist, through: :item

  validates :claimer_name, presence: true, length: {minimum: 1, maximum: 100}
  validates :note, length: {maximum: 500}, allow_blank: true
  validate :user_or_session_present
  validate :item_not_fully_claimed, on: :create

  scope :recent_first, -> { order(created_at: :desc) }
  scope :by_user, ->(user) { where(user: user) }
  scope :by_session, ->(session_id) { where(session_id: session_id) }

  def editable_by?(identifier)
    if identifier.is_a?(User)
      user_id == identifier.id
    elsif identifier.is_a?(String)
      session_id == identifier
    else
      false
    end
  end

  def anonymous?
    session_id.present?
  end

  def authenticated?
    user_id.present?
  end

  private

  def user_or_session_present
    if user_id.blank? && session_id.blank?
      errors.add(:base, "Either user or session must be present")
    end
  end

  def item_not_fully_claimed
    return unless item

    if item.fully_claimed?
      errors.add(:base, "Item is already fully claimed")
    end
  end
end
