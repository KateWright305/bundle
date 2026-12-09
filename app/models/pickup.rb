class Pickup < ApplicationRecord
  belongs_to :driver

  has_many :donations
  has_many :items, through: :donations
  has_many :recipients, -> { distinct }, through: :donations

  validates :collection_date, presence: true
  validates :time_slot, presence: true,
                        inclusion: {
                          in: ["9 a.m. - 12 p.m.", "2 p.m. - 7 p.m."]
                        }

  validates :address, presence: true
  # The postal code comes with the address the user picks (see address_autocomplete_controller.js).
  validates :postal_code, presence: true

  # Only when the date is new or changed, so a pickup of today can still be cancelled
  validate :validate_sunday_or_friday, if: :will_save_change_to_collection_date?

  # Gives the items of a cancelled pickup back to the user (no donation again),
  # then deletes the donations and the pickup.
  def recover_items
    Pickup.transaction do
      donation_ids = donations.pluck(:id)

      Item.where(donation_id: donation_ids).update_all(donation_id: nil)
      Donation.where(id: donation_ids).destroy_all
      destroy
    end
  end

  private

  # Collections happen on Sundays and Fridays only, from tomorrow on.
  def validate_sunday_or_friday
    return if collection_date.blank?

    # wday: 0 = Sunday, 5 = Friday
    errors.add(:collection_date, "must be a Sunday or Friday") unless [0, 5].include?(collection_date.wday)

    return unless collection_date <= Date.current

    errors.add(:collection_date, "must be tomorrow or later")
  end
end
