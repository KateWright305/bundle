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

books = Category.find_by!(name: "Books")
clothing = Category.find_by!(name: "Clothing")
furniture = Category.find_by!(name: "Furniture")
electronics = Category.find_by!(name: "Electronics")
toys = Category.find_by!(name: "Toys & Games")
kitchenware = Category.find_by!(name: "Kitchenware")
footwear = Category.find_by!(name: "Footwear")
accessories = Category.find_by!(name: "Fashion Accessories")
household = Category.find_by!(name: "Household Goods")
home_decor = Category.find_by!(name: "Home Décor")
small_appliances = Category.find_by!(name: "Small Appliances")
large_appliances = Category.find_by!(name: "Large Appliances")
computers = Category.find_by!(name: "Computers & IT Equipment")
mobile_devices = Category.find_by!(name: "Mobile Devices")
food = Category.find_by!(name: "Food & Groceries")
hygiene = Category.find_by!(name: "Personal Care & Hygiene")
baby = Category.find_by!(name: "Baby & Children's Items")
office = Category.find_by!(name: "Office & School Supplies")
bicycles = Category.find_by!(name: "Bicycles & Accessories")
pets = Category.find_by!(name: "Pet Supplies")
tools = Category.find_by!(name: "Tools & DIY Equipment")
building = Category.find_by!(name: "Building & Renovation Materials")
bedding = Category.find_by!(name: "Bedding & Linens")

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

# Real Montreal charities.
# Each logo is a file in app/assets/images/logos/, shown with image_tag(recipient.logo).

recipient1 = Recipient.create!(
  title: "Renaissance",
  address: "2440 Rue Fleury Est, Montréal, QC H2B 1L3",
  overview: "Social economy enterprise founded in Montreal in 1994. " \
            "It sells donated goods in its thrift stores and uses them to train people looking for work.",
  website_url: "https://renaissancequebec.ca",
  logo: "logos/renaissance.png",
  categories: [books, toys, clothing, footwear, accessories, household, kitchenware, home_decor, bicycles]
)

recipient2 = Recipient.create!(
  title: "Chez Doris",
  address: "1430 Rue Chomedey, Montréal, QC H3H 2A7",
  overview: "Day shelter for women in difficulty. " \
            "It accepts clean seasonal clothing, shoes, backpacks, office supplies and new hygiene products.",
  website_url: "https://chezdoris.org",
  logo: "logos/chez_doris.png",
  categories: [clothing, footwear, hygiene, office]
)

recipient3 = Recipient.create!(
  title: "Société de Saint-Vincent de Paul de Montréal",
  address: "1930 Rue de Champlain, Montréal, QC H2L 2S8",
  overview: "Volunteer organisation helping families in need. " \
            "Its thrift store accepts furniture, appliances and household items.",
  website_url: "https://ssvp-mtl.org",
  logo: "logos/ssvp.png",
  categories: [furniture, kitchenware, household, small_appliances, large_appliances, clothing]
)

recipient4 = Recipient.create!(
  title: "Insertech",
  address: "4820 Rue Molson, Montréal, QC H1Y 3J8",
  overview: "Social enterprise that refurbishes computers and trains young adults. " \
            "It accepts computers, laptops, tablets and smartphones.",
  website_url: "https://insertech.ca",
  logo: "logos/insertech.svg",
  categories: [electronics, computers, mobile_devices]
)

Recipient.create!(
  title: "Moisson Montréal",
  address: "6880 Chemin de la Côte-de-Liesse, Saint-Laurent, QC H4T 2A1",
  overview: "Montreal's main food bank. " \
            "It collects food and shares it with community organisations across the island.",
  website_url: "https://www.moissonmontreal.org",
  logo: "logos/moisson_montreal.png",
  categories: [food]
)

Recipient.create!(
  title: "Mission Bon Accueil (Welcome Hall Mission)",
  address: "606 Rue de Courcelle, Montréal, QC H4C 3L5",
  overview: "Helps people experiencing homelessness and families in need, " \
            "with meals, housing and essential goods.",
  website_url: "https://www.missionbonaccueil.com",
  logo: "logos/mission_bon_accueil.jpg",
  categories: [food, clothing, baby, hygiene]
)

