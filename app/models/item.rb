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

  #TODO: Remove this limit when we introduce multiple photos per item.
  validates :photos, length: { maximum: 1, message: ": can only have one per item" }
  validates :condition, inclusion: { in: CONDITIONS }, allow_nil: true

  # pending -> processing -> completed or failed.
  enum :analysis_status, {
    pending: "pending",
    processing: "processing",
    completed: "completed",
    failed: "failed"
  }, prefix: true
end
