class Donation < ApplicationRecord
  has_many :items

  belongs_to :recipient
  belongs_to :pickup, optional: true
  # optional: a donation has a drop-off only once the user confirms "Drop-off myself"
  belongs_to :drop_off, optional: true

  validates :items, presence: true
end
