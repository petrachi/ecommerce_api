module Api
  module V1
    class ProductSerializer < ActiveModel::Serializer
      attributes :id, :name, :description, :price, :stock, :available, :created_at

      belongs_to :category, serializer: CategorySummarySerializer

      def price
        object.price.to_f
      end

      def available
        object.stock.positive?
      end
    end
  end
end
