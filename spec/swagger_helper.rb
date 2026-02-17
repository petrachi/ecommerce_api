require "rails_helper"

RSpec.configure do |config|
  config.openapi_root = Rails.root.join("swagger").to_s

  config.openapi_specs = {
    "v1/swagger.yaml" => {
      openapi: "3.0.1",
      info: {
        title: "E-Commerce API",
        version: "v1",
        description: "A RESTful API for an e-commerce platform with JWT authentication and role-based permissions."
      },
      paths: {},
      servers: [
        { url: "http://localhost:3000", description: "Development server" }
      ],
      components: {
        securitySchemes: {
          bearer_auth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: :JWT
          }
        },
        schemas: {
          User: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              email: { type: :string, format: :email, example: "john@example.com" },
              first_name: { type: :string, example: "John" },
              last_name: { type: :string, example: "Doe" },
              full_name: { type: :string, example: "John Doe" },
              role: { type: :string, enum: %w[member manager admin], example: "member" },
              created_at: { type: :string, format: "date-time" }
            },
            required: %w[id email first_name last_name full_name role created_at]
          },
          UserSummary: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              email: { type: :string, format: :email, example: "john@example.com" }
            },
            required: %w[id email]
          },
          Category: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              name: { type: :string, example: "Electronics" },
              products_count: { type: :integer, example: 5 },
              created_at: { type: :string, format: "date-time" }
            },
            required: %w[id name products_count created_at]
          },
          CategorySummary: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              name: { type: :string, example: "Electronics" }
            },
            required: %w[id name]
          },
          Product: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              name: { type: :string, example: "Gaming Laptop" },
              description: { type: :string, example: "A powerful gaming laptop", nullable: true },
              price: { type: :number, format: :float, example: 999.99 },
              stock: { type: :integer, example: 10 },
              available: { type: :boolean, example: true },
              category: { "$ref": "#/components/schemas/CategorySummary" },
              created_at: { type: :string, format: "date-time" }
            },
            required: %w[id name price stock available category created_at]
          },
          OrderItem: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              product_id: { type: :integer, example: 1 },
              product_name: { type: :string, example: "Gaming Laptop" },
              quantity: { type: :integer, example: 2 },
              unit_price: { type: :number, format: :float, example: 999.99 },
              total_price: { type: :number, format: :float, example: 1999.98 }
            },
            required: %w[id product_id product_name quantity unit_price total_price]
          },
          Order: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              status: { type: :string, enum: %w[pending confirmed shipped delivered cancelled], example: "pending" },
              total_price: { type: :number, format: :float, example: 1999.98 },
              user: { "$ref": "#/components/schemas/UserSummary" },
              order_items: {
                type: :array,
                items: { "$ref": "#/components/schemas/OrderItem" }
              },
              created_at: { type: :string, format: "date-time" }
            },
            required: %w[id status total_price user order_items created_at]
          },
          Pagination: {
            type: :object,
            properties: {
              current_page: { type: :integer, example: 1 },
              per_page: { type: :integer, example: 25 },
              total_pages: { type: :integer, example: 3 },
              total_count: { type: :integer, example: 65 }
            },
            required: %w[current_page per_page total_pages total_count]
          },
          Error: {
            type: :object,
            properties: {
              error: { type: :string, example: "Unauthorized" }
            }
          },
          ValidationErrors: {
            type: :object,
            properties: {
              errors: {
                type: :array,
                items: { type: :string },
                example: ["Name can't be blank"]
              }
            }
          }
        }
      }
    }
  }

  config.openapi_format = :yaml
end
