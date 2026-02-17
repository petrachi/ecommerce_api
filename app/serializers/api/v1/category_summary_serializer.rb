module Api
  module V1
    class CategorySummarySerializer < ActiveModel::Serializer
      attributes :id, :name
    end
  end
end
