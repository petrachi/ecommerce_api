module Api
  module V1
    class OrderItemsController < BaseController
      before_action :set_order

      def create
        order_item = @order.order_items.new(order_item_params)
        authorize order_item

        if order_item.save
          render json: order_item, serializer: OrderItemSerializer, status: :created
        else
          render json: { errors: order_item.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        order_item = @order.order_items.find(params[:id])
        authorize order_item

        order_item.destroy
        head :no_content
      end

      private

      def set_order
        @order = Order.find(params[:order_id])
      end

      def order_item_params
        params.permit(:product_id, :quantity)
      end
    end
  end
end
