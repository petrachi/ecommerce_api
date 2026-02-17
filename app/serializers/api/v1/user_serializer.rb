module Api
  module V1
    class UserSerializer < ActiveModel::Serializer
      attributes :id, :email, :first_name, :last_name, :full_name, :role, :created_at
    end
  end
end
