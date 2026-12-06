class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { customer: 0, host: 1, admin: 2 }

  has_many :hosted_spaces, class_name: "Space", foreign_key: :host_id, dependent: :destroy, inverse_of: :host
  has_many :bookings, foreign_key: :customer_id, dependent: :destroy, inverse_of: :customer
  has_many :reviews, dependent: :destroy

  validates :full_name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :role, presence: true

  before_create :ensure_api_token

  def display_role
    role.humanize
  end

  private

  def ensure_api_token
    self.api_token ||= SecureRandom.hex(24)
  end
end
