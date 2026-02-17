require "swagger_helper"

RSpec.describe "Products API", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:member) { create(:user) }
  let(:Authorization) { auth_header_for(admin) }
  let!(:category) { create(:category) }

  path "/api/v1/products" do
    get "List all products" do
      tags "Products"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number (default: 1)"
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (default: 25, max: 30)"
      parameter name: :query, in: :query, type: :string, required: false, description: "Search by name or description"
      parameter name: :category_id, in: :query, type: :integer, required: false, description: "Filter by category"
      parameter name: :price_min, in: :query, type: :number, required: false, description: "Minimum price"
      parameter name: :price_max, in: :query, type: :number, required: false, description: "Maximum price"

      response "200", "products listed" do
        schema type: :object,
          properties: {
            data: { type: :array, items: { "$ref" => "#/components/schemas/Product" } },
            pagination: { "$ref" => "#/components/schemas/Pagination" }
          },
          required: %w[data pagination]

        let!(:products) { create_list(:product, 3, category: category) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["data"].size).to eq(3)
          expect(data["pagination"]).to include("current_page", "per_page", "total_pages", "total_count")
        end
      end

      response "200", "products searched by name" do
        schema type: :object,
          properties: {
            data: { type: :array, items: { "$ref" => "#/components/schemas/Product" } },
            pagination: { "$ref" => "#/components/schemas/Pagination" }
          },
          required: %w[data pagination]

        let!(:laptop) { create(:product, name: "Gaming Laptop", category: category) }
        let!(:phone) { create(:product, name: "Smartphone", category: category) }
        let(:query) { "Laptop" }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["data"].size).to eq(1)
          expect(data["data"].first["name"]).to eq("Gaming Laptop")
        end
      end
    end

    post "Create a product" do
      tags "Products"
      consumes "application/json"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: "Laptop" },
          description: { type: :string, example: "A powerful laptop" },
          price: { type: :number, example: 999.99 },
          stock: { type: :integer, example: 10 },
          category_id: { type: :integer, example: 1 }
        },
        required: %w[name price stock category_id]
      }

      response "201", "product created" do
        schema "$ref" => "#/components/schemas/Product"

        let(:body) do
          {
            name: "Laptop",
            description: "A powerful laptop",
            price: 999.99,
            stock: 10,
            category_id: category.id
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["name"]).to eq("Laptop")
          expect(data["price"]).to eq(999.99)
        end
      end

      response "403", "forbidden for members" do
        let(:Authorization) { auth_header_for(member) }
        let(:body) do
          { name: "Laptop", price: 999.99, stock: 10, category_id: category.id }
        end

        run_test!
      end

      response "422", "invalid request" do
        schema "$ref" => "#/components/schemas/ValidationErrors"

        let(:body) { { name: "", price: -1, stock: -1 } }

        run_test!
      end
    end
  end

  path "/api/v1/products/{id}" do
    parameter name: :id, in: :path, type: :integer

    get "Show a product" do
      tags "Products"
      produces "application/json"
      security [bearer_auth: []]

      response "200", "product found" do
        schema "$ref" => "#/components/schemas/Product"

        let(:id) { create(:product, category: category).id }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["category"]["id"]).to eq(category.id)
        end
      end

      response "404", "product not found" do
        let(:id) { 0 }

        run_test!
      end
    end

    put "Update a product" do
      tags "Products"
      consumes "application/json"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          description: { type: :string },
          price: { type: :number },
          stock: { type: :integer },
          category_id: { type: :integer }
        }
      }

      response "200", "product updated" do
        schema "$ref" => "#/components/schemas/Product"

        let(:id) { create(:product, category: category).id }
        let(:body) { { name: "Updated Product", price: 49.99 } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["name"]).to eq("Updated Product")
        end
      end
    end

    delete "Delete a product" do
      tags "Products"
      security [bearer_auth: []]

      response "204", "product deleted" do
        let(:id) { create(:product, category: category).id }

        run_test!
      end

      response "403", "forbidden for members" do
        let(:Authorization) { auth_header_for(member) }
        let(:id) { create(:product, category: category).id }

        run_test!
      end
    end
  end
end
