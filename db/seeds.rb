# Clear existing data
Product.destroy_all
Denomination.destroy_all
Bill.destroy_all
BillItem.destroy_all
BillDenomination.destroy_all

# Seed Products
products = [
  { name: "Laptop", product_id: "PROD001", available_stocks: 50, price: 50000.0, tax_percentage: 18.0 },
  { name: "Mouse", product_id: "PROD002", available_stocks: 200, price: 500.0, tax_percentage: 12.0 },
  { name: "Keyboard", product_id: "PROD003", available_stocks: 150, price: 1500.0, tax_percentage: 12.0 },
  { name: "Monitor", product_id: "PROD004", available_stocks: 75, price: 15000.0, tax_percentage: 18.0 },
  { name: "USB Cable", product_id: "PROD005", available_stocks: 500, price: 200.0, tax_percentage: 5.0 }
]

products.each { |attrs| Product.create!(attrs) }

# Seed Denominations (value + initial count in shop)
denominations = [
  { value: 100.00, count: 10 },
  { value: 50.00,  count: 10 },
  { value: 20.00,  count: 20 },
  { value: 10.00,  count: 20 },
  { value: 5.00,   count: 20 },
  { value: 1.00,   count: 50 },
  { value: 0.50,   count: 100 },
  { value: 0.25,   count: 100 }
]

denominations.each { |attrs| Denomination.create!(attrs) }

puts "Seeded #{Product.count} products and #{Denomination.count} denominations"

# Create sample bill #1
p_laptop = Product.where(product_id: "PROD001").first
p_mouse  = Product.where(product_id: "PROD002").first

bill1 = Bill.create!(customer_email: "customer@example.com", paid_amount: 60000.0)
bill1.bill_items.create!(product: p_laptop, quantity: 1, unit_price: p_laptop.price, tax_percentage: p_laptop.tax_percentage)
bill1.bill_items.create!(product: p_mouse,  quantity: 2, unit_price: p_mouse.price,  tax_percentage: p_mouse.tax_percentage)
bill1.calculate_totals
bill1.generate_balance_denominations

puts "Created sample bill ##{bill1.id} for #{bill1.customer_email} - total: #{bill1.total_amount}, paid: #{bill1.paid_amount}, balance: #{bill1.balance}"

# Create sample bill #2 (smaller purchase)
p_usb = Product.where(product_id: "PROD005").first

bill2 = Bill.create!(customer_email: "alice@example.com", paid_amount: 100.0)
bill2.bill_items.create!(product: p_usb, quantity: 2, unit_price: p_usb.price, tax_percentage: p_usb.tax_percentage)
bill2.calculate_totals
bill2.generate_balance_denominations

puts "Created sample bill ##{bill2.id} for #{bill2.customer_email} - total: #{bill2.total_amount}, paid: #{bill2.paid_amount}, balance: #{bill2.balance}"

# Final inventory summary
puts "Current shop denomination inventory:"
Denomination.by_value_desc.each do |d|
  puts "  #{d.value}: #{d.count}"
end
