require "swagger_helper"

RSpec.describe "Orders API", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:member) { create(:user) }
  let(:Authorization) { auth_header_for(admin) }

  path "/api/v1/orders" do
    get "List orders" do
      tags "Orders"
      produces "application/json"
      security [bearer_auth: []]
      description "Admin/Manager: sees all orders. Member: sees only their own."

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number (default: 1)"
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (default: 25, max: 30)"

      response "200", "orders listed" do
        schema type: :object,
          properties: {
            data: { type: :array, items: { "$ref" => "#/components/schemas/Order" } },
            pagination: { "$ref" => "#/components/schemas/Pagination" }
          },
          required: %w[data pagination]

        let!(:order) { create(:order, user: admin) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["data"].size).to be >= 1
          expect(data["pagination"]).to include("current_page", "per_page", "total_pages", "total_count")
        end
      end
    end

    post "Create an order" do
      tags "Orders"
      produces "application/json"
      security [bearer_auth: []]
      description "Creates a new order with pending status for the current user."

      response "201", "order created" do
        schema "$ref" => "#/components/schemas/Order"

        let(:Authorization) { auth_header_for(member) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["status"]).to eq("pending")
          expect(data["user"]["id"]).to eq(member.id)
        end
      end
    end
  end

  path "/api/v1/orders/{id}" do
    parameter name: :id, in: :path, type: :integer

    get "Show an order" do
      tags "Orders"
      produces "application/json"
      security [bearer_auth: []]

      response "200", "order found" do
        schema "$ref" => "#/components/schemas/Order"

        let(:id) { create(:order, user: admin).id }

        run_test!
      end

      response "403", "forbidden - member accessing another user's order" do
        let(:other_user) { create(:user) }
        let(:Authorization) { auth_header_for(member) }
        let(:id) { create(:order, user: other_user).id }

        run_test!
      end
    end

    put "Update an order status" do
      tags "Orders"
      consumes "application/json"
      produces "application/json"
      security [bearer_auth: []]
      description "Only admin/manager can update order status."

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          status: { type: :string, enum: %w[pending confirmed shipped delivered cancelled] }
        }
      }

      response "200", "order updated" do
        schema "$ref" => "#/components/schemas/Order"

        let(:id) { create(:order, user: member).id }
        let(:body) { { status: "confirmed" } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["status"]).to eq("confirmed")
        end
      end

      response "403", "forbidden for members" do
        let(:Authorization) { auth_header_for(member) }
        let(:id) { create(:order, user: member).id }
        let(:body) { { status: "confirmed" } }

        run_test!
      end
    end
  end
end
