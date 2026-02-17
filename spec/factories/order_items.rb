FactoryBot.define do
  factory :order_item do
    order
    product
    quantity { rand(1..5) }
    unit_price { product&.price || 10.0 }
  end
end