Recipient.create!(
  title: "Old Brewery Mission",
  address: "915 Rue Clark, Montréal, QC H2Z 1J8",
  overview: "Shelter for people experiencing homelessness. " \
            "Goods can be dropped off day or night at the Webster Pavilion reception.",
  website_url: "https://www.missionoldbrewery.ca",
  logo: "logos/old_brewery_mission.png",
  categories: [clothing, footwear, hygiene]
)

Recipient.create!(
  title: "Cyclo Nord-Sud",
  address: "8717 8e Avenue, Montréal, QC H1Z 2X4",
  overview: "Collects used bicycles and sends them to community projects in the Global South.",
  website_url: "https://cyclonordsud.org",
  logo: "logos/cyclo_nord_sud.jpg",
  categories: [bicycles]
)

# More Montreal charities.

Recipient.create!(
  title: "Sun Youth (Jeunesse au Soleil)",
  address: "6700 Avenue du Parc, Montréal, QC",
  overview: "Community organisation helping low-income families since 1954. " \
            "It accepts non-perishable food, toys and clothing.",
  website_url: "https://sunyouth.org",
  logo: "logos/sun_youth.png",
  categories: [food, toys, clothing]
)

Recipient.create!(
  title: "Montreal SPCA",
  address: "5215 Rue Jean-Talon Ouest, Montréal, QC",
  overview: "Animal shelter. It accepts new or lightly used items for the animals it cares for.",
  website_url: "https://www.spca.com",
  logo: "logos/montreal_spca.png",
  categories: [pets]
)

Recipient.create!(
  title: "Accueil Bonneau",
  address: "427 Rue de la Commune Est, Montréal, QC H2Y 1J4",
  overview: "Helps people experiencing homelessness in Old Montreal. " \
            "It accepts men's clothing and shoes, bedding, cleaning products and hygiene products.",
  website_url: "https://www.accueilbonneau.com",
  logo: "logos/accueil_bonneau.png",
  categories: [clothing, footwear, hygiene, household, bedding]
)

Recipient.create!(
  title: "La Maison du Père",
  address: "550 Boulevard René-Lévesque Est, Montréal, QC",
  overview: "Shelter for men experiencing homelessness. " \
            "It accepts food, men's clothing, sheets and small appliances in good condition.",
  website_url: "https://maisondupere.org",
  logo: "logos/maison_du_pere.svg",
  categories: [food, clothing, bedding, small_appliances]
)

Recipient.create!(
  title: "Dans la rue (Chez Pops)",
  address: "1662 Rue Ontario Est, Montréal, QC",
  overview: "Day centre for young people experiencing homelessness. " \
            "It accepts non-perishable food, new hygiene products and clothing in good condition.",
  website_url: "https://danslarue.org",
  logo: "logos/dans_la_rue.png",
  categories: [food, hygiene, clothing]
)

Recipient.create!(
  title: "La Remise",
  address: "8280 Boulevard Saint-Laurent, local 411, Montréal, QC H2P 2L8",
  overview: "Tool library cooperative. It lends tools and runs wood, bike and sewing workshops.",
  website_url: "https://laremise.ca",
  logo: "logos/la_remise.webp",
  categories: [tools]
)

Recipient.create!(
  title: "Habitat for Humanity ReStore Montréal-Nord",
  address: "6240 Boulevard Henri-Bourassa Est, Montréal, QC H1G 5W9",
  overview: "Store that resells donated home goods and renovation materials. " \
            "Its profits help build affordable homes.",
  website_url: "https://quebec.habitat.ca",
  logo: "logos/habitat_restore.jpg",
  categories: [building, tools, furniture, household, home_decor]
)

Recipient.create!(
  title: "Share the Warmth",
  address: "625 Rue Fortune, Montréal, QC",
  overview: "Community organisation in Pointe-Saint-Charles. It accepts used clothing and food.",
  website_url: "https://sharethewarmth.ca",
  logo: "logos/share_the_warmth.jpg",
  categories: [clothing, food]
)

