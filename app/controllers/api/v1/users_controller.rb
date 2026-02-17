module Api
  module V1
    class UsersController < BaseController
      before_action :set_user, only: [:show, :update]

      def index
        users = policy_scope(User)
        authorize User

        render_collection(users, serializer: UserSerializer)
      end

      def show
        authorize @user

        render json: @user, serializer: UserSerializer
      end

      def me
        authorize current_user, :me?

        render json: current_user, serializer: UserSerializer
      end

      def update
        authorize @user

        if @user.update(user_params)
          render json: @user, serializer: UserSerializer
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        if current_user.admin?
          params.permit(:first_name, :last_name, :email, :role)
        else
          params.permit(:first_name, :last_name, :email)
        end
      end
    end
  end
end
