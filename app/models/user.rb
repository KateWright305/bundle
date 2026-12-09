class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # :items must come first, because :donations goes through :items
  has_many :items
  validates :first_name, presence: true
  # A user is one of these three kinds. Any other value is refused.
  validates :role, inclusion: { in: ["donor", "charity", "admin"] }
  # on: :create runs this check only when a new user is saved (sign up).
  # Nobody can sign up as an admin. An admin is made later, in rails console.
  validates :role, inclusion: { in: ["donor", "charity"] }, on: :create
  has_many :donations, through: :items
  has_many :drop_offs
  # Only a charity user has a recipient: its charity profile.
  has_one :recipient, dependent: :destroy
  # Lets the sign up form save the user AND its recipient in one submit.
  # The form sends the charity fields as user[recipient_attributes][...].
  # reject_if: :all_blank: if every charity field is empty (a donor), no recipient is created.
  accepts_nested_attributes_for :recipient, reject_if: :all_blank
  # An organization must send its profile when it signs up (on: :create).
  # The message is shown at the top of the "Your organisation" section of the form.
  validates :recipient, presence: { message: "Please fill in your organisation details" },
                        on: :create,
                        if: :charity?
  # A donor (or an admin) never has an organization profile,
  # even if someone sends the charity fields by hand.
  validates :recipient, absence: true, unless: :charity?

  # Callback: before_validation runs when a user is saved, BEFORE the validations are checked.
  # on: :create and if: :charity?: only when an organisation signs up (Devise registrations#create).
  # The sign up form does not ask an organisation for a first name, so we copy
  # its "Organisation name" (recipient.title) into first_name.
  # It must run before the validations, because validates :first_name, presence: true needs a value.
  before_validation :use_organisation_name_as_first_name, on: :create, if: :charity?

  # true when this user signed up as an organization
  def charity?
    role == "charity"
  end

  # Ids of this user's pending donations (no pickup and not a drop-off yet).
  # These are the donations from their last "Arrange a collection".
  def pending_donation_ids
    all_pending_ids = Donation.where(pickup_id: nil, drop_off_id: nil).pluck(:id)
    # Only this user's: the pending donations their items belong to
    items.where(donation_id: all_pending_ids).pluck(:donation_id).uniq
  end

  # Removes this user's pending donations, so their items have no donation
  # again and can be matched again. Confirmed pickups and drop-offs are never touched.
  def clear_pending_donations
    Donation.transaction do
      my_pending_ids = pending_donation_ids

      items.where(donation_id: my_pending_ids).update_all(donation_id: nil)
      Donation.where(id: my_pending_ids).destroy_all
    end
  end

  private

  def use_organisation_name_as_first_name
    # No recipient: the "Please fill in your organisation details" error will show instead
    return if recipient.nil?

    self.first_name = recipient.title
  end
end