Recipient.create!(
  title: "Habitat for Humanity ReStore Saint-Henri",
  address: "4399 Rue Notre-Dame Ouest, Montréal, QC H4C 1R9",
  overview: "Second ReStore in Montreal. It resells donated home goods and renovation materials " \
            "to help build affordable homes.",
  website_url: "https://quebec.habitat.ca",
  logo: "logos/habitat_restore.jpg",
  categories: [building, tools, furniture, household, home_decor]
)

Recipient.create!(
  title: "Salvation Army Thrift Store (NDG)",
  address: "6112 Rue Sherbrooke Ouest, Montréal, QC",
  overview: "Thrift store of the Salvation Army. " \
            "It sells donated clothing, household goods, furniture and electronics to fund its programs.",
  website_url: "https://magasindoccasion.ca",
  logo: "logos/salvation_army.png",
  categories: [clothing, household, furniture, electronics]
)

Recipient.create!(
  title: "Le Magasin du Chaînon (Villeray)",
  address: "8601 Boulevard Saint-Laurent, Montréal, QC H2P 2M9",
  overview: "Thrift store of Le Chaînon, which has helped women in difficulty since 1932. " \
            "It accepts clothing, shoes, books and bedding.",
  website_url: "https://lechainon.org",
  logo: "logos/chainon.svg",
  categories: [clothing, footwear, books, bedding]
)

Recipient.create!(
  title: "SOS Vélo",
  address: "3075 Rue Sainte-Catherine Est, Montréal, QC H1W 3X6",
  overview: "Social enterprise that repairs used bicycles and trains people looking for work.",
  website_url: "https://sosvelo.ca",
  categories: [bicycles]
)

Recipient.create!(
  title: "Écocentre Acadie",
  address: "1200 Boulevard Henri-Bourassa Ouest, Montréal, QC H3M 3G1",
  overview: "City of Montreal drop-off site for residents. " \
            "Items in good condition, like bikes, furniture and clothing, are set aside for reuse.",
  website_url: "https://montreal.ca/lieux/ecocentre-acadie",
  logo: "logos/ecocentre.png",
  categories: [bicycles, furniture, clothing, household]
)

Recipient.create!(
  title: "St. Michael's Mission",
  address: "1101 Rue Stanley, Montréal, QC H3B 2S6",
  overview: "Day centre for people experiencing homelessness, now at St. George's Anglican Church. " \
            "It offers meals and clothing.",
  website_url: "https://stmichaelsmission.ca",
  logo: "logos/st_michaels_mission.png",
  categories: [clothing, food]
)

Recipient.create!(
  title: "Mères avec pouvoir",
  address: "2015A Rue Fullum, Montréal, QC H2K 3N5",
  overview: "Housing and support for single mothers and their young children. " \
            "In-kind donations are accepted case by case.",
  website_url: "https://meresavecpouvoir.org",
  logo: "logos/meres_avec_pouvoir.jpg",
  categories: [baby, toys, clothing]
)

# Churches
# These two don't have their own website, so we link to their public charity listing.

Recipient.create!(
  title: "Mission of the Great Shepherd (Mission du Grand Berger)",
  address: "2510 Rue Centre, Montréal, QC",
  overview: "Christian mission and food bank in Pointe-Saint-Charles. It accepts used clothing and food.",
  website_url: "https://www.canadahelps.org/en/charities/mission-du-grand-berger-mission-of-the-great-shepherd",
  categories: [clothing, food]
)

Recipient.create!(
  title: "Saint-Pascal-Baylon and Notre-Dame-des-Neiges parishes",
  address: "6570 Chemin de la Côte-des-Neiges, Montréal, QC H3S 2A7",
  overview: "Parish group of the Société de Saint-Vincent de Paul. " \
            "Its bargain store collects donations of clothing and small items.",
  website_url: "https://www.211qc.ca/organisme/societe-de-saint-vincent-de-paul-conference-saint-pascal-baylon-18765809",
  categories: [clothing, household]
)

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
