require "swagger_helper"

RSpec.describe "Users API", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:member) { create(:user) }

  path "/api/v1/me" do
    get "Get current user profile" do
      tags "Users"
      produces "application/json"
      security [bearer_auth: []]

      response "200", "current user returned" do
        schema "$ref" => "#/components/schemas/User"

        let(:Authorization) { auth_header_for(member) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["id"]).to eq(member.id)
        end
      end
    end
  end

  path "/api/v1/users" do
    get "List all users (admin only)" do
      tags "Users"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number (default: 1)"
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (default: 25, max: 30)"

      response "200", "users listed" do
        schema type: :object,
          properties: {
            data: { type: :array, items: { "$ref" => "#/components/schemas/User" } },
            pagination: { "$ref" => "#/components/schemas/Pagination" }
          },
          required: %w[data pagination]

        let(:Authorization) { auth_header_for(admin) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["pagination"]).to include("current_page", "per_page", "total_pages", "total_count")
        end
      end

      response "403", "forbidden for non-admin" do
        let(:Authorization) { auth_header_for(member) }

        run_test!
      end
    end
  end

  path "/api/v1/users/{id}" do
    parameter name: :id, in: :path, type: :integer

    get "Show a user" do
      tags "Users"
      produces "application/json"
      security [bearer_auth: []]

      response "200", "user found (admin)" do
        schema "$ref" => "#/components/schemas/User"

        let(:Authorization) { auth_header_for(admin) }
        let(:id) { member.id }

        run_test!
      end

      response "200", "user found (own profile)" do
        schema "$ref" => "#/components/schemas/User"

        let(:Authorization) { auth_header_for(member) }
        let(:id) { member.id }

        run_test!
      end

      response "403", "forbidden - member viewing other user" do
        let(:other) { create(:user) }
        let(:Authorization) { auth_header_for(member) }
        let(:id) { other.id }

        run_test!
      end
    end

    put "Update a user" do
      tags "Users"
      consumes "application/json"
      produces "application/json"
      security [bearer_auth: []]

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          first_name: { type: :string },
          last_name: { type: :string },
          email: { type: :string },
          role: { type: :string, enum: %w[member manager admin], description: "Admin only" }
        }
      }

      response "200", "user updated" do
        schema "$ref" => "#/components/schemas/User"

        let(:Authorization) { auth_header_for(member) }
        let(:id) { member.id }
        let(:body) { { first_name: "Updated" } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["first_name"]).to eq("Updated")
        end
      end
    end
  end
end
