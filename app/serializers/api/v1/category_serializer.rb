module Api
  module V1
    class CategorySerializer < ActiveModel::Serializer
      attributes :id, :name, :created_at

      attribute :products_count

      def products_count
        object.products.size
      end
    end
  end
end
