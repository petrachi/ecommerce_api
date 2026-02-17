require "swagger_helper"

RSpec.describe "Categories API", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:member) { create(:user) }
  let(:Authorization) { auth_header_for(admin) }

  path "/api/v1/categories" do
    get "List all categories" do
      tags "Categories"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number (default: 1)"
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (default: 25, max: 30)"

      response "200", "categories listed" do
        schema type: :object,
          properties: {
            data: { type: :array, items: { "$ref" => "#/components/schemas/Category" } },
            pagination: { "$ref" => "#/components/schemas/Pagination" }
          },
          required: %w[data pagination]

        let!(:categories) { create_list(:category, 3) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["data"].size).to eq(3)
          expect(data["pagination"]).to include("current_page", "per_page", "total_pages", "total_count")
        end
      end

      response "401", "unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { "Bearer invalid" }

        run_test!
      end
    end

    post "Create a category" do
      tags "Categories"
      consumes "application/json"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: "Electronics" }
        },
        required: %w[name]
      }

      response "201", "category created" do
        schema "$ref" => "#/components/schemas/Category"

        let(:body) { { name: "Electronics" } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["name"]).to eq("Electronics")
        end
      end

      response "403", "forbidden for members" do
        let(:Authorization) { auth_header_for(member) }
        let(:body) { { name: "Electronics" } }

        run_test!
      end

      response "422", "invalid request" do
        schema "$ref" => "#/components/schemas/ValidationErrors"

        let(:body) { { name: "" } }

        run_test!
      end
    end
  end

  path "/api/v1/categories/{id}" do
    parameter name: :id, in: :path, type: :integer

    get "Show a category" do
      tags "Categories"
      produces "application/json"
      security [bearer_auth: []]

      response "200", "category found" do
        schema "$ref" => "#/components/schemas/Category"

        let(:id) { create(:category).id }

        run_test!
      end

      response "404", "category not found" do
        let(:id) { 0 }

        run_test!
      end
    end

    put "Update a category" do
      tags "Categories"
      consumes "application/json"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: "Updated Category" }
        }
      }

      response "200", "category updated" do
        schema "$ref" => "#/components/schemas/Category"

        let(:id) { create(:category).id }
        let(:body) { { name: "Updated Name" } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["name"]).to eq("Updated Name")
        end
      end
    end

    delete "Delete a category" do
      tags "Categories"
      security [bearer_auth: []]

      response "204", "category deleted" do
        let(:id) { create(:category).id }

        run_test!
      end

      response "403", "forbidden for members" do
        let(:Authorization) { auth_header_for(member) }
        let(:id) { create(:category).id }

        run_test!
      end
    end
  end
end
