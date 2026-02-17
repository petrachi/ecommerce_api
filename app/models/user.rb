class User < ApplicationRecord
  has_secure_password

  has_many :orders, dependent: :destroy

  enum :role, { member: 0, manager: 1, admin: 2 }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, :last_name, presence: true
  validates :password, length: { minimum: 6 }, if: -> { new_record? || password.present? }

  def full_name
    "#{first_name} #{last_name}"
  end
end
