class Wishlist < ApplicationRecord
  belongs_to :user, optional: true
  has_many :items, dependent: :destroy
  has_many :claims, through: :items

  has_secure_password :password, validations: false
  has_secure_password :ownership_token, validations: false

  validates :title, presence: true, length: {minimum: 1, maximum: 200}
  validates :description, length: {maximum: 2000}, allow_blank: true
  validates :slug, presence: true, uniqueness: true, format: {with: /\A[a-zA-Z0-9_-]+\z/}
  validates :ownership_token_digest, presence: true

  before_validation :generate_slug, on: :create, if: -> { slug.blank? }
  before_validation :generate_ownership_token, on: :create, if: -> { ownership_token_digest.blank? }

  attr_accessor :plaintext_ownership_token

  def password_protected?
    password_digest.present?
  end

  def verify_password(password)
    return false unless password_protected?
    authenticate_password(password)
  end

  def verify_ownership_token(token)
    authenticate_ownership_token(token)
  end

  private

  def generate_slug
    loop do
      self.slug = SecureRandom.urlsafe_base64(8)
      break unless Wishlist.exists?(slug: slug)
    end
  end

  def generate_ownership_token
    token = SecureRandom.urlsafe_base64(32)
    self.ownership_token = token
    @plaintext_ownership_token = token
  end
end
