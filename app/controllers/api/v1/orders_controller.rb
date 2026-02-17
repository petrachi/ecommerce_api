module Api
  module V1
    class OrdersController < BaseController
      before_action :set_order, only: [:show, :update]

      def index
        orders = policy_scope(Order).includes(:user, order_items: :product)
        authorize Order

        render_collection(orders, serializer: OrderSerializer)
      end

      def show
        authorize @order

        render json: @order, serializer: OrderSerializer
      end

      def create
        order = current_user.orders.new(status: :pending)
        authorize order

        if order.save
          render json: order, serializer: OrderSerializer, status: :created
        else
          render json: { errors: order.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @order

        if @order.update(order_params)
          render json: @order, serializer: OrderSerializer
        else
          render json: { errors: @order.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_order
        @order = Order.find(params[:id])
      end

      def order_params
        params.permit(:status)
      end
    end
  end
end
