class Donation < ApplicationRecord
  has_many :items

  belongs_to :recipient
  belongs_to :pickup, optional: true

  validates :items, presence: true
end
