class Item < ApplicationRecord
  belongs_to :wishlist, counter_cache: true
  has_many :claims, dependent: :destroy

  enum :priority, {low: 0, medium: 1, high: 2}, prefix: true

  validates :name, presence: true, length: {minimum: 1, maximum: 200}
  validates :description, length: {maximum: 1000}, allow_blank: true
  validates :url, format: {with: URI::DEFAULT_PARSER.make_regexp(%w[http https]), message: "must be a valid URL"}, allow_blank: true
  validates :price, numericality: {greater_than: 0}, allow_nil: true
  validates :quantity, presence: true, numericality: {only_integer: true, greater_than: 0}

  scope :by_priority, -> { order(Arel.sql("CASE WHEN priority IS NULL THEN 3 ELSE priority END DESC")) }
  scope :available, -> { where("claims_count < quantity") }
  scope :fully_claimed, -> { where("claims_count >= quantity") }

  def available?
    claims_count < quantity
  end

  def fully_claimed?
    claims_count >= quantity
  end
end
