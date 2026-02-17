module Api
  module V1
    class CategoriesController < BaseController
      before_action :set_category, only: [:show, :update, :destroy]

      def index
        categories = policy_scope(Category)
        authorize Category

        render_collection(categories, serializer: CategorySerializer)
      end

      def show
        authorize @category

        render json: @category, serializer: CategorySerializer
      end

      def create
        category = Category.new(category_params)
        authorize category

        if category.save
          render json: category, serializer: CategorySerializer, status: :created
        else
          render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @category

        if @category.update(category_params)
          render json: @category, serializer: CategorySerializer
        else
          render json: { errors: @category.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @category

        @category.destroy
        head :no_content
      end

      private

      def set_category
        @category = Category.find(params[:id])
      end

      def category_params
        params.permit(:name)
      end
    end
  end
end
