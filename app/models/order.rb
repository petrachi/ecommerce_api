class Order < ApplicationRecord
  belongs_to :user

  has_many :order_items, dependent: :destroy

  enum :status, { pending: 0, confirmed: 1, shipped: 2, delivered: 3, cancelled: 4 }

  validates :status, presence: true

  def total_price
    order_items.sum { |item| item.quantity * item.unit_price }
  end
end
