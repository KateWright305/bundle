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

  # Gives the items of a cancelled drop-off back to the user (no donation again),
  # then deletes the donations and the drop-off. Same as Pickup#recover_items.
  def recover_items
    DropOff.transaction do
      donation_ids = donations.pluck(:id)

      Item.where(donation_id: donation_ids).update_all(donation_id: nil)
      Donation.where(id: donation_ids).destroy_all
      destroy
    end
  end
end
