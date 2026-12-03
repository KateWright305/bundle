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

  validate :validate_monday_or_friday

  private

  def validate_monday_or_friday
    return if collection_date.blank?

    unless [0, 5].include?(collection_date.wday)
      errors.add(:collection_date, "must be a Sunday or Friday")
    end

    if collection_date < Date.current
      errors.add(:collection_date, "cannot be in the past")
    end
  end
end
