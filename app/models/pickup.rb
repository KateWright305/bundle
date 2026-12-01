class Pickup < ApplicationRecord
  belongs_to :driver

  has_many :donations
  has_many :items, through: :donations
  has_many :recipients, -> { distinct }, through: :donations

  validates :donations, presence: true
end
