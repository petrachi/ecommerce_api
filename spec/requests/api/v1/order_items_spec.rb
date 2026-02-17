require "swagger_helper"

RSpec.describe "Order Items API", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:member) { create(:user) }
  let(:product) { create(:product) }

  path "/api/v1/orders/{order_id}/order_items" do
    parameter name: :order_id, in: :path, type: :integer

    post "Add an item to an order" do
      tags "Order Items"
      consumes "application/json"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          product_id: { type: :integer, example: 1 },
          quantity: { type: :integer, example: 2 }
        },
        required: %w[product_id quantity]
      }

      response "201", "item added to order" do
        schema "$ref" => "#/components/schemas/OrderItem"

        let(:Authorization) { auth_header_for(member) }
        let(:order) { create(:order, user: member) }
        let(:order_id) { order.id }
        let(:body) { { product_id: product.id, quantity: 2 } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["quantity"]).to eq(2)
          expect(data["product_id"]).to eq(product.id)
        end
      end

      response "403", "forbidden - member adding to another user's order" do
        let(:Authorization) { auth_header_for(member) }
        let(:other_user) { create(:user) }
        let(:order) { create(:order, user: other_user) }
        let(:order_id) { order.id }
        let(:body) { { product_id: product.id, quantity: 1 } }

        run_test!
      end
    end
  end

  path "/api/v1/orders/{order_id}/order_items/{id}" do
    parameter name: :order_id, in: :path, type: :integer
    parameter name: :id, in: :path, type: :integer

    delete "Remove an item from an order" do
      tags "Order Items"
      security [bearer_auth: []]

      response "204", "item removed" do
        let(:Authorization) { auth_header_for(member) }
        let(:order) { create(:order, user: member) }
        let(:order_id) { order.id }
        let(:order_item) { create(:order_item, order: order, product: product) }
        let(:id) { order_item.id }

        run_test!
      end
    end
  end
end
