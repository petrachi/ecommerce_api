require "swagger_helper"

RSpec.describe "Authentication API", type: :request do
  path "/api/v1/signup" do
    post "Sign up a new user" do
      tags "Authentication"
      consumes "application/json"
      produces "application/json"

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: "user@example.com" },
          password: { type: :string, example: "password123" },
          password_confirmation: { type: :string, example: "password123" },
          first_name: { type: :string, example: "John" },
          last_name: { type: :string, example: "Doe" }
        },
        required: %w[email password password_confirmation first_name last_name]
      }

      response "201", "user created" do
        let(:body) do
          {
            email: "newuser@example.com",
            password: "password123",
            password_confirmation: "password123",
            first_name: "John",
            last_name: "Doe"
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["token"]).to be_present
          expect(data["user"]["email"]).to eq("newuser@example.com")
        end
      end

      response "422", "invalid request" do
        let(:body) { { email: "", password: "pwd", first_name: "", last_name: "" } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["errors"]).to be_present
        end
      end
    end
  end

  path "/api/v1/login" do
    post "Log in a user" do
      tags "Authentication"
      consumes "application/json"
      produces "application/json"

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: "user@example.com" },
          password: { type: :string, example: "password123" }
        },
        required: %w[email password]
      }

      response "200", "login successful" do
        let!(:user) { create(:user, email: "login@example.com", password: "password123") }
        let(:body) { { email: "login@example.com", password: "password123" } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["token"]).to be_present
        end
      end

      response "401", "invalid credentials" do
        let(:body) { { email: "wrong@example.com", password: "wrong" } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["error"]).to eq("Invalid email or password")
        end
      end
    end
  end
end
