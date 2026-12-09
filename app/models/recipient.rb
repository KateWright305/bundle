class Recipient < ApplicationRecord
  # optional: true, because the charities from the seeds have no user account.
  belongs_to :user, optional: true
  has_many :donations
  has_many :items, through: :donations

  has_many :category_recipients, dependent: :destroy
  has_many :categories, through: :category_recipients

  # The logo uploaded by an organisation at sign up (stored by Active Storage, on Cloudinary).
  # Not the same as the "logo" column: that one is the file name of an image
  # in app/assets/images/logos/, used by the charities from the seeds.
  has_one_attached :logo_image

  validates :title, :address, :categories, presence: true
  # One user can have only one recipient.
  # allow_nil: true, because the charities from the seeds have no user.
  validates :user_id, uniqueness: true, allow_nil: true
  # "About your organisation": 150 characters at most. It can still be left empty.
  validates :overview, length: { maximum: 150 }
  # An organisation must upload a logo when it signs up.
  # if: :user: only recipients that belong to a user (the charities from the seeds have no user and no upload).
  # on: :create: only checked when the recipient is created, so the admin can still
  # approve organisations that signed up before the logo was required.
  # The form shows the attribute name first, so the error reads "Logo image is required".
  validates :logo_image, presence: { message: "is required" }, if: :user, on: :create

  # The title without the part in brackets:
  # "Sun Youth (Jeunesse au Soleil)" gives "Sun Youth". A title without brackets stays the same.
  # split(" (") cuts the title at the first " (" and .first keeps the part before it.
  def short_title
    title.split(" (").first
  end
end
