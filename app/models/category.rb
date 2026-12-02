class Category < ApplicationRecord
CATEGORIES = [
    "Books",
    "Clothing",
    "Footwear",
    "Fashion Accessories",
    "Jewellery & Watches",
    "Furniture",
    "Household Goods",
    "Kitchenware",
    "Small Appliances",
    "Large Appliances",
    "Electronics",
    "Computers & IT Equipment",
    "Mobile Devices",
    "Toys & Games",
    "Baby & Children's Items",
    "Bedding & Linens",
    "Home Décor",
    "Art & Collectibles",
    "Music & Media",
    "Musical Instruments",
    "Sports & Fitness Equipment",
    "Outdoor & Camping Equipment",
    "Gardening Equipment",
    "Tools & DIY Equipment",
    "Office & School Supplies",
    "Arts & Crafts Supplies",
    "Luggage & Travel Accessories",
    "Health & Mobility Equipment",
    "Personal Care & Hygiene",
    "Food & Groceries",
    "Pet Supplies",
    "Seasonal & Holiday Items",
    "Building & Renovation Materials",
    "Bicycles & Accessories",
    "Other / Miscellaneous"
  ].freeze

  has_many :category_items, dependent: :destroy
  has_many :items, through: :category_items

  has_many :category_recipients, dependent: :destroy
  has_many :recipients, through: :category_recipients

  validates :name, presence: true,
                   uniqueness: true,
                   inclusion: { in: CATEGORIES }
end
