module Api
  module V1
    class ProductsController < BaseController
      before_action :set_product, only: [:show, :update, :destroy]

      def index
        products = policy_scope(Product).includes(:category)
        products = apply_filters(products)
        authorize Product

        render_collection(products, serializer: ProductSerializer)
      end

      def show
        authorize @product

        render json: @product, serializer: ProductSerializer
      end

      def create
        product = Product.new(product_params)
        authorize product

        if product.save
          render json: product, serializer: ProductSerializer, status: :created
        else
          render json: { errors: product.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @product

        if @product.update(product_params)
          render json: @product, serializer: ProductSerializer
        else
          render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @product

        if @product.destroy
          head :no_content
        else
          render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def apply_filters(scope)
        scope = scope.where("products.name ILIKE :q OR products.description ILIKE :q", q: "%#{params[:query]}%") if params[:query].present?
        scope = scope.where(category_id: params[:category_id]) if params[:category_id].present?
        scope = scope.where("price >= ?", params[:price_min]) if params[:price_min].present?
        scope = scope.where("price <= ?", params[:price_max]) if params[:price_max].present?
        scope
      end

      def set_product
        @product = Product.find(params[:id])
      end

      def product_params
        params.permit(:name, :description, :price, :stock, :category_id)
      end
    end
  end
end
