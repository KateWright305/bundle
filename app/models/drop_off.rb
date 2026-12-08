class DropOff < ApplicationRecord
  belongs_to :user

  # The donations the user drops off themselves, one per charity
  has_many :donations
  has_many :items, through: :donations

  # A drop-off has no fixed date, so we estimate it: one week after the user confirmed.
  # After this date, the drop-off moves to the "Past donations" list on My donations.
  def estimated_date
    created_at.to_date + 7
  end
end
