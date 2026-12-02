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

  validate :valid_collection_date

  private

  def valid_collection_date
    return if collection_date.blank?

    unless [0, 5].include?(collection_date.wday)
      errors.add(:collection_date, "must be a Friday or Sunday")
    end

    if collection_date < Date.current
      errors.add(:collection_date, "cannot be in the past")
    end
  end
end
