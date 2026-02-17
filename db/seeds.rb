puts "Cleaning database..."
OrderItem.destroy_all
Order.destroy_all
Product.destroy_all
Category.destroy_all
User.destroy_all

puts "Creating users..."
admin = User.create!(
  email: "admin@example.com",
  password: "password123",
  first_name: "Admin",
  last_name: "User",
  role: :admin
)

manager = User.create!(
  email: "manager@example.com",
  password: "password123",
  first_name: "Manager",
  last_name: "User",
  role: :manager
)

member = User.create!(
  email: "member@example.com",
  password: "password123",
  first_name: "Member",
  last_name: "User",
  role: :member
)

puts "Creating categories..."
electronics = Category.create!(name: "Electronics")
clothing = Category.create!(name: "Clothing")
books = Category.create!(name: "Books")
home = Category.create!(name: "Home & Garden")

puts "Creating products..."
products = [
  { name: "Laptop Pro 15", description: "High-performance laptop with 16GB RAM", price: 1299.99, stock: 25, category: electronics },
  { name: "Wireless Headphones", description: "Noise-cancelling bluetooth headphones", price: 199.99, stock: 50, category: electronics },
  { name: "Smartphone X", description: "Latest smartphone with OLED display", price: 899.99, stock: 30, category: electronics },
  { name: "Cotton T-Shirt", description: "Comfortable 100% cotton t-shirt", price: 24.99, stock: 100, category: clothing },
  { name: "Denim Jeans", description: "Classic fit denim jeans", price: 59.99, stock: 75, category: clothing },
  { name: "Ruby on Rails Tutorial", description: "Learn web development with Rails", price: 39.99, stock: 200, category: books },
  { name: "Design Patterns", description: "GoF Design Patterns book", price: 49.99, stock: 150, category: books },
  { name: "Garden Tool Set", description: "5-piece stainless steel garden tools", price: 34.99, stock: 40, category: home },
  { name: "LED Desk Lamp", description: "Adjustable brightness desk lamp", price: 29.99, stock: 60, category: home }
]

created_products = products.map { |attrs| Product.create!(attrs) }

puts "Creating orders..."
order1 = Order.create!(user: member, status: :confirmed)
OrderItem.create!(order: order1, product: created_products[0], quantity: 1, unit_price: created_products[0].price)
OrderItem.create!(order: order1, product: created_products[1], quantity: 2, unit_price: created_products[1].price)

order2 = Order.create!(user: member, status: :pending)
OrderItem.create!(order: order2, product: created_products[3], quantity: 3, unit_price: created_products[3].price)

order3 = Order.create!(user: manager, status: :shipped)
OrderItem.create!(order: order3, product: created_products[5], quantity: 1, unit_price: created_products[5].price)
OrderItem.create!(order: order3, product: created_products[7], quantity: 1, unit_price: created_products[7].price)

puts "Seed data created!"
puts "  Users: #{User.count}"
puts "  Categories: #{Category.count}"
puts "  Products: #{Product.count}"
puts "  Orders: #{Order.count}"
puts "  Order Items: #{OrderItem.count}"
puts ""
puts "Login credentials:"
puts "  Admin:   admin@example.com / password123"
puts "  Manager: manager@example.com / password123"
puts "  Member:  member@example.com / password123"
