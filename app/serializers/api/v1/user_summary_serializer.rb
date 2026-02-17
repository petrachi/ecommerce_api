module Api
  module V1
    class UserSummarySerializer < ActiveModel::Serializer
      attributes :id, :email
    end
  end
end
