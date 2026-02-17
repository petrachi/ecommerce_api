module Api
  module V1
    class OrderSerializer < ActiveModel::Serializer
      attributes :id, :status, :total_price, :created_at

      belongs_to :user, serializer: UserSummarySerializer
      has_many :order_items, serializer: OrderItemSerializer

      def total_price
        object.total_price.to_f
      end
    end
  end
end
