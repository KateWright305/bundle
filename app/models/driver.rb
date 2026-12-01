class Driver < ApplicationRecord
  has_many :pickups
  has_many :donations, through: :pickups
  has_many :recipients, through: :donations
  has_many :items, through: :donations

  validates :name, presence: true
end
