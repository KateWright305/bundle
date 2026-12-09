class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:home]

  def home
    # 3 charities picked at random for the partner section, shown to everyone (logged in or not)
    # Only approved charities: a charity waiting for approval is not a partner yet.
    @partners = Recipient.where(approved: true).sample(3)

    # Logged-out visitors only see the presentation of the app, so no numbers to compute
    return unless user_signed_in?

    # Items really given: in a pickup or a drop-off that is not cancelled
    picked_up_items = current_user.items.joins(donation: :pickup).where(pickups: { cancelled: false }).count
    dropped_off_items = current_user.items.joins(donation: :drop_off).where(drop_offs: { cancelled: false }).count
    @items_given = picked_up_items + dropped_off_items

    # Charities that get these items (each one counted once)
    picked_up_recipient_ids = current_user.donations.joins(:pickup)
                                          .where(pickups: { cancelled: false }).pluck(:recipient_id)
    dropped_off_recipient_ids = current_user.donations.joins(:drop_off)
                                            .where(drop_offs: { cancelled: false }).pluck(:recipient_id)
    @charities_supported = (picked_up_recipient_ids + dropped_off_recipient_ids).uniq.count

    # Next pickup of this user: not cancelled, today or later, the closest first
    @next_pickup = Pickup.joins(:items)
                         .where(items: { user_id: current_user.id })
                         .where(cancelled: false)
                         .where("collection_date >= ?", Date.current)
                         .order(:collection_date)
                         .first
  end
end
