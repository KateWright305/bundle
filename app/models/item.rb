class Item < ApplicationRecord
  CONDITIONS = [
    "New",
    "Like new",
    "Good",
    "Fair",
    "Poor",
    "Unknown"
  ].freeze

  has_many_attached :photos

  belongs_to :donation, optional: true
  belongs_to :user

  has_many :category_items, dependent: :destroy
  has_many :categories, through: :category_items

  validates :photos, presence: true

  # TODO: Remove this limit when we introduce multiple photos per item.
  validates :photos, length: { maximum: 1, message: ": can only have one per item" }
  # allow_blank: an empty condition is checked by the presence validation below, not here.
  validates :condition, inclusion: { in: CONDITIONS }, allow_blank: true

  # A completed item must have its details, from the LLM or from the user (Add details form).
  # if: only checks completed items, because a new or failed item has no details yet.
  validates :name, :condition, :categories, presence: true, if: :analysis_status_completed?

  # pending -> processing -> completed or failed.
  enum :analysis_status, {
    pending: "pending",
    processing: "processing",
    completed: "completed",
    failed: "failed"
  }, prefix: true

  # true when the item is in a collection or a drop-off: it has been given away,
  # so the user can no longer change or delete it (see ItemPolicy).
  def donated?
    return false if donation.nil?

    donation.pickup_id.present? || donation.drop_off_id.present?
  end
end
