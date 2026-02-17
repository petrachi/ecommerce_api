module Api
  module V1
    class OrderItemSerializer < ActiveModel::Serializer
      attributes :id, :product_id, :product_name, :quantity, :unit_price, :total_price

      def product_name
        object.product.name
      end

      def unit_price
        object.unit_price.to_f
      end

      def total_price
        (object.quantity * object.unit_price).to_f
      end
    end
  end
end
