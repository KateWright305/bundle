def placeholder_photo
  {
    io: File.open(Rails.root.join("db/placeholder.png")),
    filename: "placeholder.png",
    content_type: "image/png"
  }
end

# A real photo from db/seeds/photos
def seed_photo(filename)
  {
    io: File.open(Rails.root.join("db/seeds/photos", filename)),
    filename: filename,
    content_type: "image/jpeg"
  }
end

puts "Cleaning the database..."

# Delete in this order so that no record points to a deleted one.
# This lets us run rails db:seed again without rails db:reset (not allowed on Heroku).
Item.destroy_all
Donation.destroy_all
DropOff.destroy_all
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
accessories = Category.find_by!(name: "Fashion Accessories")
home_decor = Category.find_by!(name: "Home Décor")
office = Category.find_by!(name: "Office & School Supplies")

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
    postal_code: "H3A 1A1",
    donations: [donation1, donation2]
  )

  Pickup.create!(
    driver: driver2,
    collection_date: next_friday,
    time_slot: "9 a.m. - 12 p.m.",
    address: "400 Example Avenue, Montreal",
    postal_code: "H3A 1A1",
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
  puts "Creating Kate, the demo user, with last week's collection..."

  kate = User.create!(
    first_name: "Kate",
    email: "kate@example.com",
    password: "password123",
    address: "330 Avenue Laurier Est, Montreal",
    postal_code: "H2T 1G7"
  )

  # Last week's Friday. Pickup validations only allow future dates,
  # so we skip them (validate: false) to create a collection in the past.
  last_friday = Date.current.prev_occurring(:friday)

  past_pickup = Pickup.new(
    driver: driver1,
    collection_date: last_friday,
    time_slot: "2 p.m. - 7 p.m.",
    address: kate.address,
    postal_code: kate.postal_code
  )
  past_pickup.save!(validate: false)

  # Donation 1: Renaissance, 6 items
  kate_donation1 = Donation.new(
    recipient: recipient1,
    pickup: past_pickup,
    is_arrange_collection: true,
    created_at: 5.days.ago
  )

  kate_donation1.items.build(
    user: kate,
    name: "Paperback novels",
    description: "Five paperback novels in good condition",
    condition: "Good",
    suggested_value: 15.00,
    categories: [books],
    photos: [seed_photo("paperback_novels.jpg")],
    analysis_status: "completed"
  )

  kate_donation1.items.build(
    user: kate,
    name: "Scrabble",
    description: "Complete Scrabble board game",
    condition: "Good",
    suggested_value: 12.00,
    categories: [toys],
    photos: [seed_photo("scrabble.jpg")],
    analysis_status: "completed"
  )

  kate_donation1.items.build(
    user: kate,
    name: "Ceramic mugs",
    description: "Set of four white ceramic mugs",
    condition: "Like new",
    suggested_value: 16.00,
    categories: [kitchenware],
    photos: [seed_photo("ceramic_mugs.jpg")],
    analysis_status: "completed"
  )

  kate_donation1.items.build(
    user: kate,
    name: "Wool scarf",
    description: "Grey wool scarf",
    condition: "Good",
    suggested_value: 14.00,
    categories: [accessories],
    photos: [seed_photo("wool_scarf.jpg")],
    analysis_status: "completed"
  )

  kate_donation1.items.build(
    user: kate,
    name: "Glass vase",
    description: "Tall clear glass vase",
    condition: "Like new",
    suggested_value: 18.00,
    categories: [home_decor],
    photos: [seed_photo("glass_vase.jpg")],
    analysis_status: "completed"
  )

  kate_donation1.items.build(
    user: kate,
    name: "Cookbook",
    description: "Hardcover cookbook with simple recipes",
    condition: "Good",
    suggested_value: 10.00,
    categories: [books],
    photos: [seed_photo("cookbook.jpg")],
    analysis_status: "completed"
  )

  kate_donation1.save!

  # Donation 2: Chez Doris, 3 items
  kate_donation2 = Donation.new(
    recipient: recipient2,
    pickup: past_pickup,
    is_arrange_collection: true,
    created_at: 5.days.ago
  )

  kate_donation2.items.build(
    user: kate,
    name: "Winter coat",
    description: "Warm navy winter coat, cleaned",
    condition: "Good",
    suggested_value: 50.00,
    categories: [clothing],
    photos: [seed_photo("winter_coat.jpg")],
    analysis_status: "completed"
  )

  kate_donation2.items.build(
    user: kate,
    name: "Snow boots",
    description: "Waterproof snow boots, size 8",
    condition: "Good",
    suggested_value: 35.00,
    categories: [footwear],
    photos: [seed_photo("snow_boots.jpg")],
    analysis_status: "completed"
  )

  kate_donation2.items.build(
    user: kate,
    name: "Notebook set",
    description: "Pack of five unused notebooks",
    condition: "New",
    suggested_value: 12.00,
    categories: [office],
    photos: [seed_photo("notebook_set.jpg")],
    analysis_status: "completed"
  )

  kate_donation2.save!
end

puts "Seeding complete!"
puts "#{User.count} users created"
puts "#{Category.count} categories created"
puts "#{Recipient.count} recipients created"
puts "#{Driver.count} drivers created"
puts "#{Pickup.count} pickups created"
puts "#{Donation.count} donations created"
puts "#{Item.count} items created"
