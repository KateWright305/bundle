class DropOff < ApplicationRecord
  belongs_to :user

  # The donations the user drops off themselves, one per charity
  has_many :donations
  has_many :items, through: :donations
end
