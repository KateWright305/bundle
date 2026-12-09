def placeholder_photo
  {
    io: File.open(Rails.root.join("db/placeholder.png")),
    filename: "placeholder.png",
    content_type: "image/png"
  }
end

puts "Cleaning the database..."

# Delete in this order so that no record points to a deleted one.
# This lets us run rails db:seed again without rails db:reset (not allowed on Heroku).
Item.destroy_all
Donation.destroy_all
Pickup.destroy_all
Driver.destroy_all
Recipient.destroy_all
User.destroy_all

puts "Creating categories..."

Category::CATEGORIES.each do |name|
  Category.find_or_create_by!(name: name)
end

# Categories used by the items below
books = Category.find_by!(name: "Books")
clothing = Category.find_by!(name: "Clothing")
furniture = Category.find_by!(name: "Furniture")
electronics = Category.find_by!(name: "Electronics")
toys = Category.find_by!(name: "Toys & Games")
kitchenware = Category.find_by!(name: "Kitchenware")
footwear = Category.find_by!(name: "Footwear")

puts "Creating users..."

user1 = User.create!(
  first_name: "James",
  email: "james@example.com",
  password: "password123",
  address: "123 Example Street, Montreal",
)

user2 = User.create!(
  first_name: "Sarah",
  email: "sarah@example.com",
  password: "password123",
  address: "456 Example Street, Montreal",
)

user3 = User.create!(
  first_name: "Daniel",
  email: "daniel@example.com",
  password: "password123",
  address: "789 Example Street, Montreal",
)

puts "Creating recipients..."

# The charities live in their own file. It must run after the categories,
# because each charity is linked to categories.
load Rails.root.join("db/seeds/recipients.rb")

# New charities start as "pending approval" (approved: false).
# The charities from the seeds are real partners, so we approve them all.
Recipient.update_all(approved: true)

# The donations below need some of these charities,
# so we find them again by their title.
recipient1 = Recipient.find_by!(title: "Renaissance")
recipient2 = Recipient.find_by!(title: "Chez Doris")
recipient3 = Recipient.find_by!(title: "Société de Saint-Vincent de Paul de Montréal")
recipient4 = Recipient.find_by!(title: "Insertech")

puts "Creating drivers..."

driver1 = Driver.create!(
  name: "Michael Taylor",
  vehicle: "Van"
)

driver2 = Driver.create!(
  name: "Emma Davis",
  vehicle: "Truck"
)

puts "Creating donations and items..."

ActiveRecord::Base.transaction do
  donation1 = Donation.new(
    recipient: recipient1,
    is_arrange_collection: true,
    starts_at: 2.days.from_now,
    ends_at: 2.days.from_now + 3.hours
  )

  donation1.items.build(
    user: user1,
    name: "Harry Potter book",
    description: "Paperback in good condition",
    condition: "Good",
    suggested_value: 10.00,
    categories: [books],
    photos: [placeholder_photo]
  )

  donation1.items.build(
    user: user1,
    name: "Children's storybook",
    description: "Illustrated children's book",
    condition: "Like new",
    suggested_value: 8.00,
    categories: [books],
    photos: [placeholder_photo]
  )

  donation1.items.build(
    user: user1,
    name: "Monopoly",
    description: "Complete board game",
    condition: "Good",
    suggested_value: 15.00,
    categories: [toys],
    photos: [placeholder_photo]
  )

  donation1.save!

  donation2 = Donation.new(
    recipient: recipient2,
    is_arrange_collection: true,
    starts_at: 2.days.from_now,
    ends_at: 2.days.from_now + 3.hours
  )

  donation2.items.build(
    user: user1,
    name: "Winter jacket",
    description: "Warm black winter jacket",
    condition: "Good",
    suggested_value: 45.00,
    categories: [clothing],
    photos: [placeholder_photo]
  )

  donation2.items.build(
    user: user1,
    name: "Running shoes",
    description: "Lightly used running shoes",
    condition: "Good",
    suggested_value: 30.00,
    categories: [footwear],
    photos: [placeholder_photo]
  )

  donation2.save!

  donation3 = Donation.new(
    recipient: recipient3,
    is_arrange_collection: true,
    starts_at: 4.days.from_now,
    ends_at: 4.days.from_now + 2.hours
  )

  donation3.items.build(
    user: user2,
    name: "Dining table",
    description: "Wooden four-person dining table",
    condition: "Fair",
    suggested_value: 120.00,
    categories: [furniture],
    photos: [placeholder_photo]
  )

  donation3.items.build(
    user: user2,
    name: "Dining chair",
    description: "Wooden dining chair",
    condition: "Good",
    suggested_value: 25.00,
    categories: [furniture],
    photos: [placeholder_photo]
  )

  donation3.items.build(
    user: user2,
    name: "Dinner plate set",
    description: "Set of six ceramic plates",
    condition: "Like new",
    suggested_value: 20.00,
    categories: [kitchenware],
    photos: [placeholder_photo]
  )

  donation3.save!

  donation4 = Donation.new(
    recipient: recipient4,
    is_arrange_collection: false
  )

  donation4.items.build(
    user: user3,
    name: "Computer monitor",
    description: "Working 24-inch monitor",
    condition: "Good",
    suggested_value: 80.00,
    categories: [electronics],
    photos: [placeholder_photo]
  )

  donation4.save!

  puts "Creating pickups..."

  # Next Friday, so the date is never in the past (pickups are on Fridays or Sundays)
  next_friday = Date.current.next_occurring(:friday)

  Pickup.create!(
    driver: driver1,
    collection_date: next_friday,
    time_slot: "9 a.m. - 12 p.m.",
    address: "400 Example Avenue, Montreal",
    donations: [donation1, donation2]
  )

  Pickup.create!(
    driver: driver2,
    collection_date: next_friday,
    time_slot: "9 a.m. - 12 p.m.",
    address: "400 Example Avenue, Montreal",
    donations: [donation3]
  )

  puts "Creating unmatched items..."

  Item.create!(
    user: user3,
    name: "Coffee table",
    description: "Small wooden coffee table",
    condition: "Good",
    suggested_value: 40.00,
    categories: [furniture],
    photos: [placeholder_photo]
  )
end

puts "Seeding complete!"
puts "#{User.count} users created"
puts "#{Category.count} categories created"
puts "#{Recipient.count} recipients created"
puts "#{Driver.count} drivers created"
puts "#{Pickup.count} pickups created"
puts "#{Donation.count} donations created"
puts "#{Item.count} items created"
