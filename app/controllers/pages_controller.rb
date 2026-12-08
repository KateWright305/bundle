class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:home]

  def home
    # Logged-out visitors only see the presentation of the app, so no numbers to compute
    return unless user_signed_in?

    # Items really given: in a pickup that is not cancelled, or dropped off
    picked_up_items = current_user.items.joins(donation: :pickup).where(pickups: { cancelled: false }).count
    dropped_off_items = current_user.items.joins(:donation).where(donations: { is_drop_off: true }).count
    @items_given = picked_up_items + dropped_off_items

    # Charities that get these items (each one counted once)
    picked_up_recipient_ids = current_user.donations.joins(:pickup).where(pickups: { cancelled: false }).pluck(:recipient_id)
    dropped_off_recipient_ids = current_user.donations.where(is_drop_off: true).pluck(:recipient_id)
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
